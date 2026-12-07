# Plan — batch 14 (NRS 484B.208, 484B.210, 484B.213)

No law-local aggregates (`aggregates.jsonl` is empty). No new concept records: every manoeuvre
reuses a concept proposed earlier this iteration (`drv.interaction.follows`,
`drv.interaction.passes_alongside`, `drv.motion.at_rest`, `drv.motion.standing`,
`drv.motion.moves_against_carrier`). No gaps. The validator accepts all eight nodes.

## NRS_484B_208_1 — leaving the extreme left lane

**What the node checks.** A motor vehicle keeps to the leftmost lane (ordinal one by
`st.lane_adjacency`) of a controlled-access highway that has at least two painted-marked lanes in
its direction. It travels below the maximum on a speed limit sign governing that lane, using the
ontology's beacon reading. A faster motor vehicle follows it in the same lane
(`drv.interaction.follows(b, s)` plus a speed comparison).

**Timing.** "continue to operate" is read as these conditions holding throughout a window
`p.left_lane_continuation_time` behind the judged observation (`holdsFor .time`). Without the
window, the rule would be violated at the very moment the faster vehicle closes up.

**Knowledge.** "knows, or reasonably should know" is an `observable_reading` (perception) of the
same facts. It is not a surrogate: the knowledge only conditions a concrete duty.

**Exceptions.** All nine exception spans `lifts_duty`:
- (a)(1) is read through `passes_alongside`, so only the abreast phase counts.
- (a)(2) is a new declared intention `int.left_turn` at an intersection on the same highway.
- (a)(4) is a new declared fact `fact.highway_works_on_region`. It is broader than the
  catalogued maintenance and paving facts because it includes construction.
- (b) is operationalized as lane-change gap acceptance (`p.lane_change_critical_gap`): a road
  user in the right neighbour lane, or an obstruction to the right, nearer than the subject's
  speed times the gap. "inclement weather" is disclosed as carried only through what it leaves
  in that lane.
- (c) is read from the instruction atoms that close the right neighbour lane.
- (d) is the emergency-vehicle aggregate plus the reused `fact.on_official_business`.
- (e) is a new assumption `asm.within_city_or_town_limits`. The catalogued city assumption
  leaves out towns.

**The HOV exception, (a)(3).** The referring span is "if the driver complies with the
requirements to travel in such a lane". The defining words are in NRS 484A.460, cited by
`[DEF-NRS-484A-460-2, NRS-484B-323-1]`. The validator reports that `NRS_484B_323_1` is neither
accepted nor planned in this run, so it cannot be composed. The requirements are instead carried
through the definition reference, which is quoted: the Department "Determine[s] the conditions
for use of the lane" (occupants, hours). The node reads those conditions as a
`high_occupancy_lane` zone sign governing the lane whose `prim.conditions_hold` holds for the
subject.

**What would reverse these choices.**
- If `NRS_484B_323_1` becomes available, compose it `as: compliance` on `s17r` in place of the
  zone-sign reading.
- If labelled traces show drivers judged violating within a few seconds of being caught up, drop
  or shorten the continuation window.

## NRS_484B_210_1 — when passing on the right is allowed

**What the node checks.** "may … only under the following conditions" confines a permission, so
the node is a prohibition with the conditions as `meets_duty` exceptions. The act is read as
`passes_alongside(s, v)` with v to the subject's left (`rel.bearing`) and v travelling. The
approach phase is not read, and this is disclosed.

**Conditions.**
- (a) is read through v's left signal (indicator or hand signal), or v yawing left inside an
  intersection. This is an intention reading.
- (b) and (d) read width as recorded lane counts: two or more in each direction, or on a one-way
  roadway.
- "unobstructed" and "not occupied by parked vehicles" are read as no standing vehicle in the
  subject's lane or region, and no obstruction within `p.pavement_obstruction_reach`. No
  relation atom links an obstruction region to a lane, so the reach to the subject is used.
- (c) defines the unmarked pavement P(s) as a paved shoulder, or roadway outside any lane.
  - (c)(1) is `distanceWhile s P(s)` against the literal 200 feet.
  - (c)(2) is `not (P since (P and overlap of an intersection or a private entrance))`. Private
    entrances are those of kind driveway, private_road or property with private true.
- Subsection 4 lifts the 200-foot limit for its six classes on a paved shoulder governed by a
  `shoulder_use_permitted` sign whose conditions hold. Its final qualifying clause is read as
  applying to all six classes.
  - "public transit motor bus" is the bus aggregate with `ru.transit_bus` beside it.
  - The permit vehicle of (b) is a new `permit` fact, `fact.emergency_vehicle_permit`.

**"traffic".** It appears only in "traffic lane" and "traffic is restricted to one direction",
which describe the road and name no road users the duty turns on. It is not claimed as an
aggregate.

**What would reverse these choices.** A labelled pass on the right in the approach phase judged
violating would call for an approach-phase concept.

## NRS_484B_210_2 — passing on the right in safety

**What the node checks.** The act is read as in 210(1). "in safety" is a standard that
qualifies a concrete manoeuvre, so the node is not a surrogate. It is operationalized by the
traffic-conflict technique: no road user may approach within `p.conflict_horizon` to below
`p.conflict_clearance`. Reading safety only as freedom from near collisions is disclosed.

**What would reverse this.** Labels that treat sight or surface as part of safety.

## NRS_484B_210_3 — not leaving the pavement to pass on the right

**What the node checks.** The whole sentence is the obligation span. While passing on the right
(read as in 210(1)), the subject's footprint must not overlap a shoulder recorded unpaved, nor a
highway area that is neither roadway nor paved shoulder. "requires" is read through the movement
actually made.

**What would reverse this.** A source that maps unpaved verges as regions of another kind.

## NRS_484B_213_1 — passing on the left of the center

**When it applies.** The subject occupies and moves against a lane of the opposite direction
(`moves_against_carrier`), which reads the center through DEF-NRS-484A-040's "portion …
allocated to traffic proceeding in the two opposite directions". The lane counts of the two
directions on one highway sum to two, the subject is on no one-way roadway, and it is passing
alongside a vehicle.

**What it requires.** The "unless" standard is the obligation:
- The sight distance and the visibility distance must each be at least the subject's speed times
  `p.passing_sight_time` (MUTCD minimum passing sight distance per unit of speed).
- No oncoming road user, and no vehicle, may come within `p.conflict_clearance` within
  `p.passing_completion_time`.

**Aggregates.** The validator does not accept an aggregate id inside an operationalization. So
"oncoming traffic" is read as any oncoming road user, and the vehicle aggregate is the one the
node already claims on its subject and passing spans.

**What would reverse this.** A labelled pull-out (before abreast) judged violating would need an
approach-phase concept.

## NRS_484B_213_2a, _2b, _2c — no left side in restricted zones

**Shared structure.** Each node has the same obligation: no lane occupied while moving against
its direction. The zone of each paragraph is the applicability, so a subject in its own lane is
compliant and a subject outside the zone is not applicable. Subsection 3 (one-way roadway) is a
`lifts_duty` exception.

**Approach.** "approaching" is read carrier-free: s's velocity points toward the region's
reference point, combined with ground distance. This avoids reading an offset along an opposing
lane.

**Each zone.**
- (a): approaching a crest within the hazard distance, or a curvature above
  `p.curvature_resolution` (a curve named without a size is read as its presence). The hazard
  standard is the sight distance falling below speed times `p.passing_sight_time`, the same
  MUTCD no-passing warrant used in 213(1).
- (b): an intersection or a railroad crossing, traversed or approached within the literal 100
  feet. Streetcar crossings are excluded by DEF-NRS-484A-200.
- (c): a bridge, viaduct or tunnel within 100 feet, with the same sight-distance bound for "the
  view is obstructed".

**What would reverse these choices.** Sources whose intersections carry lanes through them would
let (b) be read inside the intersection as well. That needs no change to the record.

## For the operator

- `NRS-484B-323-1` is named by 484B.208(2)(a)(3) but is neither accepted nor planned in this run.
  The HOV compliance condition is read from the posted lane conditions (`prim.conditions_hold`).
  Once that law is available, replace this with a compliance composition.
- New parameters awaiting review:
  - `p.left_lane_continuation_time` (8 s)
  - `p.lane_change_critical_gap` (2 s)
  - `p.pavement_obstruction_reach` (3.5 m)
  - `p.passing_sight_time` (11 s)
  - `p.passing_completion_time` (10 s)
  - `p.curvature_resolution` (0.001 1/m)
- New declared ids:
  - `int.left_turn`
  - `fact.highway_works_on_region`
  - `fact.emergency_vehicle_permit`
  - `asm.within_city_or_town_limits`
- The validator rejects `ru.aggregate=<id>` in an operationalization's concepts and also rejects a
  bare `ru.aggregate`. As a result, aggregate words inside a standard span cannot be claimed
  there: "traffic conditions" in 208(2)(b) and "oncoming traffic" in 213(1). Both are read over
  all road users instead.
- The `[(4) appended below]` bracket in 484B.210(1)(c)(1) was kept inside a boilerplate span; it
  is not one of the declared display marks.
