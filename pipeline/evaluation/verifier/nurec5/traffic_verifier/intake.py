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
is declared `exact`, and so is every kind the profile names as newer than its parser's manifests
where the manifest does not list it; the trace loses that class or kind from every road user's
`unobserved_classes` and every structure's and device's `unobserved_kinds`, so an entity not
classified with it is known not to be one. Every other `absent` atom stays absent: a value attribute
(a number, a time, a count, posture or a per-road-user reading, which no declaration can supply), an
abstract kind, and any other attribute. Any other atom the manifest does not list is not touched
(normalization declares it absent). A trace that lists positively a class or kind its manifest
declares absent contradicts its manifest and is refused. A profile whose parser's `absent` means
only that the source did not check (`absent_membership` false) converts no membership atom: every
class and kind its manifest declares absent stays absent, and the trace's unobserved lists are kept.

A profile may also name states its parser's road users or devices never give, each with the entity
that carries it, its field in the trace format and the ontology's value for none: where the manifest
declares such an atom `absent` or does not list it, it is declared `exact`, and every road user (or
device) of every scene that does not state the field is given that value; a value the trace states is
kept. An atom the manifest declares otherwise is left as it is, and no field of it is written.
A profile may also name attributes a device kind of its parser never gives, each with the device kind's
atom, the field and its value: every device of that kind, in every scene, that does not state the field
is given that value, whatever the manifest declares; a value the trace states is kept.

A profile may also name scene assumption aliases: a parser that states a scene's assumptions under its
own catalogue ids, where an id means, with the same polarity, what an id the rules read means. A data
id may have several aliases. In every scene whose `assumptions` list holds such a data id and not an
alias of it, that alias is added after the data's entry with the same value, the aliases in their table
order; the data's entry is kept, an alias the scene already states is left as it is, and no entry is
added to a scene that does not state the data id.
Intention and fact aliases work the same way: in each intent record whose `values` hold a data id and
not its alias, the alias is added right after the data's value; after each fact record of a data id
whose subjects the scene states no record of the alias for, a record of the alias with the same
subjects and value is added; and a manifest whose `facts` list a data id lists its alias too.

A profile may also mark the lanes leaving the map: a parser that writes `enters_intersection` only on
the lanes that approach an intersection, and whose scene holds the map cut off at its edge. In every
scene, each structure of kind `lane` or a kind refining it (the package's `kinds.json`, `lane_kinds`)
whose `lane` states a `direction` and `leads_to` `[]` and no `enters_intersection`, and which has a
boundary, is given `enters_intersection` `null` when its entrance end (the end it is travelled towards)
lies farther than the profile's distance from every intersection polygon of the scene (or the scene has
none) and within its distance of the box around every structure's boundary and position in the scene.
The end is, for a boundary of an even number of at least four points (a lane strip: one side, then the
other reversed), the middle of the edge joining the two sides that lies further along the direction;
for any other boundary, the centre of its points within 0.5 m of the farthest along it. A key the scene
states is never changed.

A profile may also complete the ways a structure lies on (`ways_through`): a parser that names, in a
structure's `ways`, a region that is not a highway (a lane naming the roadway it lies on), where
`st.on_way` is the highway a structure lies on. In every scene, such a structure also names every
highway that region lies on, read through that region's own `ways` (and on, through any region that
is not a highway); what it named stays, and nothing is read from geometry or nearness. The record
lists the structures completed.

The CARLA profile implements the operator's ruling of 2026-11-24 for the CARLA data and the operator's
decisions of 2026-12-01: a CARLA road user never gives a hand signal (`sig.hand_signal`, given
`no_signal`, "no arm signal given" in ATOMS.md), sounds a horn or a siren, applies a compression
brake, opens a door or lights a warning lamp, and is never disabled (each given `false` or the empty
list); a CARLA device governs no sidewalk, parking space or crosswalk by a record of its own (the
empty list); such a state, or the kind `st.ramp_lane` (newer than the CARLA manifests), that the
manifest does not list is treated as one it declares absent; and the aliases
`asm.way_within_business_or_residential_district` is `asm.business_or_residential_district`,
`asm.way_outside_business_district` is `asm.outside_business_district`, `int.left_turn` is
`int.turn_left` and `fact.same_travel_group` is `fact.travelling_in_same_organized_group`; the
operator's decision of 2026-12-08: both `asm.way_within_business_or_residential_district` and
`asm.business_or_residential_district` are also `asm.inside_business_or_residential_district`; and the
operator's ruling of 2026-12-09: a lane whose entrance end lies at the map edge (more than 20 m from
every intersection, within 2 m of the map's extent) enters none of the scene's intersections; and the
operator's ruling of 2026-12-17: a CARLA signal head is never covered, so every traffic signal not stating
`uncovered` is given `true`. It is the same rule, lists,
states and aliases as the pipeline's own intake of deliveries (profile `carla`, version
`carla-intake-v9`), which in
addition admits only the manifest sources of the deliveries it was written for, and derives the
declared fact `fact.same_travel_group` from each recording's metadata; the verifier receives a trace
and a manifest and no metadata, so it does not derive that fact.

The NuRec profile implements the operator's decision of 2026-12-15 for real-world data reconstructed
from recorded drives (NuRec ClipGT): its manifest declares a class, kind or state absent where the
source did not check it, and declares `exact` what a review found absent, so no membership atom is
converted, no state is given, and no lane is marked as leaving the map; it takes the CARLA profile's
assumption, intention and fact aliases, which state what the ids mean whatever the source; and,
by the operator's decision of 2026-12-28, a structure that lies on a roadway lies on the highway that
roadway lies on (`ways_through`).

A profile may also state the values of reading parameters that are properties of its source, such as
the step bound of `headingSince`, the largest gap between consecutive scenes it integrates across,
which follows the source's scene period: the rules are then monitored under a copy of the package's
reading with each such parameter given the profile's value, in the reading's unit (`reading`); the
package's reading is not changed, and the intake record names each value replaced. The NuRec profile
gives that step bound 110 ms (operator, 2026-12-15): its scenes come every 100 ms, some 101 ms.
"""
from __future__ import annotations

import json
import math
from collections import Counter
from dataclasses import dataclass
from pathlib import Path


class IntakeError(ValueError):
    pass


@dataclass(frozen=True)
class Profile:
    """One parser's post-processing: `name`, `version` (the suffix a taken-in manifest's `source`
    gets), the attributes its rule leaves `absent`, the membership atoms it treats as declared absent
    where a manifest does not list them, the ruling it implements, its states not given (atom, the
    entity carrying it, its field path in the trace format, the ontology's value for none), its
    aliases (data id, alias) of scene assumptions, declared intentions and declared facts, the reach
    (distance from every intersection, distance to the map's edge, in m) by which a lane leaving the map
    enters none, if it marks such lanes, whether a membership atom its manifests declare absent is
    one the parser does not produce (`absent_membership`), converted to exact, or one it did not check,
    the reading values that are properties of its source (name, value, unit), the attributes a device
    kind never gives (the kind's atom, the field, the value given), and whether a structure whose `ways`
    names a region that is not a highway takes the highways that region lies on (`ways_through`)."""
    name: str
    version: str
    value_attributes: tuple[str, ...]
    unlisted_absent: tuple[str, ...]
    ruling: str
    not_given: tuple[tuple[str, str, str, object], ...]
    assumption_aliases: tuple[tuple[str, str], ...]
    intent_aliases: tuple[tuple[str, str], ...] = ()
    fact_aliases: tuple[tuple[str, str], ...] = ()
    offmap_exits: tuple[float, float] | None = None
    absent_membership: bool = True
    parameters: tuple[tuple[str, object, str], ...] = ()
    attributes_not_given: tuple[tuple[str, str, object], ...] = ()
    ways_through: bool = False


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
#: attributes of a device kind CARLA never gives: the kind's atom, the field, the value (operator, 2026-12-17)
ATTRIBUTES_NOT_GIVEN = (("dev.traffic_signal", "uncovered", True),)
#: the scene key of each entity a state not given is written on
ENTITIES = {"user": "users", "device": "devices"}
#: the generator's scene assumption ids and the ids of the same meaning the rules read (operator, 2026-12-01)
ASSUMPTION_ALIASES = (("asm.way_within_business_or_residential_district", "asm.business_or_residential_district"),
                      ("asm.way_outside_business_district", "asm.outside_business_district"),
                      # operator, 2026-12-08
                      ("asm.way_within_business_or_residential_district", "asm.inside_business_or_residential_district"),
                      ("asm.business_or_residential_district", "asm.inside_business_or_residential_district"))
#: the generator's declared intention ids and the ids of the same meaning the rules read (operator, 2026-12-03)
INTENT_ALIASES = (("int.left_turn", "int.turn_left"),)
#: declared fact ids and the ids of the same meaning the rules read (operator, 2026-12-03)
FACT_ALIASES = (("fact.same_travel_group", "fact.travelling_in_same_organized_group"),)
#: a lane leaving the map: its entrance end farther than this from every intersection, within this of the
#: map's extent, in m (operator, 2026-12-09)
OFFMAP_EXITS = (20.0, 2.0)
CARLA = Profile(
    name="carla", version="carla-intake-v9", value_attributes=VALUE_ATTRIBUTES,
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
NUREC = Profile(
    name="nurec", version="nurec-intake-v2", value_attributes=VALUE_ATTRIBUTES, unlisted_absent=(),
    ruling="operator 2026-12-15: in NuRec ClipGT data reconstructed from recorded drives, an atom the manifest "
           "declares absent is one the source did not check, and one a review found absent is declared exact: "
           "every road-user class, structure kind, device kind and state declared absent stays absent; the "
           "assumption, intention and fact aliases are the CARLA profile's; "
           "operator 2026-12-15: its scenes come every 100 ms (some 101 ms), so the step bound of headingSince is "
           "110 ms; "
           "operator 2026-12-28: a structure that lies on a roadway lies on the highway that roadway lies on: a "
           "structure whose ways name a region that is not a highway also names the highways that region lies on",
    not_given=(), assumption_aliases=ASSUMPTION_ALIASES, intent_aliases=INTENT_ALIASES,
    fact_aliases=FACT_ALIASES, absent_membership=False, ways_through=True,
    parameters=(("p.heading_since_step_carla_scene_graph", 110, "ms"),))
PROFILES = {p.name: p for p in (CARLA, NUREC)}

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


def ways_through(scene: dict) -> list:
    """In place: a structure whose `ways` names a region that is not a highway (a lane naming its
    roadway) also names every highway that region lies on, read through that region's own `ways`
    (transitively); what the structure named stays. The trace's own relations only: nothing from
    geometry or nearness. Returns the ids of the structures that took a highway."""
    st = {x.get("id"): x for x in scene.get("structures") or []}
    highway = {i for i, x in st.items() if x.get("kind") == "highway"}

    def highways(r, seen) -> set:
        out = set()
        for w in (st.get(r) or {}).get("ways") or []:
            if w in highway:
                out.add(w)
            elif w not in seen:
                seen.add(w)
                out |= highways(w, seen)
        return out

    hit = []
    for i, x in st.items():
        ways = x.get("ways") or []
        if not ways or all(w in highway for w in ways):
            continue
        add = sorted(highways(i, {i}) - set(ways), key=lambda v: (str(type(v)), v))
        if add:
            x["ways"] = list(ways) + add
            hit.append(i)
    return hit


def reading(name: str, src: Path, out: Path) -> tuple[Path, dict]:
    """The reading the rules are monitored under with profile `name`: `src` itself when the profile states
    no parameter the reading holds, else a copy written to `out` with each such parameter given the
    profile's value; and the record {parameter: {"reading": value, "profile": value}}, a parameter the
    reading does not hold recorded as {"reading": None}. A unit that differs from the reading's is refused."""
    if name not in PROFILES:
        raise IntakeError(f"no intake profile {name!r}; the package has {sorted(PROFILES)}")
    data = json.loads(Path(src).read_text(encoding="utf-8"))
    by_name = {p["name"]: p for p in data.get("params") or []}
    record = {}
    for pname, value, unit in PROFILES[name].parameters:
        p = by_name.get(pname)
        if p is None:
            record[pname] = {"reading": None, "profile": value}
            continue
        if p.get("unit") != unit:
            raise IntakeError(f"profile {name}: {pname} is in {unit}, the reading's in {p.get('unit')}")
        record[pname] = {"reading": p.get("value"), "profile": value}
        p["value"] = value
    if not any(r["reading"] is not None for r in record.values()):
        return Path(src), record
    out.write_text(json.dumps(data, indent=1) + "\n", encoding="utf-8")
    return out, record


class Intake:
    """A profile applied to one recording: `manifest` is the manifest taken in; `scene` takes in one
    scene of its trace in place; `record` says what was done."""

    def __init__(self, name: str, manifest: dict, atom_ids: list[str], kinds_file: Path):
        if name not in PROFILES:
            raise IntakeError(f"no intake profile {name!r}; the package has {sorted(PROFILES)}")
        p = self.profile = PROFILES[name]
        kinds = json.loads(Path(kinds_file).read_text())
        states = tuple(a for a, *_ in p.not_given)
        bad = [a for a in p.value_attributes + states if a not in atom_ids or _membership(a, kinds)] \
            + [a for a, entity, _f, _v in p.not_given if entity not in ENTITIES] \
            + [a for a in p.unlisted_absent if not _membership(a, kinds) or a[3:] in kinds["abstract_structures"]] \
            + [a for a, _f, _v in p.attributes_not_given if a not in atom_ids or _membership(a, kinds) != "device"]
        if bad:
            raise IntakeError(f"profile {p.name}: {bad} are not attribute atoms of the packaged ontology")
        source = self.source = str(manifest.get("source") or "")
        atoms = manifest.get("atoms") or {}
        converted, excepted, unlisted = {}, {}, []
        not_given = {a: ("unlisted" if a not in atoms else "absent") for a in states if atoms.get(a, "absent") == "absent"}
        for a in sorted(a for a in set(atom_ids) | set(atoms) if atoms.get(a, "absent") == "absent" and a not in not_given):
            m = _membership(a, kinds)
            if a not in atoms and a not in p.unlisted_absent:
                unlisted.append(a)
            elif m and m == "structure" and a[3:] in kinds["abstract_structures"]:
                excepted[a] = "abstract kind"
            elif m and not p.absent_membership:
                excepted[a] = "not checked by the source"
            elif m:
                converted[a] = m
            elif a in p.value_attributes:
                excepted[a] = "value attribute"
            else:
                excepted[a] = "attribute beyond the lists"
        self.manifest = {**manifest, "atoms": {a: ("exact" if a in converted or a in not_given else v)
                                               for a, v in atoms.items()}}
        self.manifest["atoms"].update((a, "exact") for a in sorted(set(converted) | set(not_given)) if a not in atoms)
        listed = self.manifest.get("facts") or []
        extra = [a for f, a in p.fact_aliases if f in listed and a not in listed]
        if extra:
            self.manifest["facts"] = list(listed) + extra
        if not source.endswith("+" + p.version):
            self.manifest["source"] = source + "+" + p.version
        self.drop = {k: {a[len(FAMILY[k]):] for a, m in converted.items() if m == k} for k in LISTS}
        self.converted, self.excepted = sorted(converted), excepted
        self.converted_unlisted = sorted(a for a in converted if a not in atoms)
        self.unlisted = unlisted
        self.states = tuple(s for s in p.not_given if s[0] in not_given)
        self.not_given, self.given, self.stated = not_given, Counter(), Counter()
        self.removed = {k: Counter() for k in LISTS}
        self.aliases, self.aliased = {}, Counter()
        for data_id, alias in p.assumption_aliases:
            self.aliases.setdefault(data_id, []).append(alias)
        self.lanes = frozenset(kinds.get("lane_kinds") or ())
        if p.offmap_exits and not self.lanes:
            raise IntakeError(f"profile {p.name}: the package's kinds.json names no lane_kinds")
        self.exits, self.exit_scenes = Counter(), 0
        self.through, self.through_scenes = Counter(), 0
        self.intent_aliases, self.fact_aliases = dict(p.intent_aliases), dict(p.fact_aliases)

    def scene(self, scene: dict) -> None:
        asm = scene.get("assumptions")
        if asm:
            have, out = {e[0] for e in asm}, []
            for e in asm:
                out.append(e)
                new = [a for a in self.aliases.get(e[0], ()) if a not in have]
                for alias in new:
                    out.append([alias, e[1]])
                    have.add(alias)
                if new:
                    self.aliased[e[0]] += 1
            scene["assumptions"] = out
        for rec in scene.get("intents") or []:
            have, out = {v[0] for v in rec.get("values") or []}, []
            for v in rec.get("values") or []:
                out.append(v)
                alias = self.intent_aliases.get(v[0])
                if alias and alias not in have:
                    out.append([alias, v[1]])
                    have.add(alias)
                    self.aliased[v[0]] += 1
            if "values" in rec:
                rec["values"] = out
        if scene.get("facts"):
            ident = lambda i, f: (i, tuple(f.get("users") or ()), tuple(f.get("regions") or ()))
            have, out = {ident(f.get("id"), f) for f in scene["facts"]}, []
            for f in scene["facts"]:
                out.append(f)
                alias = self.fact_aliases.get(f.get("id"))
                if alias and ident(alias, f) not in have:
                    out.append({**f, "id": alias})
                    have.add(ident(alias, f))
                    self.aliased[f["id"]] += 1
            scene["facts"] = out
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
        for atom, entity, path, none in self.states:
            *outer, key = path.split(".")
            for e in scene.get(ENTITIES[entity]) or []:
                holder = e
                for k in outer:
                    if holder.get(k) is None:
                        holder[k] = {}
                    holder = holder[k]
                if holder.get(key) is None:
                    holder[key] = list(none) if isinstance(none, tuple) else none
                    self.given[atom] += 1
                else:
                    self.stated[atom] += 1
        for atom, field, value in self.profile.attributes_not_given:
            for e in scene.get("devices") or []:
                if e.get("kind") != atom[len("dev."):]:
                    continue
                if e.get(field) is None:
                    e[field] = value
                    self.given[f"{atom}.{field}"] += 1
                else:
                    self.stated[f"{atom}.{field}"] += 1
        if self.profile.offmap_exits:
            hit = mark_offmap_exits(scene, *self.profile.offmap_exits, lanes=self.lanes)
            self.exits.update(hit)
            self.exit_scenes += bool(hit)
        if self.profile.ways_through:
            hit = ways_through(scene)
            self.through.update(hit)
            self.through_scenes += bool(hit)

    def record(self) -> dict:
        return {"profile": self.profile.name, "version": self.profile.version, "ruling": self.profile.ruling,
                "manifest_source": self.source,
                "converted": self.converted, "converted_unlisted": self.converted_unlisted,
                "excepted": self.excepted, "unlisted": self.unlisted,
                "removed": {f"{k} {LISTS[k][1]}": dict(sorted(c.items())) for k, c in self.removed.items() if c},
                "aliased": dict(sorted(self.aliased.items())), "not_given_manifest": self.not_given,
                "not_given": {a: {"given": self.given[a], "stated": self.stated[a]}
                              for a in [a for a, *_ in self.states]
                              + [f"{a}.{f}" for a, f, _v in self.profile.attributes_not_given]},
                "offmap_exits": {"lanes": sorted(self.exits, key=lambda i: (str(type(i)), i)), "scenes": self.exit_scenes,
                                 "entries": sum(self.exits.values())},
                "ways_through": {"structures": sorted(self.through, key=lambda i: (str(type(i)), i)),
                                 "scenes": self.through_scenes, "entries": sum(self.through.values())}}
