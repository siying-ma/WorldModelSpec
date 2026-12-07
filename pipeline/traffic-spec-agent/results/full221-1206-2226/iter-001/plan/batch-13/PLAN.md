# Plan — batch 13 (iteration 1)

Eight law lines, nine nodes, two new concepts (`drv.interaction.passes_oncoming`,
`drv.position.lateral_intrusion`). No law-local aggregate (`aggregates.jsonl` is empty), no gap,
no composition. Each node's binder is the subject alone. Other road users (the vehicle followed, the
oncoming vehicle, moving traffic) are quantified inside the formulas, so a subject that is alone
is still judged. Every "driver" / "person" span carries an `observable_reading` of category
`agency`. The validator accepts every node and concept.

## NRS_484B_113_3 — yield while backing
**Decision.** The duty applies while the vehicle is backing (`drv.motion.reversing`). While it
backs, it may have no danger-of-crash conflict with two kinds of road user:
- **Moving traffic:** the traffic aggregate, on a highway, not at rest. Conflict uses
  `p.conflict_horizon` / `p.conflict_clearance`.
- **Pedestrians:** any pedestrian, moving or not. Conflict uses `p.pedestrian_yield_horizon` /
  `p.pedestrian_yield_clearance`.

"The right-of-way" is the `standard` span. It is operationalized from DEF-NRS-484A-210
("direction, speed and proximity as to give rise to the danger of a crash") through the
constant-velocity closest-approach primitives.

**Reason.** The line's words carry no "back". Subsection 3 belongs to NRS 484B.113, "Limitations
on backing", so "in every case" is read as every case of backing. This is disclosed as a reading
on the obligation span. Read without it, every driver would owe a universal yield at all times.

**Reversal signal:** the operator rules that subsection 3 binds forward driving too. The
applicability then drops `drv.motion.reversing`.

## NRS_484B_117_1 — no driving on a sidewalk
**Decision.** This node uses the same mapping as the index's "shall not drive within any sidewalk
area" (LVMC_11_22_040_o1):
- The duty applies where the footprint overlaps a sidewalk.
- It is lifted (`lifts_duty`) where the footprint overlaps a driveway or alley entrance that is
  of kind `alley` or recorded `private`.
- The vehicle must be at rest. This is declared as the `requires halt` case
  `within_sidewalk_area`, with its halt / drive / creep witnesses.

**Reason for the entrance test.** "Driveway" is read with DEF-NRS-484A-190 (a private way), so
for driveway-like entrances the `private` attribute decides, not the kind. A private alley is
itself a private way, so kind `alley` admits an alley entrance either way. "Permanent or
temporary" leaves no entrance out. The penalty sentence is boilerplate: it states a sanction and
no conduct.

**Reversal signal:** the operator reads "driveway" by the entrance kind alone. A public lot or
garage entrance (kind `property`, private false) would then also except the duty.

## NRS_484B_127_1 — following too closely (surrogate)
**Decision.** The rule reuses `drv.interaction.follows` and the LVMC_11_12_080_A headway
convention. The longitudinal body gap must be at least the surface-selected headway × the
follower's speed, plus `p.following_closing_time` × the positive closing speed.

**Reason.** "Reasonable and prudent" is the whole duty, so the node is a surrogate. The
"traffic upon the highway" factor is read only through the leader's speed. Grade, curvature and
visibility are not read as "condition of the highway". Both limits are disclosed as a narrowing.

**Reversal signal:** a reviewed convention that scales headway with traffic density or
visibility.

## NRS_484B_127_2 — 500 feet between wide trucks
**Decision.** Subject and followed road user are each a truck or a combination of vehicles
(admitted aggregates) whose full width is at least the literal 80 inches. The qualifier is read
on the whole phrase "truck or combination of vehicles", for both vehicles.

"Whenever conditions permit" is operationalized: the truck has followed the same vehicle
throughout `p.space_opening_time` and is moving. The obligation is a longitudinal body gap of at
least the literal 500 feet. The purpose clause is read through that figure (disclosed narrowing).

Two exceptions lift the duty:
1. **Overtaking.** The truck draws alongside some vehicle or combination within the window ahead
   `p.overtaking_approach_time`. This is a new parameter, because closing in to pass happens
   while still in the lane behind the vehicle.
2. **Multi-lane highway.** The truck is moving on a lane whose count of lanes in its direction is
   at least the literal two.

**Reversal signals:**
- The 80-inch qualifier is held to bind "combination of vehicles" only.
- Labelled overtaking traces show the closing phase is longer than the proposed window.

## NRS_484B_127_3 — caravan / motorcade spacing
**Decision.** Subject: a motor vehicle, or a combination of vehicles ("whether or not towing"
extends it). It must be on a highway and moving, and the trace must declare that it is not in a
business district (`asm.in_business_district` reused, negated).

Caravan membership is a new declared fact, `fact.same_procession_members` (kind `membership`,
`user_pair`), bound to the subject and the member it follows.

"Sufficient space … to enter and occupy such space without danger" is two standard spans:
- **Space:** `p.overtaking_vehicle_length`.
- **Without danger:** `p.overtaking_reentry_headway` × the subject's speed.

Together they reuse the LVMC_11_12_080_B convention for the same notion.

**Reversal signal:** the operator prefers caravan membership as a per-road-user fact. In that
case, pairing by `drv.interaction.follows` alone would carry "each such vehicle".

## NRS_484B_153_2 — opening a traffic-side door
**Decision.** The duty applies while the traffic-side door is open. No moving vehicular traffic
member on a highway may come within `p.door_opening_clearance` in `p.door_opening_horizon`.
These are the LVMC_11_22_090_o1 parameters.

**Reason.** "Board or alight from the side" is read through the open door on that side (a
disclosed reading). The person is not tracked: the conduct is the vehicle's (agency reading).

**Reversal signal:** a source that tracks boarding persons as pedestrians. Boarding could then be
read directly.

## NRS_484B_153_3 — leaving a traffic-side door open
**Decision.** The time since the traffic-side door last opened (`sinceRise`) must be at most the
new `p.door_open_loading_time`. One bound covers both passengers and cargo, because the source
cannot tell which is being loaded (a disclosed reading).

**Reason.** The new parameter was proposed instead of reusing `p.door_open_passenger_time`,
because the words also cover cargo.

**Reversal signal:** the operator prefers the passenger figure.

## NRS_484B_203_1_o1 — passing oncoming vehicles keeping to the right
**Decision.** The duty applies where the subject and another vehicle, both moving, pass each
other abreast with opposed headings. The new concept `drv.interaction.passes_oncoming` carries
that state. The other vehicle must lie on the subject's left (the lateral component of
`rel.bearing`). The o2 spans are `sibling` here.

**Reversal signal:** the gate finds `rel.bearing`'s lateral sign undefined. A lane-based reading
would then replace it.

## NRS_484B_203_1_o2 — half the road on a two-lane highway
**Decision.** The duty applies where the subject's lane, and the opposing lane it reads, each
count at most the literal one lane in their direction, and the subject meets an oncoming vehicle.

"The other's half" is read as each lane the oncoming vehicle occupies against whose direction the
subject moves. The subject's body may not reach across that lane's boundary by more than
`p.half_road_encroachment_tolerance`, which operationalizes "as nearly as possible". The reach
uses the new quantity concept `drv.position.lateral_intrusion`: half-width less the
`prim.region_lateral_offset` magnitude.

Disclosed narrowings:
- Paved shoulders and unmapped lanes are not read.
- Obstructions in the subject's own half are not read.

**Reversal signal:** a centre-line region with geometry in the sources. The half would then be
measured from the centre line instead of the opposing lane.

## For the operator
- **New parameters (provisional values, awaiting review):**
  - `p.overtaking_approach_time` (s)
  - `p.door_open_loading_time` (s)
  - `p.oncoming_heading_tolerance` (ratio)
  - `p.half_road_encroachment_tolerance` (m)
- **New declared fact:** `fact.same_procession_members`. A source must hold convoy or escort
  records for NRS_484B_127_3 to decide.
- **Backing reading:** NRS_484B_113_3 uses the section heading ("Limitations on backing") to fix
  the case of the duty. The line's own words do not say "backing".
- **Surrogate:** NRS_484B_127_1 is marked surrogate. Its verdicts are evidence, not legal
  conclusions.
