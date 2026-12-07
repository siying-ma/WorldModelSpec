# Plan — batch 22 (NRS 484B.297(1)–(2), NRS 484B.307(2)(a), (2)(b), (3)(a), (4)(a), (12)(a), (12)(b))

There are nine nodes and no new concepts. Every concept called is a record that an earlier batch of this iteration proposed: `drv.motion.moves_along_carrier`, `drv.motion.moves_against_carrier`, `drv.motion.at_rest`, `drv.position.enters_region`, `drv.position.leaves_region` and `drv.motion.heading_change_since_entry`. No law-local aggregate is used, so `aggregates.jsonl` is empty. There are no gaps. Every parameter except the catalogued `p.heading_since_step_carla_scene_graph` is proposed again, with the name, value, unit and convention the earlier batch gave it.

## NRS_484B_297_1 — walking along a highway where sidewalks are provided

- **Decision.** One prohibition node. Its subject is the admitted pedestrian aggregate.
- **Condition.** "Where sidewalks are provided" is a sidewalk lying on a highway (`st.on_way`) within `p.sidewalk_reach` of the pedestrian's body (`st.region_geometry`). This reuses the mapping of LVMC_11_30_090.
- **Obligation.** "Walk along and upon an adjacent highway" means the pedestrian moves along (`drv.motion.moves_along_carrier`) a lane, shoulder or bicycle lane or path lying on that same highway, with its footprint on that carrier and on no sidewalk.
  - This departs from the mapping index entry for LVMC_11_30_090 ("adjacent roadway" → lane, roadway). The words here say "highway", which by DEF-NRS-484A-095 and the `st.highway` contract includes shoulders. So shoulders and bicycle lanes are added.
  - Unlaned roadways are left out because they carry no axis to walk along. This is disclosed as a narrowing.
- **Reference.** "Except as otherwise provided in subsection 6" is disposed of by composing NRS_484B_297_6_o1 and NRS_484B_297_6_o2 as exceptions with `reads: "rule"`.
  - Both nodes apply in the same situation: a pedestrian who left an obstructed sidewalk to detour on the adjacent highway. In that whole situation subsection 6 gives leave to be on the highway, which is exactly what subsection 1 forbids.
  - The validator notes that _o1 declares a case, `travel_in_bicycle_lane`. That case covers only clause (c), the bicycle lane. Reading it instead of the rule would leave a pedestrian detouring in an ordinary lane condemned by subsection 1, so the rule is read whole.
- **Reversal signal.** A gate or label finding that subsection 6's detour applies to only part of 297_6_o1's applicability. In that case 297_6_o1 should declare a permits case for the lead-in leave ("may proceed … on the immediately adjacent highway"), and this node should read that case.

## NRS_484B_297_2 — walking where sidewalks are not provided

- **Decision.** One node. "Pedestrians walking along highways" is a pedestrian moving along a lane, shoulder or bicycle lane or path of a highway, with its footprint on it. "Where sidewalks are not provided" is no sidewalk of that highway within `p.sidewalk_reach`.
- **Obligation.** On each such carrier, the pedestrian moves against the carrier's designated direction (`drv.motion.moves_against_carrier`).
  - I read "on the left side … facing the approaching traffic" through `st.lane_direction`: the direction designated for the carrier's traffic. Under right-hand traffic, carriers whose direction opposes the walker lie on the walker's left.
  - The term "traffic" is admitted as an aggregate for this law, but it is **not** claimed. The duty concerns traffic that may approach, whether or not any road user is present. Claiming the aggregate would make the duty turn on the presence and class of other road users, which the words do not require. The reading is disclosed as a narrowing on the obligation.
- **Reference.** Subsection 6 is composed in the same way as in 297_1. In the detour situation, clause (b) expressly lets the pedestrian walk "regardless of the direction of traffic", which is exactly what subsection 2 forbids.
- **Reversal signal.** The selection role, or a gate, requires the admitted `DEF-NRS-484A-285::traffic` aggregate to be claimed on the obligation span. It would then be added as a condition on oncoming members of the aggregate on the carrier.

## NRS_484B_307_12a — green down-arrow lane signal (permission)

- **Decision.** "May drive in any lane over which the green signal is shown" contains no "only", so this is a permission node. It declares the permits case `drive_in_green_arrow_lane`.
- **Reading of "facing the signal".** The head governs the vehicle's lane (`dev.governs`) and lies ahead of the vehicle along its heading (`dev.position`, `kin.position`, `kin.heading`). This separates the two heads of a reversible lane. The reading is stated in the element's justification. The validator does not allow narrowings on condition spans.
- **Purpose.** None is declared: a permission cannot meet the violated/not-violated pair of purpose witnesses.
- **Reversal signal.** A source that records which way a head faces, which would replace the "head lies ahead" test.

## NRS_484B_307_12b — red X lane signal

- **Decision.** One node, purpose `device_instruction`. "Must not enter or drive in" is read as: wherever the vehicle's footprint overlaps a lane governed by a red-X head that lies ahead of it, the vehicle is at rest.
  - An entry is motion at which the footprint comes to overlap the lane. Driving in it is motion while the footprint overlaps it.
  - So the duty requires a halt, and the node declares the requires case `in_red_x_lane`, with the halt, drive and creep witnesses.
- **Consequence.** A vehicle caught in a red-X lane is held to rest until its footprint clears the lane. This is the literal reading and is disclosed as a narrowing.
- **Reversal signal.** A labelled recording in which a vehicle leaving a red-X lane by a lane change is judged compliant. "Drive in" would then be read as moving along the lane (`drv.motion.moves_along_carrier`), and the requires case would be withdrawn.

## NRS_484B_307_2a — circular green: vehicular traffic must yield

- **Decision.** One obligation node: "must yield the right-of-way".
- **Leave to proceed.** "May proceed straight through or turn right or left" and the clause about turn-prohibiting devices are residues of scope `none`. The yield duty binds such traffic whichever movement it makes, and whether or not a device prohibits the turn.
  - I did not plan a permits case for the leave. The gate holds a permits case to "act shown ⇒ not violated", which this node's own yield duty contradicts.
- **Facing the signal.** The head governs the carrier through which the vehicle approaches the intersection (`st.lane_enters`). This holds while the vehicle is on that carrier, or within the intersection and continuously so since it was on it (`since`).
- **Who is protected.** Other vehicles and pedestrians within that intersection, or in a crosswalk that marks the entrance of a carrier entering it (`st.entrance_of`). A crosswalk on a leg that has no approach carrier is therefore not read.
- **"Lawfully".** This names no rule, so it is the rule-set operator `lawful` on the quantified road user, with scope `purpose` / `device_instruction`. Being lawfully within an intersection is a continuing state ruled by device instructions.
- **"At the time the signal is exhibited".** Read as the judged observation, at which the circular green is shown. This protects oncoming traffic that entered on the same green.
- **Right-of-way.** The standard, from DEF-NRS-484A-210 ("danger of a crash"), is operationalized by the closest-approach primitives:
  - `p.conflict_*` for vehicles;
  - `p.pedestrian_crossing_conflict_*` for pedestrians.
- **What counts as yielding.** At rest, or slowing at `p.conflict_response_deceleration` or more.
- **Cases.** No requires case is declared, because the node reads a rule-set operator.
- **Reversal signal.** Labels that protect only road users already within the intersection when the green began. The condition would then be anchored by a `since` to the rise of the circular green.

## NRS_484B_307_2b — circular green: pedestrians may proceed (permission)

- **Decision.** A permission node with the permits case `proceed_across_in_crosswalk`. "Facing such a signal" is `dev.governs_crossing` from the traffic signal head showing the circular green alone.
- **Reference to NRS 484B.283** — each node of the law is disposed of:
  - **Exceptions, read as a whole:** 283_1d3_o1, 283_1d3_o2, 283_1d4_o1 and 283_1d4_o2. Under a flashing indication without a countdown, or a steady "Don't Walk", the pedestrian signal directs otherwise: do not start, or clear the highway. None of these nodes declares a case.
  - **`no_effect`, cumulative:** 283_1d1 ("Walk": same leave; its duty falls on drivers) and 283_1d2 (countdown: same leave, plus a completion duty that stands beside it).
- **Reversal signal.** 283_1d3_o2 or 283_1d4_o2 gaining a permits case for "may continue to cross". That case would then be read instead of the whole rule.

## NRS_484B_307_3a — circular green with a green turn arrow

- **Decision.** Built like 2a. Pedestrians in an adjacent crosswalk, and other traffic (the admitted traffic aggregate) using the intersection, are each read as `lawful` under scope `device_instruction`.
- **Residues of scope `none`.** The leave to move, and the closing sentence advising drivers that opposing traffic faces red, add no condition to the yield duty.
- **Duplicate words.** The two occurrences of "lawfully" are segmented as "lawfully" and "lawfully using", so each span text is unique.

## NRS_484B_307_4a_o1 and NRS_484B_307_4a_o2 — green turn arrow alone

"May proceed only in the direction indicated" contains "only", which confines the conduct and so states a duty. The line therefore has two obligations, numbered in text order.

- **4a_o1 (direction).** Judged at the observation where the vehicle leaves the intersection.
  - The head's display is read at the vehicle's latest entry (a `since` over `drv.position.enters_region`), which carries "so long as the arrow is illuminated".
  - The heading change since that entry (`drv.motion.heading_change_since_entry`, step `p.heading_since_step_carla_scene_graph`) must lie in the band of a displayed arrow: left ≥ `p.turn_heading_min`; right ≤ −`p.turn_heading_min`; U-turn ≥ `p.u_turn_heading_min`; straight, magnitude below `p.turn_heading_min`.
  - A left arrow admits a U-turn to the left (narrowing).
  - "Alone" is read as no circular indication on the head.
- **4a_o2 (yield).** Built like 3a, without the "at the time" clause.
- **Reversal signal.** Labels that treat a red ball shown with a green arrow as "a green turn arrow alone", or the reverse. That would change the reading of "alone" in both nodes.

## For the operator

- **Leave to proceed in 307(2)(a) and 307(3)(a).** In these two nodes it is carried as residue of scope `none`; no permits case is declared, because the gate's control check on a permits case would contradict the yield duty in the same node. If other laws need to read this leave (for example, as an exception to a red-signal duty), it needs a home: either a separate permission node for the "may proceed" sentence, or a convention that lets a permits case carry the conditions of the yield duty.
- **Subsection 6 cases.** NRS_484B_297_6_o1 declares only the bicycle-lane case. Its lead-in leave ("may proceed with due care on the immediately adjacent highway to move around such an obstruction") is read here through the whole rule. A permits case for that leave on 297_6_o1 would let 297_1 and 297_2 read it precisely.
- **The `lawful` operator.** It is used with scope `device_instruction` on quantified road users in 307(2)(a), (3)(a) and (4)(a). If the run declares that purpose scope incomplete, these yield duties will report unknown wherever a lawful protected road user is in conflict.
- **Purpose witnesses.** NRS_484B_307_12b, 2a, 3a, 4a_o1 and 4a_o2 declare the `device_instruction` purpose, with on/off witnesses. The two permission nodes (12a, 2b) declare no purpose.
