# Plan — batch 19 (iteration 1)

Ten nodes over eight law lines. No law-local aggregates, no new concepts, no gaps. Every concept used is one an earlier batch of this iteration proposed (`drv.motion.at_rest`, `drv.position.enters_region`, `drv.position.leaves_region`, `drv.interaction.passes_from_behind`, `drv.interaction.wholly_behind`). The harness validator accepts every node.

## NRS_484B_297_6_o1 — keep to the sidewalk side while detouring (subsection 6(a))
- **What the line holds.** Two duties, (a) and (d), so it gets two nodes. It also holds three permissions: to proceed with due care, (b) and (c).
- **The trigger.** "A pedestrian walking … on a sidewalk who encounters an obstruction … may proceed … on the immediately adjacent highway to move around such an obstruction" is read through conduct:
  - The pedestrian left a sidewalk lying on highway h (`drv.position.leaves_region`).
  - At that moment its body was within `p.obstruction_reach` of an `st.impassable_section` lying on h.
  - It has overlapped no sidewalk since (`since`).
  - It now occupies a travel region on h.
  - The purpose "to move around" is disclosed as an `observable_reading` of category purpose.
- **Obstruction.** "Obstruction to his or her mobility" maps to `st.impassable_section`, whose contract ("cannot traverse on foot (missing, broken, closed or too narrow)") is the law's own example. An object that impedes only one person but is traversable on foot is not read; this is disclosed as a narrowing.
- **Duty (a).** The pedestrian's body must stay within `p.detour_side_offset` (proposed) of a sidewalk or impassable section on h. That bound operationalizes "as possible".
- **Permission (c).** This is the `meets_duty` exception: the pedestrian is in a bicycle lane, and an impassable section on h lies across its heading between it and a sidewalk. The lateral offsets from the pedestrian have one sign, and the section's offset is no larger. It is declared as the `permits` case `travel_in_bicycle_lane`, which NRS_484B_270_3_o1 reads.
- **Residues.** "with due care" and (b) are `scope: none` residues. They qualify only the permission to proceed, or the direction of travel, so the duty is the same either way.
- **Reversal signal.** A witness where the map's sidewalk polygon is cut at the impassable section and distance to the section misreads the side position. Another would be an operator ruling that "between the lane and the sidewalk" needs a region-to-region relation atom; that would turn (c) into an atom gap and block NRS_484B_270_3_o1 with it.

## NRS_484B_297_6_o2 — return to the sidewalk (subsection 6(d))
- **Applicability.** The same detour applicability as o1.
- **"As soon as practicable."** It is violated where, for the whole window `p.sidewalk_return_time` (proposed):
  - the pedestrian stayed off the sidewalk;
  - a sidewalk of h was within `p.sidewalk_reach` (re-proposed with the earlier batch's value and convention);
  - no impassable section was within `p.obstruction_reach`.
- **Residues.** (b) and (c) do not change this duty; both are `scope: none` residues.
- **Reversal signal.** A labelled recording where a pedestrian is stopped from returning by something other than the impassable section, such as a parked car at the curb. That is the disclosed narrowing.

## NRS_484B_270_3_o1 — yield to riders and detouring pedestrians in the lane
- **Who is protected.** A road user of the bicycle, electric bicycle or electric scooter aggregate on a bicycle lane or path. Also a pedestrian for which the case `travel_in_bicycle_lane` of NRS_484B_297_6_o1 holds. That pedestrian is named by "a pedestrian as provided in subsection 6 of NRS 484B.297", which is composed `as: condition`, `reads: case`.
- **NRS_484B_297_6_o2.** It is disposed of as `no_effect` `cumulative`. Its return duty binds the pedestrian and relieves the driver of nothing. Its map is empty because the pedestrian is not a binder of this node.
- **"The right-of-way".** This is the standard. Following DEF-NRS-484A-210's "danger of a crash", it is operationalized by closest approach with `p.conflict_horizon` and `p.conflict_clearance`. "Yield" is the vehicle being at rest while the conflict holds.
- **Which lane.** "The pathway or lane" is read as the bicycle lane or path the next sentence names.
- **No `requires` case declared.** This follows the earlier yield nodes, such as LVMC_11_40_180_C_o1, because a stopped car's own conflict prediction changes with its motion.
- **Reversal signal.** Gate evidence that a `requires` halt case is expected for every yield node.

## NRS_484B_270_3_o2 — stay out of the bicycle lane
- **Obligation.** "enter, stop, stand, park or drive within" is read as any presence of the footprint in a bicycle lane or path, moving or halted (disclosed reading).
- **Which "stop" definition.** "Stop" is used here as a prohibition, so DEF-NRS-484A-260 governs, not -255 ("when required"). Its built-in exception is carried whole:
  - Conflict with other traffic is handled as exception (c).
  - A police officer's direction is handled as exception (e).
  - A device halt is the vehicle at rest while a stop sign, or a signal head showing circular_red, red_arrow or flashing_red, governs a travel region the vehicle occupies.
- **`requires` halt case.** That device halt creates the case `halted_for_device_in_bicycle_lane`, with stop_* witnesses.
- **The six exceptions (a)–(f).** Each is `meets_duty` with its own `permits` case, so that NRS_484B_270_4 can read them:
  - (a) An alley or private-driveway entrance is occupied within `p.driveway_access_time` (proposed) ahead or behind.
  - (b) `ru.disabled`.
  - (c) A traffic conflict at the observation or within `p.conflict_avoidance_time` (proposed) behind it.
  - (d) The catalogued fact `fact.on_official_business` is reused. Its meaning, operation on the official business of the operating service, is the words' meaning.
  - (e) A police officer's indication is complied with.
  - (f) The catalogued fact `fact.emergency_at_hand` is reused.
- **No purpose declared.** The standingOrParking purpose is not declared: moving in the lane is violated too, so the purpose witness pair (halt violated, move not violated) cannot exist.
- **Reversal signal.** An operator ruling that the device-halt exception should be read through `required_by halt` rather than device atoms.

## NRS_484B_270_4 — no entering or crossing an intersection from the bicycle lane
- **Duty.** While the footprint overlaps a bicycle lane or path:
  - entering an intersection (`drv.position.enters_region`) is violated;
  - moving while in one is violated.
- **`requires` halt case.** This yields the case `within_intersection_in_bicycle_lane`.
- **"Except as otherwise provided in subsection 3".** Decided node by node:
  - The six `permits` cases of NRS_484B_270_3_o2 are composed `as: exception`, `reads: case`.
  - NRS_484B_270_3_o1 (the yield duty) is `no_effect` `cumulative`, because it permits no driving within the lane.
- **Reversal signal.** A rejection of several case compositions of one rule on one reference span.

## NRS_484B_270_5a, NRS_484B_280_1a — due care to avoid collisions (surrogates)
- **Reading.** "Exercise due care" is the whole duty and a state-of-mind standard, so the node is a **surrogate**. It holds when there is no contact (`rel.contact`). Where a conflict is predicted, the vehicle must also be at rest or braking at `p.conflict_response_deceleration`.
- **Parameters.** Riders use the vehicle conflict parameters. Pedestrians use the pedestrian crossing-conflict parameters.
- **Reversal signal.** The operator separates the evaluation of surrogates differently.

## NRS_484B_280_1c — proper caution on observing a pedestrian (surrogate)
- **"Upon observing".** Read as `rel.visible` (perception reading).
- **Places.** Each place is a reach `p.pedestrian_vicinity_reach` (proposed) to one of:
  - a highway ("highway, street or road" together cover every highway);
  - a transit stop;
  - a travel region governed by a school or school_crossing zone sign (status reading);
  - a crosswalk.
- **Boarding.** "In the act of boarding" is the pedestrian within `p.boarding_reach` (proposed) of a bus, or of a vehicle-aggregate transit bus, that shows an open door. Rail vehicles are left out because DEF-NRS-484A-320 excludes devices used on stationary rails.
- **Residue.** "marked in accordance with NRS 484B.363" is a residue, since that law is outside the corpus.
- **Caution.** Operationalized like due care.

## NRS_484B_270_7a — intentional interference (surrogate)
- **Reading.** Intent is read through the rider moving into a predicted conflict that makes the motor vehicle brake at `p.conflict_response_deceleration`. The node is a surrogate because intent is a state of mind.

## NRS_484B_270_7b — overtaking a motor vehicle only safely
- **The act.** Overtaking and passing is `drv.interaction.passes_from_behind`, which is an event concept with no `act` record, so no `occasion` is declared.
- **"Safely".** The standard is read over the pass: since the latest observation at which the rider lay wholly behind the vehicle (`drv.interaction.wholly_behind`), there must be:
  - no contact;
  - wherever the two are abreast, a lateral surface gap of at least `p.bicycle_passing_clearance` (door-zone convention).
- **Narrowing.** Danger to the rider from other road users is not read; this is disclosed.
- **Reversal signal.** An occasion-style evaluation is required for event concepts after all.

## For the operator
- **Parameters proposed in this batch** (values await review): `p.obstruction_reach`, `p.detour_side_offset`, `p.sidewalk_return_time`, `p.driveway_access_time`, `p.conflict_avoidance_time`, `p.pedestrian_vicinity_reach`, `p.boarding_reach`. Every other parameter is re-proposed exactly as the earlier batch proposed it.
- **The permissions in NRS 484B.297(6).**
  - The permission to proceed on the highway and permission (b) (any direction, regardless of traffic) are not declared as cases.
  - LVMC_11_30_090 and LVMC_11_30_100 (walking on the roadway, facing traffic) may need them as exceptions. If so, re-plan 297-6 with `permits` cases on those spans in a node whose duty they do not contradict.
- **"Area between the lane and the sidewalk".** It is read from the pedestrian's lateral offsets to both regions, not from a region-to-region relation. If that is ruled out, (c) becomes an atom gap ("region lies between two regions") and blocks NRS_484B_270_3_o1.
- **Definition of "stop" for NRS-484B-270-3.** The table marks it ambiguous between DEF-NRS-484A-255 and -260. It was resolved by each definition's stated scope: the word is used as a prohibition here, so -260 applies.
