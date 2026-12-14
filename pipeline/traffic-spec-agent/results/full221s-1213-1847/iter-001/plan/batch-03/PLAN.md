# Plan — batch 03

Eleven nodes for eight laws. None needs a new concept, aggregate, assumption id, fact id or parameter. No gaps. `aggregates.jsonl` is empty.

## NRS_484B_307_8a_o1 — stop at the mark under a steady red alone
**Decision.** The first obligation of 8(a) is a duty of rule 4c ("an act due at a place before an event"). The event is the subject passing the governing mark of its approach carrier while every head governing that carrier shows circular_red and nothing else. The governing mark is chosen in this order:
1. the stop line recorded as marking the carrier (marked by pavement or by sign);
2. otherwise, the crosswalk recorded as marking it;
3. otherwise, the edge of the intersection.

The act is a halt within `p.stop_point_tolerance` short of that mark. The search, its two ends, the several-carrier rule and the unknown cases are stated in full in `obligation`. History before the recording is not counted, and the `history_boundary` witness expects `violated`.

**Reuse.** The atoms are the index's mappings for the same words in NRS_484B_310_1 and NRS_484B_307_9b. Placing the stop line first is a disclosed reading.

**Reversal signal.** A label set or an operator reading that puts the crosswalk ahead of the stop line.

## NRS_484B_307_8a_o2 — remain stopped until green
**Decision.** "Remain stopped or standing until the green signal is shown" is read as not passing the same governing mark while the red alone is shown. Moving up within the approach short of the mark, as in a queue, is not read as leaving the stop. This narrowing is disclosed.

**Exceptions.** The reference span's brackets resolve "(d)" to NRS_484B_307_8d, which is composed as an exception reading its case `proceed_after_two_cycles`. The appended paragraph (c) is a `reference` span, composed as an exception reading NRS_484B_307_8c's case `turn_on_red`. In o1 both spans are siblings, because (c) and (d) relieve only the duty to remain stopped, not the duty to stop.

**No `requires` case.** The duty forbids passing the mark. It does not require the subject to be at rest at every observation, so it declares no halt case.

**Reversal signal.** A labelled creep from the stop line into the crosswalk under red that the operator counts as a violation. That would make the duty "at rest after the halt" and add a `requires` halt case.

## NRS_484B_307_8c — turn on red, then yield
**Decision.** One node, whose obligation is "must yield the right-of-way to pedestrians and other traffic proceeding as directed by the signal at the intersection". The two "may proceed into the intersection" alternatives are conditions of where this duty applies. The first of them carries the permits case `turn_on_red`, which NRS_484B_307_8a_o2 and NRS_484B_300_1 read.

**"After complying with the requirement to stop."** This refers to paragraph (a)'s stop. It is carried as the act itself, with every qualification paragraph (a) gives it: on the approach carrier, under the red alone, at the governing mark. It is not carried as compliance with NRS_484B_307_8a_o1, because a composed rule counts as complied with wherever it is not engaged. The atoms are the earlier batch's mapping for the same words in NRS_484B_307_8d. I added `st.intersection`, `st.lane_enters` and the governing head, which paragraph (a)'s place and time require. Witness `branch_1` differs from `permit` only in where the halt was made.

**Turn and highway conditions.**
- "For a right/left turn" is the subject's declared intention (`int.right_turn` / `int.left_turn`) at the intersection.
- "Extreme right/left" is the lane ordinal against the lane count (`st.lane_adjacency`).
- "Two-directional" follows DEF-NRS-484B-073: no median or divider and no one-way roadway on the intersecting highway.
- "One-way to the right/left" is the sign of the cross product of the carrier's direction with the one-way roadway's direction.

**Pedestrians.** They are yielded to wherever one is in conflict, as the earlier batch reads the same words for 8d. This is disclosed.

**Reversal signal.** The operator requiring the pedestrian qualifier "proceeding as directed by the signal". That would add the pedestrian head's indication on the crosswalk.

## NRS_484B_300_1 — obey official traffic-control devices
**Decision.** The obligation span maps the device kinds that regulate a driver's movement and that govern a region the subject occupies. "Placed in accordance with the provisions of chapters 484A to 484E" carries `lawful(scope purpose, device_instruction, s)`: the instructions those provisions give are the library's device-instruction rules.

**No purpose of its own.** The node declares no purpose. Declaring `device_instruction` would put it in its own `lawful` scope and leave it permanently unknown.

**Police exception.** "Unless at the time otherwise directed by a police officer" lifts the duty. It uses the index's atoms for LVMC_11_40_070.

**"Except as otherwise provided in NRS 484B.307."** Disposed of node by node:
- **Exceptions reading a case.** The cases that let a vehicle proceed against a red: NRS_484B_307_8c `turn_on_red`, NRS_484B_307_8d `proceed_after_two_cycles` and NRS_484B_307_9b `proceed_after_two_cycles`.
- **`no_effect` disjoint.** The pedestrian rules 2b, 4b, 8b and 9c, because their subject is never a vehicle.
- **`no_effect` cumulative.** Every other duty node of the section, and the permission 12a. Their instructions are the ones `lawful` reads, and they relieve nothing.

NRS-484B-307-11 has no node in the library, so there is nothing to dispose of for it.

**Reversal signal.** A 307 rule found not to declare `device_instruction`. Its cumulative `_broken` witness would then not be violated through `lawful`, and that rule needs the purpose declared.

## NRS_484B_327_2 — do not pass over a closed highway
**Decision.** The subject is a member of the traffic aggregate that the closure addresses. Its duty is to be at rest while its footprint is on a travel region of a highway governed by either:
- a `closed_to_traffic` regulatory sign whose conditions hold, or
- a temporary traffic control device (the barricade).

It declares the `requires` halt case `on_closed_highway` and its three paired witnesses, plus the purpose `device_instruction`.

**Reuse.** The mapping follows the index's mapping for the same kind of words in LVMC_11_22_100.

**Disclosed readings.** A barricade's governance of a region is read as the closure it displays. "Pass over" is read as any motion on the closed region.

**Reversal signal.** A labelled work-zone trace in which channelizing cones govern a lane that traffic lawfully uses. That would make the barricade reading too wide and calls for an `atom` gap: a closure attribute on `dev.temporary_traffic_control`.

## NRS_484B_403_2 — obey a no U-turn sign
**Decision.**
- The device is a `no_u_turn` regulatory sign whose conditions hold, governing a region the subject occupies.
- The act is `drv.motion.turns_to_opposite_direction`, the concept for DEF-NRS-484B-077, with "upon a highway" added beside it.
- `occasion`: window boundary `p.u_turn_window`; the condition is read at `some_moment`; `under_way` is the yaw rate above `p.yaw_rate_resolution`.
- The occasion witnesses and the purpose witnesses are planned.

**Reversal signal.** The operator counting a red U-turn arrow as a device "indicating that a U-turn is prohibited". That would add `dev.traffic_signal` `red_arrow(u_turn)` to the condition.

## NRS_484B_440_1_o1 / _o2 / _o3 — stopping outside a business or residence district
**Three obligations:**
- **o1:** do not stop where a halt off the roadway is practicable.
- **o2:** leave a free width beside a standing vehicle.
- **o3:** keep the stopped vehicle visible from the stated distance (a literal).

**Shared by all three.**
- "Outside of a business or residence district" is the negation of `asm.in_business_or_residence_district`.
- Subsection 2 (a disabled vehicle) lifts the duty in every node, read through `ru.disabled`.

**Stop exceptions.** "Stop" is prohibited here, so DEF-NRS-484A-260 applies, and its exceptions (conflict with other traffic, police or device directions) are carried with the word. They use the index's atoms for the same exceptions in NRS_484B_450_1g. o2's "a standing vehicle" and o3's "such stopped vehicles" refer back to the first sentence's halts, so they keep those exceptions. Otherwise queued vehicles at a light would be read as standing.

**Operationalizations.**
- o1, "practicable": a shoulder of the same highway within `p.offroad_refuge_reach`.
- o2, "free passage": `p.free_passage_width`, measured across the subject's open side to the road edge, an obstruction or another standing vehicle abreast.
- o3: `st.sight_distance` at the subject's place. "In each direction" is a disclosed reading.

**Reversal signal.** A labelled rural halt on a shoulder that is unusable (obstructed or soft). That would require a firmness or obstruction reading of the shoulder.

## NRS_484B_450_1a — no stopping on a sidewalk
**Decision.** The same segmentation and atoms as NRS_484B_450_1g for the shared lead-in, with "in compliance with law" carried as `required_by(halt, s)`. "On a sidewalk" is `rel.occupies` and `st.sidewalk`.

**Subsection 3.** Both the reference and the appended permission are residues of scope `none`. Subsection 3 concerns only bicycles, electric bicycles and electric scooters, and DEF-NRS-484A-320 excludes all three from "vehicle", so the duty on a vehicle is unchanged.

**Reversal signal.** The run's reading classifying a bicycle class as included in the vehicle aggregate.

## NRS_484B_450_1b — no stopping in front of a driveway
**Decision.** The same lead-in as NRS_484B_450_1a. "In front of a public or private driveway" reuses the index's atoms for LVMC_11_52_130_A7:
- abreast of the entrance along the subject's carrier (`prim.region_gap_along` is zero);
- within `p.curbside_feature_reach` of it.

The entrance kinds read follow DEF-NRS-484A-190: driveway, private road and property entrance. Alley is excluded, since an alley is a highway. The law's own words "public or private" admit the entrance whatever its private attribute.

**Reversal signal.** The operator excluding property entrances such as a public lot.

## For the operator
- **Mark stripping.** Spans assume the `[item: …]` and `[supplementary: …]` marks are stripped before matching. "(a)", "(c)" and "8." also occur inside the marks.
- **No witness possible for 12a.** NRS_484B_300_1's `no_effect_20_broken` witness (cumulative, NRS_484B_307_12a) cannot show the target violated, because 12a is a permission and is never violated. The witness is written as 12a applying while the node is violated through another device. Accept that reading, or decide how a cumulative entry on a permission should be witnessed.
- **300-1 depends on declared purposes.** NRS_484B_300_1's verdicts depend on which rules declare `device_instruction`. Until the 307 nodes declare it, `lawful` reads few of them; declaring the scope incomplete keeps the node unknown rather than falsely compliant.
- **Barricades in 327(2).** NRS_484B_327_2 reads every temporary traffic control device governing a region as a closure. If work-zone channelization proves this too wide, file an `atom` gap: a closure attribute on `dev.temporary_traffic_control`.
