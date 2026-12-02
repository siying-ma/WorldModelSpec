"""Optional intake: a parser's post-processing of one recording's manifest and trace, by a named
profile, applied before monitoring when the caller asks for it (`verify(..., intake="carla")`).

Without an intake the verifier reads the data as delivered: every atom the manifest declares
`absent` is blanked, so a rule that reads it says `unknown`. That is the full specification, which
needs every atom of the vocabulary. A parser (a scene-graph generator or an adapter) that cannot
produce some road-user classes, structure kinds or device kinds declares them absent, and every rule
that asks whether a road user, structure or device is of such a class or kind stays unknown. A
profile states, once per parser, what its absent declarations mean, so that such rules can decide.

The caller chooses the profile for data from its parser. The profile is not tied to a version of
the parser's manifest: it reads whatever manifest it is given (the one delivered with the recording,
or one the data producer provides again later), whatever its `source`, which the record names. Its
rule reads that manifest alone: every atom it declares `absent` that is a membership atom of the
packaged ontology
(`ru.<road-user class>`, `st.<structure kind>`, `dev.<device kind>`), but an abstract structure kind,
is declared `exact`, and the trace loses that class or kind from every road user's
`unobserved_classes` and every structure's and device's `unobserved_kinds`, so an entity not
classified with it is known not to be one. Every other `absent` atom stays absent: a value attribute
(a number, a time, a count, posture or a per-road-user reading, which no declaration can supply), a
boolean per-entity state the profile leaves as delivered, an abstract kind, and any other attribute.
An atom the manifest does not list is not touched (normalization declares it absent). A trace that
lists positively a class or kind its manifest declares absent contradicts its manifest and is refused.

A profile may also name signals its parser's road users never give, each with the ontology's value
for none given: where the manifest declares such an atom `absent` or does not list it, it is declared
`exact`, and every road user of every scene whose `sig` does not state the signal is given that value;
a value the trace states is kept.

A profile may also name scene assumption aliases: a parser that states a scene's assumptions under its
own catalogue ids, where an id means, with the same polarity, what an id the rules read means. In
every scene whose `assumptions` list holds such a data id and not its alias, the alias is added right
after the data's entry with the same value; the data's entry is kept, an alias the scene already
states is left as it is, and no entry is added to a scene that does not state the data id.

The CARLA profile implements the operator's ruling of 2026-11-24 for the CARLA data and the operator's
decisions of 2026-12-01: a CARLA driver never gives a hand signal (`sig.hand_signal`, given
`no_signal`, "no arm signal given" in ATOMS.md), and the aliases
`asm.way_within_business_or_residential_district` is `asm.business_or_residential_district`,
`asm.way_outside_business_district` is `asm.outside_business_district`. It is the same rule, lists,
signals and aliases as the pipeline's own intake of training deliveries
(`pipeline/evaluation/overlays/intake.py`, profile `carla`, version `carla-intake-v4`), which in
addition admits only the manifest sources of the deliveries it was written for.
"""
from __future__ import annotations

import json
from collections import Counter
from dataclasses import dataclass
from pathlib import Path


class IntakeError(ValueError):
    pass


@dataclass(frozen=True)
class Profile:
    """One parser's post-processing: `name`, `version` (the suffix a taken-in manifest's `source`
    gets), the attributes its rule leaves `absent`, the ruling it implements, its signals not given
    (atom, the ontology's value for none given), and its scene assumption aliases (data id, alias)."""
    name: str
    version: str
    value_attributes: tuple[str, ...]
    left_as_delivered: tuple[str, ...]
    ruling: str
    not_given: tuple[tuple[str, str], ...]
    assumption_aliases: tuple[tuple[str, str], ...]


#: the operator's value attributes (2026-11-24): a number, a time, a count, posture fields or a per-user reading
VALUE_ATTRIBUTES = ("kin.gear", "kin.engine_running", "env.civil_time", "ru.occupant_count", "ru.unladen_mass",
                    "ru.rider_posture", "st.curvature", "st.grade", "st.sight_distance", "st.sight_along_way")
#: boolean per-entity states Core reads from optional fields: not declared false for now (operator, 2026-11-24)
LEFT_AS_DELIVERED = ("sig.horn", "sig.siren", "sig.door_open", "sig.warning_lamp", "sig.compression_brake", "ru.disabled",
                     "dev.governs_sidewalk", "dev.governs_parking_space")
#: per-road-user signals a CARLA driver never gives, with the ontology's value for none given (operator, 2026-12-01)
NOT_GIVEN = (("sig.hand_signal", "no_signal"),)
#: the generator's scene assumption ids and the ids of the same meaning the rules read (operator, 2026-12-01)
ASSUMPTION_ALIASES = (("asm.way_within_business_or_residential_district", "asm.business_or_residential_district"),
                      ("asm.way_outside_business_district", "asm.outside_business_district"))
CARLA = Profile(
    name="carla", version="carla-intake-v4", value_attributes=VALUE_ATTRIBUTES,
    left_as_delivered=LEFT_AS_DELIVERED,
    ruling="operator 2026-11-24: in the CARLA training data, each recording's own manifest decides: a road-user class, "
           "structure kind or device kind it declares absent is a thing CARLA does not produce, declared exact and not "
           "present; value attributes, the listed boolean states and the abstract st.travel_region stay absent; "
           "operator 2026-12-01: a CARLA driver never gives a hand signal: sig.hand_signal is declared exact and every "
           "road user not stating one is given no_signal",
    not_given=NOT_GIVEN, assumption_aliases=ASSUMPTION_ALIASES)
PROFILES = {p.name: p for p in (CARLA,)}

#: the per-entity unobserved lists of the trace format: scene key, list key, the entity's positive field
LISTS = {"user": ("users", "unobserved_classes", "classes"),
         "structure": ("structures", "unobserved_kinds", "kind"),
         "device": ("devices", "unobserved_kinds", "kind")}
FAMILY = {"user": "ru.", "structure": "st.", "device": "dev."}


def _membership(atom: str, kinds: dict) -> str | None:
    """The list kind an atom is a membership of (`user`, `structure`, `device`), or None."""
    fam, _, name = atom.partition(".")
    if fam == "ru" and name in kinds["classes"]:
        return "user"
    if fam == "st" and name in kinds["structures"]:
        return "structure"
    if fam == "dev" and name in kinds["devices"]:
        return "device"
    return None


class Intake:
    """A profile applied to one recording: `manifest` is the manifest taken in; `scene` takes in one
    scene of its trace in place; `record` says what was done."""

    def __init__(self, name: str, manifest: dict, atom_ids: list[str], kinds_file: Path):
        if name not in PROFILES:
            raise IntakeError(f"no intake profile {name!r}; the package has {sorted(PROFILES)}")
        p = self.profile = PROFILES[name]
        kinds = json.loads(Path(kinds_file).read_text())
        signals = tuple(a for a, _ in p.not_given)
        bad = [a for a in p.value_attributes + p.left_as_delivered + signals if a not in atom_ids or _membership(a, kinds)] \
            + [a for a in signals if not a.startswith("sig.")]
        if bad:
            raise IntakeError(f"profile {p.name}: {bad} are not attribute atoms of the packaged ontology")
        source = self.source = str(manifest.get("source") or "")
        atoms = manifest.get("atoms") or {}
        converted, excepted = {}, {}
        not_given = {a: ("unlisted" if a not in atoms else "absent") for a in signals if atoms.get(a, "absent") == "absent"}
        for a in sorted(a for a, v in atoms.items() if v == "absent" and a not in not_given):
            m = _membership(a, kinds)
            if m == "structure" and a[3:] in kinds["abstract_structures"]:
                excepted[a] = "abstract kind"
            elif m:
                converted[a] = m
            elif a in p.value_attributes:
                excepted[a] = "value attribute"
            elif a in p.left_as_delivered:
                excepted[a] = "boolean state left as delivered"
            else:
                excepted[a] = "attribute beyond both lists"
        self.manifest = {**manifest, "atoms": {a: ("exact" if a in converted or a in not_given else v)
                                               for a, v in atoms.items()}}
        self.manifest["atoms"].update((a, "exact") for a in not_given if a not in atoms)
        if not source.endswith("+" + p.version):
            self.manifest["source"] = source + "+" + p.version
        self.drop = {k: {a[len(FAMILY[k]):] for a, m in converted.items() if m == k} for k in LISTS}
        self.converted, self.excepted = sorted(converted), excepted
        self.unlisted = sorted(set(atom_ids) - set(atoms) - set(not_given))
        self.not_given, self.given, self.stated = not_given, Counter(), Counter()
        self.removed = {k: Counter() for k in LISTS}
        self.aliases, self.aliased = dict(p.assumption_aliases), Counter()

    def scene(self, scene: dict) -> None:
        asm = scene.get("assumptions")
        if asm:
            have, out = {e[0] for e in asm}, []
            for e in asm:
                out.append(e)
                alias = self.aliases.get(e[0])
                if alias and alias not in have:
                    out.append([alias, e[1]])
                    have.add(alias)
                    self.aliased[e[0]] += 1
            scene["assumptions"] = out
        for kind, (key, lst, pos) in LISTS.items():
            gone = self.drop[kind]
            if not gone:
                continue
            for e in scene.get(key) or []:
                p = e.get(pos)
                hit = sorted(gone & set(p if isinstance(p, list) else [p] if p is not None else []))
                if hit:
                    raise IntakeError(f"scene t={scene.get('t')}: a {kind} lists {hit} positively, a class or kind its "
                                      "manifest declares absent")
                un = e.get(lst)
                if un and gone & set(un):
                    self.removed[kind].update(c for c in un if c in gone)
                    e[lst] = [c for c in un if c not in gone]
        for u in scene.get("users") or []:
            sig = u.get("sig")
            if sig is None:
                sig = u["sig"] = {}
            for atom, none in self.profile.not_given:
                key = atom[len("sig."):]
                if sig.get(key) is None:
                    sig[key] = none
                    self.given[atom] += 1
                else:
                    self.stated[atom] += 1

    def record(self) -> dict:
        return {"profile": self.profile.name, "version": self.profile.version, "ruling": self.profile.ruling,
                "manifest_source": self.source,
                "converted": self.converted, "excepted": self.excepted, "unlisted": self.unlisted,
                "removed": {f"{k} {LISTS[k][1]}": dict(sorted(c.items())) for k, c in self.removed.items() if c},
                "aliased": dict(sorted(self.aliased.items())), "not_given_manifest": self.not_given,
                "not_given": {a: {"given": self.given[a], "stated": self.stated[a]} for a, _ in self.profile.not_given}}
