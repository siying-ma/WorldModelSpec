"""Per-parser intake: our own post-processing of a parser's training deliveries, by a named profile, before
`recorded.dataset build`.

    python pipeline/evaluation/overlays/intake.py --profile carla <delivery>... [--library DIR] [--jobs N]
        [--min_free_gb G] [--suffix S]
    cd pipeline/traffic-spec-agent && python -m recorded.dataset build <delivery>-carla <dataset>

Reason: each parser (scene-graph generator or adapter) states its capability in its manifests, and what
its `absent` declarations mean for the pipeline is decided once per parser by the operator, outside the
pipeline and without asking the data producer to change anything. A parser is a `Profile`: its name (the
output folder's suffix unless `--suffix` names another), its version (the suffix its manifests' `source`
gets), the manifest `source` strings it accepts as delivered, its rule, the states its road users and
devices never give, and its scene assumption aliases. `PROFILES` lists the profiles; CARLA is the only one.
Where its producer records an organized travel group, `GROUP_RECORDS` names where (pipeline side only).

The CARLA profile (operator, 2026-11-24 and 2026-12-01). Each manifest is read on its own, with no audit
of the data and no evidence pooled across recordings or deliveries: every atom that manifest declares
`absent` and that is a membership atom of the target ontology (`ru.<road-user class>`, `st.<structure
kind>`, `dev.<device kind>`), but an abstract kind, is declared `exact`, and so is every kind of
`UNLISTED_ABSENT` (kinds newer than the CARLA manifests) the manifest does not list; every trace
read under that manifest loses the class or kind from each road user's `unobserved_classes` and each
structure's and device's `unobserved_kinds` (the only per-entity unobserved lists the trace format has),
so a road user not classified with it, a structure or device not of that kind, is known not to be one.
Our CARLA data declares so whatever a later CARLA could produce. Every other `absent` atom stays as the
manifest has it, and the record lists it with its group:
- a value attribute (`VALUE_ATTRIBUTES`: a number, a time, a count, posture fields or a per-road-user
  reading, which Core reads from a field the trace does not carry; "not modelled" gives no value);
- an abstract kind (no source declares it);
- any other atom that is neither a membership atom nor a state not given (listed as beyond the lists).
Any other atom of the target ontology the manifest does not list is not touched (the dataset builder
declares it absent) and is listed as unlisted.

The CARLA states not given (operator, 2026-12-01). A CARLA road user never gives a hand signal, sounds a
horn or a siren, applies a compression brake, opens a door or lights a warning lamp, and is never
disabled; a CARLA device governs no sidewalk, parking space or crosswalk by a record of its own
(`NOT_GIVEN`: atom, the entity that carries it, its field in the trace format, the ontology's value for
"none"). Where a manifest declares such an atom absent or does not list it, it is declared `exact`, and
every road user (or device) of every scene that does not state the field is given that value (`no_signal`,
`false`, or the empty list); a value the trace states is kept. An atom the manifest declares otherwise is
left as it is, and no field of it is written.

The CARLA attributes not given (operator, 2026-12-17). A CARLA signal head is never covered
(`ATTRIBUTES_NOT_GIVEN`: the device kind's atom, the field, the value): every device of kind
`traffic_signal`, in every scene, that does not state `uncovered` is given `true`, whatever the manifest
declares; a value the trace states is kept.

The CARLA scene assumption aliases (operator, 2026-12-01). The generator states a scene's assumptions
under its own catalogue ids, and two of them mean, with the same polarity, what ids the rules read
mean: `asm.way_within_business_or_residential_district` is `asm.business_or_residential_district`, and
`asm.way_outside_business_district` is `asm.outside_business_district` (`ASSUMPTION_ALIASES`, data id
to alias). A data id may have several aliases (operator, 2026-12-08): both
`asm.way_within_business_or_residential_district` and `asm.business_or_residential_district` are also
`asm.inside_business_or_residential_district`, the ways of the scene lying within a territory the
jurisdiction classes as a business district or as a residential district. In every scene whose
`assumptions` list holds a data id and not an alias of it, that alias is added after the data's entry
with the same value, the aliases in their table order; the data's entry is kept, an alias the scene
already states is left as it is, and no entry is added to a scene that does not state the data id.
Declared intentions and declared facts are aliased the same way (operator, 2026-12-03): the
generator's `int.left_turn` is `int.turn_left` (`INTENT_ALIASES`), added right after the data's value
in each intent record whose `values` hold the data id and not its alias; and the travel group's
`fact.same_travel_group` is `fact.travelling_in_same_organized_group` (`FACT_ALIASES`), added right after
each fact record of the data id whose subjects the scene states no record of the alias for, with the
same subjects and value, and listed in the `facts` of every manifest that lists the data id.

The CARLA lanes leaving the map (operator, 2026-12-09). The generator writes `enters_intersection` on
the lanes that approach an intersection of the scene and leaves the key out elsewhere, and a scene holds
the map around its recording, cut off at its edge. A lane whose entrance end, the end it is travelled
towards, lies at that edge and far from every intersection of the scene enters none of them. In every
scene, each structure of kind `lane` or a kind refining it whose `lane` states a `direction` and
`leads_to` `[]` and no `enters_intersection`, and which has a boundary, is given `enters_intersection`
`null` when that end lies more than 20 m from every intersection polygon of the scene (or the scene has
none) and within 2 m of the box around every structure's boundary and position in the scene
(`OFFMAP_EXITS`). The end is, for a boundary of an even number of at least four points (a lane strip:
one side, then the other reversed), the middle of the edge joining the two sides that lies further
along the direction; for any other boundary, the centre of its points within 0.5 m of the farthest
along it. A key the scene states is never changed.

The CARLA travel group (operator, 2026-12-01). The declared fact `fact.same_travel_group` (`TRAVEL_GROUP_FACT`)
of two road users is that they are members of one organized group travelling together (a caravan, a
motorcade, a convoy). The generator records such a group in a recording's variable assignment
`caravan_membership` (kind `world_setup`): its `members` by role, their `ordering_front_to_rear`, and
whether an outsider becomes a member (`outsider_becomes_member`). It is read from every place
`GROUP_RECORDS` names that holds it (the accepted case definition `evidence/accepted_case_definition.json`,
and the copy in `metadata.json` under `published_record` or `acceptance.definition`); where they
differ, or none holds it, nothing is written. The roles are matched to tracks at the trace's first
scene: the road users occupying the lane the subject occupies (a structure of kind `lane` or a kind
refining it; when the subject occupies none or more than one, nothing is written), every road user's
occupancy observed, ordered front to rear by their positions along the subject's heading, are matched
in order to the roles. Written only when their count is the record's and the subject sits at the
position of the subject's role (`ego`); otherwise the record names the reason. Then every scene gets,
for every ordered pair of distinct road users present in it, `{"id": "fact.same_travel_group",
"users": [a, b], "value": ...}`: true where both are members, and, only when the record states that an
outsider does not become a member, false where one is a member and the other is not (a track a scene
links from a member's is a member). A pair the scene already states the fact for is left as it is. A
recording's manifest whose trace was given the fact lists it in its `facts` (or Core masks the fact
away). The verifier's intake receives a trace and a manifest and no metadata, so it does not derive
the fact; the profile it shares with this one has no part of this step.

Input: the pipeline's delivery layout as the published-delivery overlay writes its training output
(`recordings.csv`, `inputs/shared/manifest.json`, `sets/<set>/manifest.json`, each recording's
`trace.json`, `manifest.json` and `metadata.json` under `work/demo-train/`, `OVERLAY.json` with split
`training`). Every manifest's `source` must be one the profile accepts, or one of them followed by this
profile's suffix (its own output, which it leaves unchanged). Each delivery named is processed on its own
into `<delivery>-<profile name>`, a new folder.

What it writes, and nothing else changes:
- every manifest (each recording's, the shared one, each set's), converted by its own rule; `source` gets
  `+<profile version>`; a recording's manifest whose trace was given the travel group's facts lists the
  fact in its `facts`;
- every trace: the classes and kinds its own manifest converts leave the unobserved lists, the
  profile's assumption aliases are added, every road user and device states the states not given its
  own manifest declares `exact`, the lanes leaving the map are given `enters_intersection` `null`, and
  the travel group's facts are added; everything else is the same document (a number token whose float or int
  repr is not its own text stops the tool), written compact;
- every recording's `metadata.json`: `trace_sha256` and `manifest_sha256` name the written files (the
  two digests the dataset builder checks), its other fields kept;
- videos hard-linked (copied across file systems), every other file copied byte for byte;
- `OVERLAY.json`: the input's, with an `intake` block (the profile, the tool and its sha256, the
  ontology's digests, the input's `OVERLAY.json` sha256, per manifest the converted atoms (those it did
  not list apart), the excepted atoms with their groups, the unlisted ones and the states declared not
  given, per recording its digests before and after, the entries removed from each unobserved list, the
  scenes given each alias, the lanes given `enters_intersection` `null` (their ids, scenes and entries),
  the entity entries given and already stating each state not given, and the travel group (its lane, its
  tracks by role, the other road users given false, the entries written and those already stated, or why
  nothing was written), and the totals).

When it stops: a profile whose lists name a membership atom or an atom the target ontology lacks; a
source the profile does not accept; a recording that is not an accepted `demo-train` member under
`work/demo-train/`; a trace or manifest whose sha256 is not its metadata's and the input record's; a
class or kind the recording's manifest converts that its trace lists positively (a road user's
`classes`, a structure's or a device's `kind`); an output folder that exists; less than `--min_free_gb`
free after the estimated write.
"""
from __future__ import annotations

import argparse
import csv
import hashlib
import io
import json
import math
import os
import shutil
import sys
from collections import Counter
from concurrent.futures import ProcessPoolExecutor
from dataclasses import asdict, dataclass
from pathlib import Path

HERE = Path(__file__).resolve().parent
PIPELINE = HERE.parents[1] / "traffic-spec-agent"
sys.path.insert(0, str(PIPELINE))
from recorded.projection import atom_ids  # noqa: E402
from recorded.source_check import Kinds  # noqa: E402

SET = "demo-train"
WORK = f"work/{SET}/"
VIDEO = "video.webm"
SHARED = "inputs/shared/manifest.json"
IDS = "splits/full/TrafficSpec/Core/Vocab/Ontology/Ids.lean"
#: the per-entity unobserved lists of the trace format: scene key, list key, the entity's positive field
LISTS = {"user": ("users", "unobserved_classes", "classes"),
         "structure": ("structures", "unobserved_kinds", "kind"),
         "device": ("devices", "unobserved_kinds", "kind")}
FAMILY = {"user": "ru.", "structure": "st.", "device": "dev."}


class IntakeError(ValueError):
    pass


@dataclass(frozen=True)
class Profile:
    """One parser's post-processing: `name` (the output's suffix), `version` (the manifests' source
    suffix), the manifest `source` strings it accepts as delivered, the attributes its rule leaves
    `absent`, the membership atoms it treats as declared absent where a manifest does not list them, the
    operator's ruling it implements, its states not given (atom, the entity carrying it, its field path in
    the trace format, the ontology's value for none), its aliases (data id, alias) of scene
    assumptions, declared intentions and declared facts, and the reach (distance from every intersection,
    distance to the map's edge, in m) by which a lane leaving the map enters none, if it marks such lanes."""
    name: str
    version: str
    sources: tuple[str, ...]
    value_attributes: tuple[str, ...]
    unlisted_absent: tuple[str, ...]
    ruling: str
    not_given: tuple[tuple[str, str, str, object], ...]
    assumption_aliases: tuple[tuple[str, str], ...]
    intent_aliases: tuple[tuple[str, str], ...] = ()
    fact_aliases: tuple[tuple[str, str], ...] = ()
    offmap_exits: tuple[float, float] | None = None
    attributes_not_given: tuple[tuple[str, str, object], ...] = ()


#: the CARLA generator's capability manifests as the published-delivery overlay writes them (base
#: source, then the overlay's suffix for the prior or the per-user contract)
CARLA_SOURCES = tuple(f"{base}+{suffix}" for base in ("traffic-spec-source-capabilities", "traffic-spec-source-capabilities-v11")
                      for suffix in ("c42-class-split-v5-r9", "c42-per-user-v1-r9"))
#: the operator's value attributes (2026-11-24): a number, a time, a count, posture fields or a per-user reading
VALUE_ATTRIBUTES = ("kin.gear", "kin.engine_running", "env.civil_time", "ru.occupant_count", "ru.unladen_mass",
                    "ru.rider_posture", "st.curvature", "st.grade", "st.sight_distance", "st.sight_along_way")
#: kinds newer than the CARLA manifests, treated as declared absent where a manifest does not list them (operator, 2026-12-01)
UNLISTED_ABSENT = ("st.ramp_lane",)
#: per-entity states CARLA never gives: atom, entity, field path, the ontology's value for none (operator, 2026-12-01)
NOT_GIVEN = (("sig.hand_signal", "user", "sig.hand_signal", "no_signal"),
             ("sig.horn", "user", "sig.horn", False),
             ("sig.siren", "user", "sig.siren", False),
             ("sig.compression_brake", "user", "sig.compression_brake", False),
             ("sig.door_open", "user", "sig.doors_open", ()),
             ("sig.warning_lamp", "user", "sig.warning_lamps", ()),
             ("ru.disabled", "user", "disabled", False),
             ("dev.governs_sidewalk", "device", "governs_sidewalk", ()),
             ("dev.governs_parking_space", "device", "governs_parking_space", ()),
             ("dev.governs_crossing", "device", "governs_crossing", ()))
#: attributes of a device kind CARLA never gives: the device kind's atom, the device's field, the value every device
#: of that kind not stating the field is given (operator, 2026-12-17: a CARLA signal head is never covered)
ATTRIBUTES_NOT_GIVEN = (("dev.traffic_signal", "uncovered", True),)
#: the scene key of each entity a state not given is written on
ENTITIES = {"user": "users", "device": "devices"}
#: the generator's scene assumption ids and the ids of the same meaning the rules read (operator, 2026-12-01)
ASSUMPTION_ALIASES = (("asm.way_within_business_or_residential_district", "asm.business_or_residential_district"),
                      ("asm.way_outside_business_district", "asm.outside_business_district"),
                      # operator, 2026-12-08
                      ("asm.way_within_business_or_residential_district", "asm.inside_business_or_residential_district"),
                      ("asm.business_or_residential_district", "asm.inside_business_or_residential_district"))
#: the declared fact of an organized travel group (pipeline side only: the verifier's intake gets no metadata)
TRAVEL_GROUP_FACT = "fact.same_travel_group"
#: the generator's declared intention ids and the ids of the same meaning the rules read (operator, 2026-12-03)
INTENT_ALIASES = (("int.left_turn", "int.turn_left"),)
#: the declared fact ids the intake writes and the ids of the same meaning the rules read (operator, 2026-12-03)
FACT_ALIASES = ((TRAVEL_GROUP_FACT, "fact.travelling_in_same_organized_group"),)
#: a lane leaving the map: its entrance end farther than this from every intersection, within this of the
#: map's extent, in m (operator, 2026-12-09)
OFFMAP_EXITS = (20.0, 2.0)


@dataclass(frozen=True)
class GroupRecord:
    """Where a producer records an organized travel group: the places that may hold it (a file of the
    recording's folder, the keys to its variable assignments), the assignment's name and kind, and the
    role its subject plays."""
    places: tuple[tuple[str, tuple[str, ...]], ...]
    assignment: str
    kind: str
    subject_role: str


#: per profile, its producer's record of a travel group (operator, 2026-12-01)
GROUP_RECORDS = {"carla": GroupRecord(
    places=(("evidence/accepted_case_definition.json", ("variable_assignments",)),
            ("metadata.json", ("published_record", "variable_assignments")),
            ("metadata.json", ("acceptance", "definition", "variable_assignments"))),
    assignment="caravan_membership", kind="world_setup", subject_role="ego")}
CARLA = Profile(
    name="carla", version="carla-intake-v9", sources=CARLA_SOURCES, value_attributes=VALUE_ATTRIBUTES,
    unlisted_absent=UNLISTED_ABSENT,
    ruling="operator 2026-11-24: in the CARLA training data, each recording's own manifest decides: a road-user class, "
           "structure kind or device kind it declares absent is a thing CARLA does not produce, declared exact and not "
           "present; value attributes and the abstract st.travel_region stay absent; "
           "operator 2026-12-01: a CARLA driver never gives a hand signal: sig.hand_signal is declared exact and every "
           "road user not stating one is given no_signal; the boolean states (horn, siren, compression brake, door "
           "open, warning lamp, disabled, a device's sidewalks, parking spaces and crosswalks) are treated alike, "
           "and a state or a kind newer than the manifests (st.ramp_lane) that the manifest does not list is treated "
           "as one it declares absent; "
           "operator 2026-12-09: a lane whose entrance end lies at the map edge enters none of the scene's "
           "intersections; "
           "operator 2026-12-17: a CARLA signal head is never covered: every traffic signal not stating uncovered is "
           "given uncovered true",
    not_given=NOT_GIVEN, assumption_aliases=ASSUMPTION_ALIASES, intent_aliases=INTENT_ALIASES,
    fact_aliases=FACT_ALIASES, offmap_exits=OFFMAP_EXITS, attributes_not_given=ATTRIBUTES_NOT_GIVEN)
PROFILES = {p.name: p for p in (CARLA,)}


def _sha(b: bytes) -> str:
    return hashlib.sha256(b).hexdigest()


def _indent2(b: bytes, where: str) -> dict:
    """A JSON file written as `json.dumps(indent=2)` and a newline, the only layout rewritten in place."""
    doc = json.loads(b)
    if (json.dumps(doc, indent=2) + "\n").encode("utf-8") != b:
        raise IntakeError(f"{where}: not written as json.dumps(indent=2); its layout would not be kept")
    return doc


def _dump2(doc: dict) -> bytes:
    return (json.dumps(doc, indent=2) + "\n").encode("utf-8")


# ---------------------------------------------------------------------------------------------
# The target ontology and the rule
# ---------------------------------------------------------------------------------------------
def membership(atom: str, kinds: Kinds) -> str | None:
    """The list kind an atom is a membership of (`user`, `structure`, `device`), or None."""
    fam, _, name = atom.partition(".")
    if fam == "ru" and name in kinds.classes:
        return "user"
    if fam == "st" and name in kinds.structures:
        return "structure"
    if fam == "dev" and name in kinds.devices:
        return "device"
    return None


def target(library: Path, profile: Profile) -> dict:
    """The target ontology (atom ids, kinds, digests), refused when the profile's lists do not fit it."""
    ids = atom_ids(library / IDS)
    kinds = Kinds.from_library(library / "splits/full")
    listed = profile.value_attributes + tuple(a for a, *_ in profile.not_given)
    bad = [a for a in listed if a not in ids or membership(a, kinds)] \
        + [a for a, entity, _f, _v in profile.not_given if entity not in ENTITIES] \
        + [a for a in profile.unlisted_absent if not membership(a, kinds) or a[3:] in kinds.abstract] \
        + [a for a, _f, _v in profile.attributes_not_given if a not in ids or membership(a, kinds) != "device"]
    if bad:
        raise IntakeError(f"profile {profile.name}: {bad} are not attribute atoms of the target ontology")
    atoms_md = library.parent / "ontology/ATOMS.md"
    return {"ids": ids, "kinds": kinds,
            "digests": {"atoms_md_sha256": _sha(atoms_md.read_bytes()),
                        "atom_ids_sha256": _sha("\n".join(sorted(ids)).encode("utf-8")), "kinds_sha256": kinds.digest}}


def classify(atoms: dict[str, str], profile: Profile, onto: dict) -> dict:
    """One manifest's rule: its converted atoms (atom → list kind) with those it did not list apart, its
    excepted `absent` atoms with their group, the target ontology's other atoms it does not list, and the
    states not given it declares `exact` (atom → `absent` or `unlisted`, as the manifest had it)."""
    kinds = onto["kinds"]
    converted, excepted, unlisted = {}, {}, []
    not_given = {a: ("unlisted" if a not in atoms else "absent") for a, *_ in profile.not_given
                 if atoms.get(a, "absent") == "absent"}
    for a in sorted(a for a in set(onto["ids"]) | set(atoms) if atoms.get(a, "absent") == "absent" and a not in not_given):
        m = membership(a, kinds)
        if a not in atoms and a not in profile.unlisted_absent:
            unlisted.append(a)
        elif m and not (m == "structure" and a[3:] in kinds.abstract):
            converted[a] = m
        elif m:
            excepted[a] = "abstract kind"
        elif a in profile.value_attributes:
            excepted[a] = "value attribute"
        else:
            excepted[a] = "attribute beyond the lists"
    return {"converted": converted, "converted_unlisted": sorted(a for a in converted if a not in atoms),
            "excepted": excepted, "unlisted": unlisted, "not_given": not_given}


# ---------------------------------------------------------------------------------------------
# The delivery read
# ---------------------------------------------------------------------------------------------
def read_delivery(delivery: Path, profile: Profile) -> dict:
    """A delivery's rows, manifests and overlay record, refused unless every recording is an accepted
    demo-train member and every manifest's source is the profile's."""
    try:
        record = json.loads((delivery / "OVERLAY.json").read_bytes())
    except (OSError, ValueError) as e:
        raise IntakeError(f"{delivery}: no overlay record ({e})") from None
    if record.get("split") != "training":
        raise IntakeError(f"{delivery}: not a training output (split {record.get('split')!r})")
    rows = list(csv.DictReader(io.StringIO((delivery / "recordings.csv").read_text(encoding="utf-8"))))
    members = {}
    for m in json.loads((delivery / f"sets/{SET}/selection.json").read_bytes()).get("members") or []:
        members.setdefault(m.get("recording_id"), []).append(m)
    for r in rows:
        ms = members.get(r["recording_id"], [])
        if not ms or any(m.get("set") != SET or m.get("status") != "accepted" for m in ms) \
                or not all(r[k].startswith(WORK) for k in ("trace", "metadata")):
            raise IntakeError(f"recording {r['recording_id']}: not an accepted {SET} member under {WORK}")
    listed = {r["trace"] for r in rows}
    stray = [str(p.relative_to(delivery)) for p in delivery.rglob("trace.json") if str(p.relative_to(delivery)) not in listed]
    if stray:
        raise IntakeError(f"{delivery}: traces recordings.csv does not list: {stray[:6]}")
    rels = [SHARED] + sorted(str(p.relative_to(delivery)) for p in (delivery / "sets").glob("*/manifest.json")) \
        + [str(Path(r["trace"]).parent / "manifest.json") for r in rows]
    accepted = set(profile.sources) | {s + "+" + profile.version for s in profile.sources}
    manifests = {}
    for rel in rels:
        b = (delivery / rel).read_bytes()
        doc = _indent2(b, f"{delivery}/{rel}")
        if doc.get("source") not in accepted:
            raise IntakeError(f"{delivery}/{rel}: source {doc.get('source')!r} is not one profile {profile.name} accepts "
                              f"{sorted(profile.sources)}")
        manifests[rel] = (b, doc)
    return {"path": delivery, "rows": rows, "record": record, "manifests": manifests}


# ---------------------------------------------------------------------------------------------
# Rewriting
# ---------------------------------------------------------------------------------------------
def convert_manifest(doc: dict, rule: dict, profile: Profile) -> dict:
    out = dict(doc)
    out["atoms"] = {a: ("exact" if a in rule["converted"] or a in rule["not_given"] else v) for a, v in doc["atoms"].items()}
    out["atoms"].update((a, "exact") for a in sorted(set(rule["converted"]) | set(rule["not_given"])) if a not in doc["atoms"])
    if not doc["source"].endswith("+" + profile.version):
        out["source"] = doc["source"] + "+" + profile.version
    return out


def _token(kind):
    def check(s: str):
        v = kind(s)
        if (repr(v) if kind is float else str(v)) != s:
            raise IntakeError(f"the number {s!r} would not keep its text")
        return v
    return check


def fold_aliases(pairs: tuple[tuple[str, str], ...]) -> dict[str, list[str]]:
    """The (data id, alias) pairs as data id to its aliases, in table order."""
    out: dict[str, list[str]] = {}
    for data_id, alias in pairs:
        out.setdefault(data_id, []).append(alias)
    return out


def alias_assumptions(scene: dict, aliases: dict[str, list[str]], added: Counter) -> None:
    """Add, after each entry of the scene's `assumptions` whose id has aliases the list does not state,
    those aliases in order with the same value; `added` counts the scenes given an alias of each data id."""
    asm = scene.get("assumptions")
    if not asm:
        return
    have, out = {e[0] for e in asm}, []
    for e in asm:
        out.append(e)
        new = [a for a in aliases.get(e[0], ()) if a not in have]
        for alias in new:
            out.append([alias, e[1]])
            have.add(alias)
        if new:
            added[e[0]] += 1
    scene["assumptions"] = out


def alias_intents(scene: dict, aliases: dict[str, str], added: Counter) -> None:
    """Add, right after each value of an intent record whose id has an alias the record does not state,
    the alias with the same value; `added` counts the scenes given each data id's alias."""
    hit = set()
    for rec in scene.get("intents") or []:
        have, out = {v[0] for v in rec.get("values") or []}, []
        for v in rec.get("values") or []:
            out.append(v)
            alias = aliases.get(v[0])
            if alias and alias not in have:
                out.append([alias, v[1]])
                have.add(alias)
                hit.add(v[0])
        if "values" in rec:
            rec["values"] = out
    added.update(hit)


def alias_facts(scene: dict, aliases: dict[str, str], added: Counter) -> None:
    """Add, right after each fact record whose id has an alias the scene does not state for the same
    subjects, the alias's record with those subjects and the same value; `added` counts the scenes given
    each data id's alias."""
    facts = scene.get("facts")
    if not facts:
        return
    key = lambda i, f: (i, tuple(f.get("users") or ()), tuple(f.get("regions") or ()))
    have, out, hit = {key(f.get("id"), f) for f in facts}, [], set()
    for f in facts:
        out.append(f)
        alias = aliases.get(f.get("id"))
        if alias and key(alias, f) not in have:
            out.append({**f, "id": alias})
            have.add(key(alias, f))
            hit.add(f["id"])
    scene["facts"] = out
    added.update(hit)


def _seg_dist(p, a, b) -> float:
    dx, dy = b[0] - a[0], b[1] - a[1]
    n = dx * dx + dy * dy
    t = 0.0 if n == 0 else max(0.0, min(1.0, ((p[0] - a[0]) * dx + (p[1] - a[1]) * dy) / n))
    return math.hypot(p[0] - (a[0] + t * dx), p[1] - (a[1] + t * dy))


def _poly_dist(p, poly) -> float:
    """The distance from a point to a polygon (0 inside it)."""
    n, inside = len(poly), False
    for i in range(n):
        (x1, y1), (x2, y2) = poly[i], poly[(i + 1) % n]
        if (y1 > p[1]) != (y2 > p[1]) and p[0] < x1 + (p[1] - y1) * (x2 - x1) / (y2 - y1):
            inside = not inside
    if n >= 3 and inside:
        return 0.0
    return min(_seg_dist(p, poly[i], poly[(i + 1) % n]) for i in range(n))


def _entrance_end(b: list, d: list) -> tuple[float, float]:
    """The end of a lane's boundary `b` it is travelled towards along `d`: for a strip (an even number of at
    least four points, one side then the other reversed) the middle of the joining edge further along `d`,
    otherwise the centre of the points within 0.5 m of the farthest along it."""
    along = lambda q: q[0] * d[0] + q[1] * d[1]
    mid = lambda pts: (sum(q[0] for q in pts) / len(pts), sum(q[1] for q in pts) / len(pts))
    n = len(b)
    if n >= 4 and n % 2 == 0:
        e1, e0 = mid([b[n // 2 - 1], b[n // 2]]), mid([b[n - 1], b[0]])
        return e1 if along(e1) >= along(e0) else e0
    top = max(along(q) for q in b)
    return mid([q for q in b if along(q) >= top - 0.5])


def mark_offmap_exits(scene: dict, d_int: float = 20.0, d_edge: float = 2.0, *, lanes: frozenset) -> list:
    """Give `enters_intersection` null to each structure of a kind in `lanes` whose `lane` states a
    `direction`, `leads_to` [] and no `enters_intersection`, that has a boundary, and whose entrance end lies
    more than `d_int` m from every intersection polygon of the scene (or the scene has none) and within
    `d_edge` m of the box around every structure's boundary and position; the ids given it."""
    structs = scene.get("structures") or []
    todo = [x for x in structs if x.get("kind") in lanes and isinstance(x.get("lane"), dict)
            and "enters_intersection" not in x["lane"] and x["lane"].get("leads_to") == []
            and x["lane"].get("direction") and len(x.get("boundary") or []) >= 2]
    if not todo:
        return []
    pts = [q for x in structs for q in (x.get("boundary") or [])] + [x["position"] for x in structs if x.get("position")]
    x0, x1 = min(q[0] for q in pts), max(q[0] for q in pts)
    y0, y1 = min(q[1] for q in pts), max(q[1] for q in pts)
    polys = [x["boundary"] for x in structs if x.get("kind") == "intersection" and x.get("boundary")]
    marked = []
    for x in todo:
        e = _entrance_end(x["boundary"], x["lane"]["direction"])
        if min(e[0] - x0, x1 - e[0], e[1] - y0, y1 - e[1]) <= d_edge \
                and all(_poly_dist(e, poly) > d_int for poly in polys):
            x["lane"]["enters_intersection"] = None
            marked.append(x.get("id"))
    return marked


def state_not_given(scene: dict, not_given: tuple, given: Counter, stated: Counter) -> None:
    """Give every road user or device of the scene that does not state a state not given (atom, entity,
    field path, value) the ontology's value for none; `given` counts the entries given it, `stated` those
    that already state a value."""
    for atom, entity, path, none in not_given:
        *outer, key = path.split(".")
        for e in scene.get(ENTITIES[entity]) or []:
            holder = e
            for k in outer:
                if holder.get(k) is None:
                    holder[k] = {}
                holder = holder[k]
            if holder.get(key) is None:
                holder[key] = list(none) if isinstance(none, tuple) else none
                given[atom] += 1
            else:
                stated[atom] += 1


def group_record(folder: Path, meta: dict, where: GroupRecord | None) -> dict:
    """The producer's record of the recording's travel group (`roles` front to rear, whether outsiders stay
    outside, the places read), from every place that holds it, or the reason there is none."""
    found = {}
    for f, keys in (where.places if where else ()):
        try:
            doc = meta if f == "metadata.json" else json.loads((folder / f).read_bytes()) if (folder / f).is_file() else {}
        except ValueError:
            return {"reason": f"{f} is not JSON"}
        for k in keys:
            doc = doc.get(k) if isinstance(doc, dict) else None
        if isinstance(doc, dict) and doc.get(where.assignment) is not None:
            found[f + ":" + ".".join(keys)] = doc[where.assignment]
    if not found:
        return {"reason": "no record"}
    if len({json.dumps(v, sort_keys=True) for v in found.values()}) > 1:
        return {"reason": f"the records at {sorted(found)} differ"}
    rec = next(iter(found.values()))
    value = rec.get("value") if isinstance(rec, dict) else None
    roles = value.get("ordering_front_to_rear") if isinstance(value, dict) else None
    if rec.get("kind") != where.kind or not isinstance(roles, list) or not all(isinstance(x, str) for x in roles) \
            or len(set(roles)) != len(roles) or sorted(value.get("members") or []) != sorted(roles) \
            or where.subject_role not in roles:
        return {"reason": f"the record is not a {where.kind} {where.assignment} ordering its members, "
                          f"{where.subject_role} among them"}
    return {"roles": roles, "subject_role": where.subject_role,
            "outsiders_stay_outside": value.get("outsider_becomes_member") is False, "places": sorted(found)}


def travel_group(scenes: list[dict], group: dict, lanes: frozenset) -> dict:
    """Match the record's roles to the road users in the subject's lane at the first scene, front to rear
    along the subject's heading, and add the travel group's fact for every ordered pair of road users
    present in each scene that it decides and the scene does not state; the record of what was written,
    or the reason nothing was."""
    if "reason" in group:
        return group
    s0 = scenes[0]
    users = {u.get("track"): u for u in s0.get("users") or []}
    subject = s0.get("subject")
    if subject not in users:
        return {"reason": "the first scene's subject is none of its road users"}
    obs = s0.get("occupancy_observed")
    unobserved = sorted(set(users) - (set(users) if obs is True else set(obs) if isinstance(obs, list) else set()))
    if unobserved:
        return {"reason": f"the occupancy of {unobserved} is not observed at the first scene"}
    kinds = {st.get("id"): st.get("kind") for st in s0.get("structures") or []}
    occupies = s0.get("occupies") or []
    held = sorted({r for t, r in occupies if t == subject and kinds.get(r) in lanes})
    if len(held) != 1:
        return {"reason": f"the subject occupies {len(held)} lanes at the first scene"}
    lane = held[0]
    column = sorted({t for t, r in occupies if r == lane})
    heading = (users[subject].get("kin") or {}).get("heading")
    pos = {t: (users[t].get("kin") or {}).get("position") if t in users else None for t in column}
    if not heading or any(p is None for p in pos.values()):
        return {"reason": "the subject's heading or the position of a road user in its lane is not given"}
    along = {t: pos[t][0] * heading[0] + pos[t][1] * heading[1] for t in column}
    if len(set(along.values())) != len(column):
        return {"reason": "two road users in the subject's lane are level along its heading"}
    column.sort(key=lambda t: -along[t])
    roles = group["roles"]
    if len(column) != len(roles):
        return {"reason": f"{len(column)} road users occupy the subject's lane {lane}; the record orders {len(roles)}"}
    if column.index(subject) != roles.index(group["subject_role"]):
        return {"reason": f"the subject is road user {column.index(subject) + 1} from the front of lane {lane}, "
                          f"not the record's {group['subject_role']}"}
    members, outsiders = set(column), set()
    written, stated = Counter(), 0
    for s in scenes:
        members.update(new for old, new in s.get("links") or [] if old in members)
        have = {(f.get("id"), tuple(f.get("users") or ()), tuple(f.get("regions") or ())) for f in s.get("facts") or []}
        present = [u.get("track") for u in s.get("users") or []]
        add = []
        for a in present:
            for b in present:
                inside = (a in members) + (b in members)
                if a == b or inside == 0 or inside == 1 and not group["outsiders_stay_outside"]:
                    continue
                if (TRAVEL_GROUP_FACT, (a, b), ()) in have:
                    stated += 1
                    continue
                value = inside == 2
                add.append({"id": TRAVEL_GROUP_FACT, "users": [a, b], "value": value})
                written[str(value).lower()] += 1
                outsiders.update(x for x in (a, b) if x not in members)
        if add:
            s["facts"] = (s.get("facts") or []) + add
    return {"lane": lane, "tracks": dict(zip(roles, column)), "outsiders": sorted(outsiders),
            "written": {k: written[k] for k in ("true", "false")}, "stated": stated, "places": group["places"]}


def list_fact(manifest: bytes, fact: str) -> bytes:
    """The manifest with `fact` in its `facts`."""
    doc = json.loads(manifest)
    if fact in (doc.get("facts") or []):
        return manifest
    doc["facts"] = list(doc.get("facts") or []) + [fact]
    return _dump2(doc)


def attribute_not_given(scene: dict, attributes: tuple, given: Counter, stated: Counter) -> None:
    """Give every device of the scene whose kind is that of an attribute not given (device kind atom, field,
    value) and that does not state the field the value; counted under `<atom>.<field>`."""
    for atom, field, value in attributes:
        for e in scene.get("devices") or []:
            if e.get("kind") != atom[len("dev."):]:
                continue
            if e.get(field) is None:
                e[field] = value
                given[f"{atom}.{field}"] += 1
            else:
                stated[f"{atom}.{field}"] += 1


def convert_trace(args: tuple) -> dict:
    """Rewrite one trace (in a worker process) by its own manifest's converted atoms and states not given,
    the profile's aliases (`aliases`: assumption, intent and fact aliases by kind) and its travel group;
    its record. Facts are aliased after the travel group is written."""
    rid, src, dst, want_sha, drop, aliases, not_given, group, lanes, offmap, attributes = args
    raw = Path(src).read_bytes()
    got = _sha(raw)
    if got != want_sha:
        raise IntakeError(f"recording {rid}: its trace's sha256 {got} is not the {want_sha} its metadata states")
    doc = json.loads(raw, parse_float=_token(float), parse_int=_token(int))
    del raw
    removed = {k: Counter() for k in LISTS}
    aliased, given, stated = Counter(), Counter(), Counter()
    exits, exit_scenes = Counter(), 0
    for scene in doc["scenes"]:
        alias_assumptions(scene, aliases["assumptions"], aliased)
        alias_intents(scene, aliases["intents"], aliased)
        for kind, (key, lst, pos) in LISTS.items():
            gone = set(drop[kind])
            for e in scene.get(key) or []:
                extra = [k for k in e if "unobserved" in k and k != lst]
                if extra:
                    raise IntakeError(f"recording {rid} t={scene.get('t')}: {kind} key {extra}, an unobserved list "
                                      "the trace format does not have")
                p = e.get(pos)
                hit = sorted(gone & set(p if isinstance(p, list) else [p] if p is not None else []))
                if hit:
                    raise IntakeError(f"recording {rid} t={scene.get('t')}: a {kind} lists {hit} positively, a class "
                                      "or kind its manifest declares absent")
                un = e.get(lst)
                if un:
                    kept = [c for c in un if c not in gone]
                    if len(kept) != len(un):
                        removed[kind].update(c for c in un if c in gone)
                        e[lst] = kept
        state_not_given(scene, not_given, given, stated)
        attribute_not_given(scene, attributes, given, stated)
        if offmap:
            hit = mark_offmap_exits(scene, *offmap, lanes=lanes)
            exits.update(hit)
            exit_scenes += bool(hit)
    group = travel_group(doc["scenes"], group, lanes)
    for scene in doc["scenes"]:
        alias_facts(scene, aliases["facts"], aliased)
    text =json.dumps(doc, separators=(",", ":"), allow_nan=False).encode("utf-8")
    del doc
    Path(dst).parent.mkdir(parents=True, exist_ok=True)
    Path(dst).write_bytes(text)
    return {"recording_id": rid, "trace_sha256_before": want_sha, "trace_sha256": _sha(text),
            "removed": {LISTS[k][1] if k == "user" else f"{k} {LISTS[k][1]}": dict(sorted(c.items()))
                        for k, c in removed.items()},
            "aliased": dict(sorted(aliased.items())),
            "not_given": {a: {"given": given[a], "stated": stated[a]}
                          for a in [a for a, *_ in not_given] + [f"{a}.{f}" for a, f, _v in attributes]},
            "offmap_exits": {"lanes": sorted(exits, key=lambda i: (str(type(i)), i)), "scenes": exit_scenes,
                             "entries": sum(exits.values())},
            "travel_group": group}


def _link_or_copy(src: Path, dst: Path) -> bool:
    try:
        os.link(src, dst)
        return True
    except OSError:
        shutil.copyfile(src, dst)
        return False


def write_delivery(d: dict, out: Path, profile: Profile, onto: dict, meta: dict, jobs: int, min_free_gb: float) -> dict:
    delivery, rows = d["path"], d["rows"]
    rules = {rel: classify(doc["atoms"], profile, onto) for rel, (_b, doc) in d["manifests"].items()}
    files = sorted(str(p.relative_to(delivery)) for p in delivery.rglob("*") if p.is_file())
    videos = {f for f in files if Path(f).name == VIDEO}
    estimate = sum((delivery / f).stat().st_size for f in files if f not in videos)
    free = shutil.disk_usage(out.parent).free
    if free - estimate < min_free_gb * 1e9:
        raise IntakeError(f"{out}: writing about {estimate / 1e9:.1f} GB would leave {(free - estimate) / 1e9:.1f} GB "
                          f"free, under {min_free_gb} GB")
    in_overlay = (delivery / "OVERLAY.json").read_bytes()
    old = {}
    current = (d["record"].get("intake") or d["record"]).get("recordings") or {}
    for r in rows:
        m = _indent2((delivery / r["metadata"]).read_bytes(), f"recording {r['recording_id']} metadata")
        mrel = str(Path(r["trace"]).parent / "manifest.json")
        msha = _sha(d["manifests"][mrel][0])
        rec = current.get(r["recording_id"]) or {}
        if m.get("recording_id") != r["recording_id"] or m.get("manifest_sha256") != msha \
                or rec.get("trace_sha256") != m.get("trace_sha256") or rec.get("manifest_sha256") != msha:
            raise IntakeError(f"recording {r['recording_id']}: its manifest or trace is not the one its metadata and "
                              "the overlay record state")
        old[r["recording_id"]] = m
    tmp = out.with_name(out.name + ".partial")
    if tmp.exists():
        shutil.rmtree(tmp)
    try:
        tmp.mkdir(parents=True)
        man_out = {rel: _dump2(convert_manifest(doc, rules[rel], profile))
                   for rel, (_b, doc) in d["manifests"].items()}
        converted = {rel: _sha(b) for rel, b in man_out.items()}      # a group's manifest before any fact is listed
        traces = {r["trace"] for r in rows}
        metas = {r["metadata"] for r in rows}
        copied = linked = 0
        for f in files:
            if f in traces or f in metas or f == "OVERLAY.json":
                continue
            (tmp / f).parent.mkdir(parents=True, exist_ok=True)
            if f in man_out:
                (tmp / f).write_bytes(man_out[f])
            elif f in videos:
                linked += _link_or_copy(delivery / f, tmp / f)
                copied += 1
            else:
                shutil.copyfile(delivery / f, tmp / f)
                copied += 1
        work = []
        aliases = {"assumptions": fold_aliases(profile.assumption_aliases), "intents": dict(profile.intent_aliases),
                   "facts": dict(profile.fact_aliases)}
        lanes = frozenset(onto["kinds"].of_kind("lane"))
        for r in rows:
            rule = rules[str(Path(r["trace"]).parent / "manifest.json")]
            drop = {k: sorted(a[len(FAMILY[k]):] for a, m in rule["converted"].items() if m == k) for k in LISTS}
            states = tuple(s for s in profile.not_given if s[0] in rule["not_given"])
            group = group_record(delivery / Path(r["trace"]).parent, old[r["recording_id"]], GROUP_RECORDS.get(profile.name))
            work.append((r["recording_id"], str(delivery / r["trace"]), str(tmp / r["trace"]),
                         old[r["recording_id"]]["trace_sha256"], drop, aliases, states, group, lanes,
                         profile.offmap_exits, profile.attributes_not_given))
        if jobs <= 1 or len(work) <= 1:
            done = [convert_trace(w) for w in work]
        else:
            with ProcessPoolExecutor(min(jobs, len(work))) as pool:
                done = list(pool.map(convert_trace, work))
        recs, totals, aliased = {}, {}, Counter()
        not_given = {a: Counter() for a in [a for a, *_ in profile.not_given]
                     + [f"{a}.{f}" for a, f, _v in profile.attributes_not_given]}
        groups_written, group_reasons = Counter(), Counter()
        for r, t in zip(rows, done):
            rid = r["recording_id"]
            mrel = str(Path(r["trace"]).parent / "manifest.json")
            group = t["travel_group"]
            if "reason" in group:
                group_reasons[group["reason"]] += 1
            else:
                groups_written.update(group["written"])
                groups_written["recordings"] += any(group["written"].values())
            fixed = man_out[mrel]
            if "reason" not in group and any(group["written"].values()):
                fixed = list_fact(fixed, TRAVEL_GROUP_FACT)
            listed = json.loads(fixed).get("facts") or []
            for fid, alias in profile.fact_aliases:
                if fid in listed:
                    fixed = list_fact(fixed, alias)
            if fixed != man_out[mrel]:
                man_out[mrel] = fixed
                (tmp / mrel).write_bytes(fixed)
            m = dict(old[rid])
            m["trace_sha256"], m["manifest_sha256"] = t["trace_sha256"], _sha(man_out[mrel])
            mb = _dump2(m)
            (tmp / r["metadata"]).write_bytes(mb)
            recs[rid] = {"directory": str(Path(r["trace"]).parent), "trace_sha256_before": t["trace_sha256_before"],
                         "trace_sha256": t["trace_sha256"], "manifest_sha256_before": old[rid]["manifest_sha256"],
                         "manifest_sha256": m["manifest_sha256"],
                         "metadata_sha256_before": _sha((delivery / r["metadata"]).read_bytes()),
                         "metadata_sha256": _sha(mb), "removed": t["removed"], "aliased": t["aliased"],
                         "not_given": t["not_given"], "offmap_exits": t["offmap_exits"], "travel_group": group}
            aliased.update(t["aliased"])
            for a, c in t["not_given"].items():
                not_given[a].update(c)
                not_given[a]["recordings"] += bool(c["given"])
            for lst, c in t["removed"].items():
                tot = totals.setdefault(lst, {})
                for k, n in c.items():
                    tot[k] = tot.get(k, 0) + n
        groups = {}
        for rel, (b, doc) in d["manifests"].items():
            g = groups.setdefault(_sha(b), {"source": doc["source"], "manifest_sha256": converted[rel], "paths": 0,
                                            "recordings": 0, **rules[rel],
                                            "converted": sorted(rules[rel]["converted"])})
            g["paths"] += 1
            g["recordings"] += rel.startswith(WORK)
        block = {**meta, "input": {"path": str(delivery), "overlay_json_sha256": _sha(in_overlay)},
                 "files": {"manifests_rewritten": len(man_out), "traces_rewritten": len(done), "metadata_rewritten": len(rows),
                           "copied_unchanged": copied, "videos_hardlinked": linked},
                 "manifests": dict(sorted(groups.items())),
                 "removed_totals": {k: dict(sorted(v.items())) for k, v in sorted(totals.items())},
                 "aliased_totals": {"scenes": dict(sorted(aliased.items())),
                                    "recordings": sum(bool(r["aliased"]) for r in recs.values())},
                 "not_given_totals": {a: {k: c[k] for k in ("given", "stated", "recordings")} for a, c in not_given.items()},
                 "offmap_exit_totals": {"lanes": sum(len(r["offmap_exits"]["lanes"]) for r in recs.values()),
                                        "entries": sum(r["offmap_exits"]["entries"] for r in recs.values()),
                                        "recordings": sum(bool(r["offmap_exits"]["lanes"]) for r in recs.values())},
                 "travel_group_totals": {"written": {k: groups_written[k] for k in ("true", "false", "recordings")},
                                         "not_written": dict(sorted(group_reasons.items()))},
                 "recordings": recs}
        record = dict(d["record"])
        if "intake" in record:
            block["earlier"] = record["intake"]
        record["intake"] = block
        (tmp / "OVERLAY.json").write_text(json.dumps(record, indent=1) + "\n", encoding="utf-8")
        tmp.rename(out)
    except BaseException:
        shutil.rmtree(tmp, ignore_errors=True)
        raise
    return block


def build(profile: str | Profile, deliveries: list[str | Path], library: str | Path, jobs: int = 8,
          min_free_gb: float = 40.0, suffix: str | None = None) -> dict[str, dict]:
    """Write `<delivery>-<suffix>` (default: the profile's name) for each delivery, each on its own;
    returns each output's `intake` block by path."""
    profile = PROFILES[profile] if isinstance(profile, str) else profile
    library = Path(library).resolve()
    onto = target(library, profile)
    targets = [Path(p).resolve() for p in deliveries]
    if not targets or len(set(targets)) != len(targets):
        raise IntakeError("name each delivery to write once")
    outs = [t.with_name(f"{t.name}-{suffix or profile.name}") for t in targets]
    for o in outs:
        if o.exists() or o.with_name(o.name + ".partial").exists():
            raise IntakeError(f"{o} exists: the output is written once, into a new folder")
    script = Path(__file__).resolve()
    meta = {"profile": profile.name, "version": profile.version, "script": "pipeline/evaluation/overlays/" + script.name,
            "script_sha256": _sha(script.read_bytes()), "ruling": profile.ruling, "sources": list(profile.sources),
            "value_attributes": list(profile.value_attributes), "unlisted_absent": list(profile.unlisted_absent),
            "not_given": {a: {"field": f"{ENTITIES[e]}[].{p}", "value": list(v) if isinstance(v, tuple) else v}
                          for a, e, p, v in profile.not_given},
            "attributes_not_given": {f"{a}.{f}": {"field": f"devices[kind={a[4:]}].{f}", "value": v}
                                     for a, f, v in profile.attributes_not_given},
            "assumption_aliases": fold_aliases(profile.assumption_aliases),
            "intent_aliases": dict(profile.intent_aliases), "fact_aliases": dict(profile.fact_aliases),
            "offmap_exits": ({"intersection_beyond_m": profile.offmap_exits[0], "edge_within_m": profile.offmap_exits[1]}
                             if profile.offmap_exits else None),
            "travel_group": ({"fact": TRAVEL_GROUP_FACT, **asdict(GROUP_RECORDS[profile.name])}
                             if profile.name in GROUP_RECORDS else None),
            "ontology": onto["digests"]}
    return {str(o): write_delivery(read_delivery(t, profile), o, profile, onto, meta, jobs, min_free_gb)
            for t, o in zip(targets, outs)}


def main(argv: list[str]) -> int:
    p = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    p.add_argument("--profile", required=True, choices=sorted(PROFILES))
    p.add_argument("deliveries", nargs="+")
    p.add_argument("--library", default=str(PIPELINE / "library"))
    p.add_argument("--jobs", type=int, default=8)
    p.add_argument("--min_free_gb", type=float, default=40.0)
    p.add_argument("--suffix", help="the output folder's suffix (default: the profile's name)")
    a = p.parse_args(argv)
    try:
        recs = build(a.profile, a.deliveries, a.library, a.jobs, a.min_free_gb, a.suffix)
    except IntakeError as e:
        print(f"refused: {e}", file=sys.stderr)
        return 2
    summary = {out: {"manifests": {s: {"recordings": g["recordings"], "converted": len(g["converted"]),
                                       "converted_unlisted": g["converted_unlisted"],
                                       "excepted": g["excepted"], "unlisted": g["unlisted"],
                                       "not_given": g["not_given"]}
                                   for s, g in r["manifests"].items()},
                     "files": r["files"], "removed_totals": r["removed_totals"], "aliased_totals": r["aliased_totals"],
                     "not_given_totals": r["not_given_totals"], "travel_group_totals": r["travel_group_totals"]}
               for out, r in recs.items()}
    print(json.dumps(summary, indent=1))
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
