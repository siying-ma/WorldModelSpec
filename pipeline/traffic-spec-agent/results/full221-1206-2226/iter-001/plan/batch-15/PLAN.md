# Plan — batch 15 (NRS 484B.413(2), 484B.217(2), 484B.220(1)(2), 484B.223(1)(b), (3)(a)(b)(c))

No law-local aggregates (`aggregates.jsonl` is empty). Two new concepts are proposed:

- `drv.lane.enters_neighbour_lane(u, origin, target, side)`: the lane change, read as the event at which the body first reaches the left or right neighbour of the same direction. It is built on `drv.position.enters_region`, `st.lane_adjacency`, exclusion of intersections, and heading along the origin lane, as the `st.lane_adjacency` contract requires. Used by NRS_484B_413_2 and NRS_484B_223_1b. **Reversal signal:** a catalogued lane-change concept, or a source whose lane changes are recognized before the body reaches the next lane.
- `drv.motion.heading_change_since_entry_into_kind(u, kind)`: `headingSince` measured from the moment the footprint first overlaps *any* region of a kind. The proposed `drv.motion.heading_change_since_entry` is per region, so it would restart at every segment boundary of a centre turn lane. That restart would turn a single stay into false "no turn" or "short travel" verdicts. Used by the three NRS 484B.223(3) nodes. **Reversal signal:** maps that always record a centre turn lane as one region.

## NRS_484B_413_2
The obligation is the signal of the side of the change, shown continuously (`sig.turn_indicator` or `sig.hand_signal` at every observation of a `.path` window, which claims `kin.path_length`). The window is 300 ft, or 100 ft where `asm.in_business_or_residence_district` holds (the existing id; "residential" and "residence" district mean the same). It is written as `holdsFor 300ft ∨ (asm ∧ holdsFor 100ft)`, so the verdict is decided at either extreme whether or not the assumption is declared.

The trigger "prior to changing the course" is read as one of two changes:
- **A turn at an intersection.** The heading change since entry, rising past `p.turn_heading_min`, judged at the latest entry through `since`.
- **A lane change.** `drv.lane.enters_neighbour_lane`, judged at that observation.

"Regardless of the weather" is a `none` residue. Both readings are disclosed:
- **Narrowed coverage.** Turns into driveways, departures from the curb or shoulder, and moves onto a shoulder are not read; no concept recognizes them.
- **Late beginning.** The course change is taken to begin at intersection entry, or when the body first reaches the next lane.

**Reversal signal:** a concept that recognizes a turn off the roadway away from an intersection, or the onset of lateral motion. Either would widen the trigger.

## NRS_484B_217_2
- **Subject.** "A driver" is read through the vehicle it drives. The driver definition quotes "in actual physical control of a vehicle", so the subject claims `DEF-NRS-484A-320::vehicle`, with an agency reading. The validator accepted the claim, although "vehicle" is not listed in the definitions table for this law.
- **Prohibited conduct.** Driving on the left side of the highway is read as occupying a lane whose designated direction the vehicle moves against. This reuses the mapping index's reading of NRS_484B_213_2a. Driving "across or on the left side of" the striping is the same occupancy.
- **"Such zone".** The words of 484B.217(1) are not in this line. The zone is read as a lane `m` on the same highway, abreast of the subject, travelled in its own direction. That lane is either governed by a no_passing zone sign that is not an end sign, or striped yellow solid / double_solid / solid_broken on its left (status reading).
- **Subsections 3 and 4.** These are supplementary text inside this line, not corpus nodes. They are carried as `meets_duty` exceptions; both require the striping.
  - Subsection 3: an intersection reached within `p.left_turn_completion_time`, a left signal at entry into the opposing lane, and no oncoming or following traffic within `p.yield_critical_gap` / `p.conflict_clearance`.
  - Subsection 4: a left turn within that time, the left signal, compliance with NRS_484B_413_2 (composition), safety (`p.conflict_horizon`) and no impediment.
- **Lead-in words.** "Except as otherwise provided in subsections 3 and 4" is boilerplate, because the exceptions it introduces are segmented and carried in the same line. "Except where otherwise provided" is a `none` residue.
- **Weak composition.** The NRS_484B_413_2 composition reads 413(2)'s verdict at the observation. It is not engaged unless the subject is turning at an intersection or changing lanes, and then it counts as complied with. The signal itself is carried separately by b3 / c4.

**Reversal signal:** a sign-only zone, where a court applies the subsection 3/4 permissions without striping; that would drop the striping requirement from the exceptions.

## NRS_484B_220_1
On a one-way roadway governed by a one_way sign ("designated and signposted", status reading), the vehicle must not move against the roadway's direction (`drv.motion.moves_against_carrier`). "one-way traffic" names the roadway's restriction, as the `st.one_way_roadway` contract does, so the traffic aggregate is not read. The reading is disclosed: motion across the roadway at a larger angle is not judged. **Reversal signal:** sources that record a one-way direction only on lanes, not on the roadway.

## NRS_484B_220_2
On a roundabout (`st.roundabout`), the vehicle must not circulate clockwise about the roundabout's reference point (`drv.motion.circulates_clockwise_about`). This reuses LVMC_11_43_010_A's mapping, with the island on the left meaning counter-clockwise travel. Disclosed: the reference point stands for the island's centre. **Reversal signal:** roundabouts whose recorded reference point is off the island.

## NRS_484B_223_1b
The trigger is a lane change between lanes whose shared marking is painted ("clearly marked" convention). At the observation the body reaches the target lane, the signal of that side must be shown. Safety is operationalized as:
- every road user in the target lane at a gap of at least the larger speed × `p.lane_change_critical_gap`;
- no closest approach below `p.conflict_clearance` within `p.conflict_horizon`.

"Ascertained" is a perception reading, judged by that outcome. "the driver" is an agency reading. "Traffic" in "lanes for traffic" names the lanes' use and is not read. **Reversal signal:** a requirement that the signal precede the move for a set distance or time. Here it is only required at the observation of entry.

## NRS_484B_223_3a
"may be driven … only for the purpose of" confines the conduct, so it is a duty. The stay is judged when the footprint leaves every centre turn lane. The heading change since first coming onto the centre turn lanes must reach `p.turn_heading_min` to the left. It may do so during the stay (a turn onto the highway) or within `p.left_turn_completion_time` after leaving (a turn from the highway, a new parameter at 6 s). Purpose and agency readings are declared. Two disclosed imperfections:
- A left turn elsewhere within the window after an improper stay counts as the purpose.
- Straight crossing of the lane counts as driving in it.

**Reversal signal:** labelled crossings flagged as violations.

## NRS_484B_223_3b
A left turn from the highway is recognized when the heading change rises past the threshold within `p.left_turn_completion_time` of the last observation in the lane. The subject must have come onto the lane while moving along a non-centre lane (`drv.motion.moves_along_carrier`). The distance continuously travelled on the centre turn lanes at that last observation (`distanceWhile`, `kin.path_length`) must not exceed 200 ft. **Reversal signal:** turns from the highway that begin with an angled entry being misread as turns onto it.

## NRS_484B_223_3c
The rule applies while the subject is on the centre turn lane, has turned past the threshold since coming onto it, and came onto it across the highway rather than along a lane. The distance travelled under those conditions, before any through lane is overlapped (the merge), must not exceed 50 ft. "merging with traffic" is read as the move into the through lane, and the traffic aggregate is not read. **Reversal signal:** onto-highway turns that complete less than `p.turn_heading_min` inside the centre turn lane. Those would escape the rule and would call for a smaller dedicated threshold.

## For the operator
- **New parameter** `p.left_turn_completion_time` (6 s, convention from AASHTO left-turn time gaps), used by NRS_484B_217_2 and 223(3)(a)(b).
- **NRS_484B_413_2 coverage.** The node is partial in substance: turns off the roadway away from intersections, curb departures and shoulder moves are not recognized. A concept for a turn into a driveway or property entrance would close this.
- **NRS_484B_217_2 vehicle claim.** It claims `DEF-NRS-484A-320::vehicle` through the driver definition. The validator accepted it; the selection role may wish to list "vehicle" for this law.
