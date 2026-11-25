"""Optional intake: a parser's post-processing of one recording's manifest and trace, by a named
profile, applied before monitoring when the caller asks for it (`verify(..., intake="carla")`).

Without an intake the verifier reads the data as delivered: every atom the manifest declares
`absent` is blanked, so a rule that reads it says `unknown`. That is the full specification, which
needs every atom of the vocabulary. A parser (a scene-graph generator or an adapter) that cannot
produce some road-user classes, structure kinds or device kinds declares them absent, and every rule
that asks whether a road user, structure or device is of such a class or kind stays unknown. A
profile states, once per parser, what its absent declarations mean, so that such rules can decide.

A profile accepts only manifests whose `source` is one of its own (or one of them already followed by
its version suffix: a recording already taken in, which is read the same way). Its rule reads that
manifest alone: every atom it declares `absent` that is a membership atom of the packaged ontology
(`ru.<road-user class>`, `st.<structure kind>`, `dev.<device kind>`), but an abstract structure kind,
is declared `exact`, and the trace loses that class or kind from every road user's
`unobserved_classes` and every structure's and device's `unobserved_kinds`, so an entity not
classified with it is known not to be one. Every other `absent` atom stays absent: a value attribute
(a number, a time, a count, posture or a per-road-user reading, which no declaration can supply), a
boolean per-entity state the profile leaves as delivered, an abstract kind, and any other attribute.
An atom the manifest does not list is not touched (normalization declares it absent). A trace that
lists positively a class or kind its manifest declares absent contradicts its manifest and is refused.

The CARLA profile implements the operator's ruling of 2026-11-24 for the CARLA training data, as the
pipeline's own intake of deliveries does (`pipeline/evaluation/overlays/intake.py`, profile `carla`,
version `carla-intake-v2`); the two state the same profile.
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
    gets), the manifest `source` strings it accepts as delivered, the attributes its rule leaves
    `absent`, and the ruling it implements."""
    name: str
    version: str
    sources: tuple[str, ...]
    value_attributes: tuple[str, ...]
    left_as_delivered: tuple[str, ...]
    ruling: str


#: the CARLA generator's capability manifests as the published-delivery overlay writes them (base
#: source, then the overlay's suffix for the prior or the per-user contract)
CARLA_SOURCES = tuple(f"{base}+{suffix}" for base in ("traffic-spec-source-capabilities", "traffic-spec-source-capabilities-v11")
                      for suffix in ("c42-class-split-v5-r9", "c42-per-user-v1-r9"))
#: the operator's value attributes (2026-11-24): a number, a time, a count, posture fields or a per-user reading
VALUE_ATTRIBUTES = ("kin.gear", "kin.engine_running", "env.civil_time", "ru.occupant_count", "ru.unladen_mass",
                    "ru.rider_posture", "st.curvature", "st.grade", "st.sight_distance", "st.sight_along_way")
#: boolean per-entity states Core reads from optional fields: not declared false for now (operator, 2026-11-24)
LEFT_AS_DELIVERED = ("sig.horn", "sig.siren", "sig.door_open", "sig.warning_lamp", "sig.compression_brake", "ru.disabled",
                     "dev.governs_sidewalk", "dev.governs_parking_space")
CARLA = Profile(
    name="carla", version="carla-intake-v2", sources=CARLA_SOURCES, value_attributes=VALUE_ATTRIBUTES,
    left_as_delivered=LEFT_AS_DELIVERED,
    ruling="operator 2026-11-24: in the CARLA training data, each recording's own manifest decides: a road-user class, "
           "structure kind or device kind it declares absent is a thing CARLA does not produce, declared exact and not "
           "present; value attributes, the listed boolean states and the abstract st.travel_region stay absent")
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
        bad = [a for a in p.value_attributes + p.left_as_delivered if a not in atom_ids or _membership(a, kinds)]
        if bad:
            raise IntakeError(f"profile {p.name}: {bad} are not attribute atoms of the packaged ontology")
        source = manifest.get("source")
        if source not in set(p.sources) | {s + "+" + p.version for s in p.sources}:
            raise IntakeError(f"intake {p.name}: the manifest's source {source!r} is not one this profile accepts "
                              f"{list(p.sources)}")
        atoms = manifest.get("atoms") or {}
        converted, excepted = {}, {}
        for a in sorted(a for a, v in atoms.items() if v == "absent"):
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
        self.manifest = {**manifest, "atoms": {a: ("exact" if a in converted else v) for a, v in atoms.items()}}
        if not source.endswith("+" + p.version):
            self.manifest["source"] = source + "+" + p.version
        self.drop = {k: {a[len(FAMILY[k]):] for a, m in converted.items() if m == k} for k in LISTS}
        self.converted, self.excepted = sorted(converted), excepted
        self.unlisted = sorted(set(atom_ids) - set(atoms))
        self.removed = {k: Counter() for k in LISTS}

    def scene(self, scene: dict) -> None:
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

    def record(self) -> dict:
        return {"profile": self.profile.name, "version": self.profile.version, "ruling": self.profile.ruling,
                "converted": self.converted, "excepted": self.excepted, "unlisted": self.unlisted,
                "removed": {f"{k} {LISTS[k][1]}": dict(sorted(c.items())) for k, c in self.removed.items() if c}}
