<!-- batch-01 -->
# Plan — batch 01 (iter-001, run full221s-1213-1847)

Eleven nodes from eight law lines. The only aggregates used are the admitted ones, `DEF-NRS-484A-320::vehicle` and `DEF-NRS-484A-285::traffic`. No law-local aggregates are needed, so `aggregates.jsonl` is empty. The validator accepts all eleven nodes.

## Nodes

**LVMC_11_12_070_A_o1** — I split "shall stop as required by this Code" into the obligation "shall stop" and the reference "as required by this Code". The reference is carried as a compliance composition with LVMC_11_20_040 (the Code's stop at a stop-signed entrance). I read "through highway" through `drv.road.priority_way_at`. The node applies when s is on an approach carrier into x that lies on no priority way. *Reason:* the Code's stop requirement at such an entrance lives in 11.20.040. Restating it here would fork the place and timing rules. A yield-signed entrance needs no stop under the Code, and an unengaged composition counts as complied with. *Reversal signal:* this changes if the corpus gains another Code rule that requires a stop at a through-highway entrance (for example, a yield-sign stop when traffic is present). That rule would then be added as a second composition.

**LVMC_11_12_070_A_o2** — The yield duty: s does not enter x while either (i) a vehicle that entered from the through highway is still in x, or (ii) a vehicle approaching on a carrier of the through highway is an immediate hazard. "Immediate hazard" is operationalized as closest approach within `p.yield_critical_gap` and below `p.conflict_clearance`, using the gap-acceptance convention for two-way stop control. *Reason:* the words name two classes of vehicle and one standard of closeness. Entry is the act that takes the right of way. *Reversal signal:* this changes if adjudication shows yield violations that happen after entry (turning into a vehicle's path inside x). Those would need a path-within-x clause.

**LVMC_11_12_070_B** — I read the duty on through-highway traffic as conditional on "said driver" (u) having halted on its minor approach outside x, then stayed on that approach or in x, and now moving. s, approaching on the priority way, must not enter x while it and u are in conflict (`p.conflict_horizon`, `p.conflict_clearance`). "Having so yielded" is carried as its words say, as a recorded halt. "About to enter or cross" is an observable reading of intention, taken from u's movement. *Reason:* the subsection gives the minor-road driver precedence only after it has done what (A) requires. Without that history the through-road vehicle keeps its precedence, as branch_2 shows. *Reversal signal:* this changes if review holds that a driver who gave way without halting (at a yield sign) has "so yielded". The halt would then be replaced by an absence-of-conflict history.

**LVMC_11_18_020** — The two grants of authority are definitional. They establish what the school crosswalk and its "School-Xing" sign are: a `dev.zone_sign` of kind school_crossing governing the approach carrier, and the crosswalk marking that carrier's entrance. The duty is that s does not drive into that crosswalk while a person on foot, or a person on a human-powered or electric device that DEF-320 excludes from "vehicle", is in it on s's side of the centre line. On a one-way roadway, the whole roadway counts as s's side. "The street" is carried by `asm.within_city_limits`. *Reason:* the sign is tied to the crosswalk through the regions it governs, never by distance. Side of the roadway is read against the way's recorded centre line. *Reversal signal:* this changes if scenes show school signs recorded only as pavement lettering, or crossings with no recorded centre line on two-way streets. The node returns unknown for those.

**LVMC_11_52_130_A13** — This is a halt prohibition (`drv.motion.at_rest`) within the literal thirty feet of a roadside-mounted (`dev.mounting`) official control device. The device must govern a region on the highway s occupies. It carries the four meets-duty exceptions shared with the 11.52.130 siblings: conflict with traffic, required by law (`rule_sets` required_by halt), police direction, and device direction. Purpose is standing_or_parking, with its halt/creep scenario pair. *Reason:* "official" is read through the device's presence, and every recorded regulatory, warning or guiding device kind counts. The distance is to the device's recorded position. *Reversal signal:* this changes if adjudication shows overhead-mounted heads treated as "at the side of the roadway", or pedestrian-only heads counted. The device-kind list or the mounting value would then widen.

**LVMC_11_52_130_A9** — The same halt prohibition and exceptions, in two places. The first is within the literal twenty feet of a fire station entrance (`st.fire_station_entrance`). The second is on the opposite side of the street, within the literal seventy-five feet: s and the entrance lie on opposite sides of the street's centre line. *Reason:* the ontology records a station only by its driveway entrance, so "such station" is measured to it. The opposite side is decided by the centre line's lateral offset against the entrance's. *Reversal signal:* this changes if scenes record fire stations as building regions. The seventy-five-foot distance would then be measured to the building.

**NRS_484B_250_4_o1** — An umbrella node. When s enters an intersection under an uncovered, inoperative signal head, it must proceed "as if a stop sign had been erected". That is carried as compliance with the line's own two further duties (o2, o3), and no stop sign is invented from the scene. *Reason:* the line spells out exactly what the stop-sign fiction requires. *Reversal signal:* this changes if a library stop-sign rule is meant to be applied by fiction. The compositions would then retarget that rule.

**NRS_484B_250_4_o2** — The stop before entry, at the first place that exists in this order: the clearly marked (pavement) stop line, else the near crosswalk, else the carrier's entrance end at the edge of x. The search runs back to the approach start or the previous entry, and the recording's start is not an end. The history_boundary scenario shows that a halt upstream of the stopping zone does not count. *Reason:* this reuses the stop-place reading the library already applies to the same NRS wording. The "point ... where the driver has a view" is read as the intersection edge (an observable reading of perception). *Reversal signal:* this changes if scenes carry sight-line data. The third place would then become the nearest point with a view of the cross road.

**NRS_484B_250_4_o3** — After such a stop, s proceeds. At entry, no vehicle may be in x, and none may be waiting on another approach with an earlier halt onset. While s is in x, every conflict (horizon/clearance) must be met by s being at rest or decelerating by at least `p.conflict_response_deceleration`. *Reason:* "yielding to vehicles which have previously completed a stop" is an arrival-order comparison, and "cautiously" is the conflict response. *Reversal signal:* this changes if adjudication treats simultaneous halts as needing a right-hand tie-break. The 250(2) logic would then be composed in.

**NRS_484B_250_1** — At an intersection with no uncovered signal head, stop sign or yield sign, s does not enter x while a vehicle from a different highway is in it. Subsection 5's exceptions lift the duty: device control, and opposed approach directions where either driver intends or is making a left turn. The other driver's intention is read from its left signal, and s's own from the declared `int.left_turn`. "Except as otherwise provided in subsection 4" is recorded as no_effect (disjoint) toward the three 250(4) nodes. *Reason:* subsection 4 applies only where a signal head controls the intersection, which is exactly where subsection 5 removes this section, so the clause only preserves subsection 4. *Reversal signal:* this changes if a library rule makes 250(4) depend on 250(1)'s precedence. The no_effect would then become a composition.

**NRS_484B_250_2** — When s and v enter x from different highways within `p.simultaneous_entry_time` of each other, and v is on s's right, s must yield. The device exception, opposite-direction exception and 250(4) no_effect records are the same as in 250(1). *Reason:* "approximately the same time" is read under the arrival-order convention, and "on the right" by `rel.bearing`'s lateral sign at s's entry. *Reversal signal:* this changes if approaches at oblique angles produce right/left verdicts that contradict the approach geometry. The test would then be read from the carriers' directions instead of the bearing.

## For the operator

- **"As required by this Code" (LVMC 11.12.070(A))** is read as LVMC 11.20.040 only. Any other Code rule requiring a stop at a through-highway entrance must be added as a further composition.
- **Readings the validator does not let me mark as narrowings on conditions or exceptions**, so they are written out in the elements and the obligation text instead:
  - LVMC 11.12.070(B): "having so yielded" means a recorded halt on the minor approach.
  - LVMC 11.18.020: with no recorded centre line on a two-way way, the side is unknown.
  - LVMC 11.52.130(A)(9): the seventy-five feet is measured to the station's driveway entrance, and the opposite side is decided by the centre line (unknown without one). The driveway's private ownership (DEF-190) is not recorded and is not read.
  - LVMC 11.52.130(A)(13): a device reaches s only through a region it governs on s's highway, so pedestrian-only heads are not reached.
  - NRS 484B.250(5): "controlled by official traffic-control devices" means an uncovered signal head, stop sign or yield sign governing x or an entering carrier.
- **NRS 484B.250(5) "Except as otherwise provided in subsection 4"** is recorded on both 250(1) and 250(2) as no_effect (disjoint) toward the three 250(4) nodes.
- **NRS 484B.250(4) o1 is an umbrella composition** of o2 and o3. Its violations duplicate theirs by design.

<!-- batch-02 -->
# Plan — batch-02

Eleven nodes, all `accept` by the validator. No law-local aggregates (`aggregates.jsonl` is empty) and no new concept records: every node reuses catalogued concepts (`drv.motion.at_rest`, `drv.position.enters_region`, `drv.road.priority_way_at`, `drv.road.yield_controlled_carrier`, `drv.control.stop_go_signal_operating`, `drv.motion.heading_change_since_entry`).

## Nodes

**NRS_484B_257_1_o1 — stop or yield at the place before a through highway.** Decision: a rule-4c duty, an act due at a place before an event. The event is the entry into the intersection through a sign-governed approach carrier at an intersection where some highway has priority. The place follows the words' order: pavement stop line, then the crosswalk, then the carrier's entrance end. The act is at rest under a stop sign, and at rest or decelerating under a yield sign alone. The search runs back to the approach start or the previous entry, and history before the recording is not counted. A police officer's direction or a stop-and-go signal lifts the duty. Reason: the law fixes where the stop must happen, not just that it happens, and "slowed or stopped" in the next sentence defines what yielding at a yield sign means. Reversal signal: replay finds compliant stops judged violated because the recorded stop-line association is missing or offset, or a yield-sign approach slows only gently. Either would mean the place order or the deceleration reading needs its parameter revisited, not the structure.

**NRS_484B_257_1_o2 — yield to through-highway vehicles while crossing.** Decision: at every observation inside the intersection, the subject must be at rest whenever a vehicle that entered from the through highway, or one approaching on it, is in conflict. Conflict is read by closest approach within the gap-acceptance horizon and clearance. A `requires` case holds this to halt, drive and creep scenarios, with purpose `device_instruction`. The words "After having stopped…" are carried as a residue of order only. Reason: the right-of-way definition's "danger of a crash" is what the conflict test measures. The yield is owed whether or not the earlier stop was made, and that stop is judged by o1. Reversal signal: replays where a driver correctly crosses ahead of a distant through vehicle are flagged violated. That would point at the critical-gap value, not at the reading.

**NRS_484B_257_2_o1 — stop or yield at intersections that are not part of a through highway.** Decision: the same rule-4c structure as 257_1_o1, applied where no highway has priority (e.g. all-way stops). The words "in compliance with the manner prescribed in subsection 1" became a `compliance` composition of NRS_484B_257_1_o1. NRS_484B_257_1_o2 is marked `no_effect` (disjoint): its through-highway applicability never meets this node's. Reason: the validator ruled that these words require subsection 1 to be complied with, so a definition borrowing was not allowed. This node's own duty restates the place and manner so it still has content where the composed rule does not engage. Reversal signal: a decision that subsection 1's rule should apply here despite its through-highway condition. That would call for an execution composition with a re-bound applicability instead.

**NRS_484B_257_2_o2 — proceed cautiously, yielding to vehicles not so obligated.** Decision: the subject must be at rest inside the intersection whenever a vehicle whose approach is not yield-controlled is in the intersection or approaching closely enough to conflict. "Cautiously" is read through the participle "yielding". A `requires` case adds halt/drive/creep scenarios and the `device_instruction` purpose. Reason: the sentence attaches caution to the yielding it names, and `drv.road.yield_controlled_carrier` identifies exactly the vehicles "so obligated". Reversal signal: the operator wants caution read toward pedestrians or other road users too. That would add an operationalized standard beyond the yield.

**NRS_484B_607_1a — decrease speed when approaching a traffic incident.** Decision: comply with NRS_484B_600_1a (composed). Also, once the approach has lasted a perception-reaction time, the subject must be at rest or have decelerated since the approach began. A traffic incident is read item by item from subsection 3: a stopped emergency vehicle with a flashing red front lamp, read via the borrowed equipment definition as an approved abstraction; a stopped tow car with amber flashing or steady blue lamps; a utility or other vehicle stopped or slower than the median same-direction flow, with amber flashing lamps; a stalled vehicle. Debris on the roadway is an atom gap (see below). Reason: "decrease" is a change, so it needs a deceleration witness; "reasonable and proper" is the basic-speed rule the text names. Reversal signal: the basic-speed node is not available for composition, or replays show drivers who were already slow being flagged.

**NRS_484B_607_1b — proceed with caution.** Decision: a surrogate standard. Wherever a conflict with the incident or road users at it looms within the conflict horizon and clearance, the subject must brake at least at the conflict response deceleration. "Proceed" is what the duty attaches to; it does not require motion. Reason: caution has no observable form of its own; conflict avoidance with a braking response is the convention used elsewhere in the library. Reversal signal: an accepted catalogue concept for cautious driving appears and should replace the surrogate.

**NRS_484B_607_1c — be prepared to stop.** Decision: a surrogate standard by stopping sight distance. The subject must be at rest, or its reaction distance plus braking distance must fit within the gap to the incident. The braking deceleration is chosen by the recorded surface: ice or snow, wet, or dry. The comparison is written without division. Reason: "prepared to stop" is about being able to stop before the incident, and that is what stopping distance measures. Reversal signal: replays where the incident is far off at the start of the approach produce spurious violations. That would point at the approach reach parameter.

**NRS_484B_607_1d — move away from the incident's lane if possible, unless unsafe.** Decision: once the approach has lasted the pull-over time, the subject must be in a lane of its direction that is neither the incident's lane nor adjacent to it. "If possible" is operationalized as such a lane existing plus enough time having passed. "Unless … unsafe or impossible" covers a road user within the lane-change critical gap, ice or snow, reduced visibility, or too little distance to the incident to react and brake. Both standards are surrogates. Reason: the words make lane existence and safety explicit conditions, and gap acceptance is the standard lane-change convention. Reversal signal: shoulder incidents. Under the literal "lane or lanes where the traffic incident is located", an incident that occupies no lane does not engage this node.

**NRS_484B_267_2f_o1 — emergency or regulatory vehicle approaches the driver.** Decision: the trigger is the subject and a moving or preparing-to-move emergency or regulatory-agency vehicle with a flashing red front lamp closing within the siren-warning horizon and clearance. The duty is compliance with NRS_484B_267_1a, NRS_484B_267_1b_o1, NRS_484B_267_1b_o2 and NRS_484B_267_1c. "Preparing to move" is read through its definition (movement, hand signals, plus turn indicator) as an intention reading. Reason: item (f)(1) only redirects to subsection 1, so composition is the faithful carriage. Reversal signal: the composed subsection-1 nodes change their binders, which would require the map to be extended.

**NRS_484B_267_2f_o2 — emergency or regulatory vehicle stops.** Decision: the same trigger, with the vehicle now at rest after moving or preparing to move during the approach. The duty is compliance with NRS_484B_607_1a–1d, with the stopped vehicle bound as the incident `i`. Reason: item (f)(2) redirects to the traffic-incident rules, and the stopped vehicle is the incident they speak of. Reversal signal: see the regulatory-agency coverage note below.

**NRS_484B_307_8d — small conveyances may proceed on a red that does not change.** Decision: a permission node, with one `permits` case and no conduct. A motorcycle, moped, trimobile, bicycle, electric bicycle or electric scooter may enter the intersection straight or turning (not reversing) when all of these hold:
- its head shows a steady red alone;
- it has been at rest at the required place;
- the other approaches' heads have gone green more times than the literal count while its own head stayed red;
- it is not in conflict with pedestrians or with traffic proceeding on a green.

The phrase "two complete cycles" is a literal. Why the signal does not change is read by its staying red (status reading). "No other device … prohibits … such turns" is carried by assumption `asm.no_turn_prohibiting_device`. Reason: the ontology has no device that prohibits a turn, and the clause is conditional ("if applicable"). Reversal signal: a turn-prohibition device enters the ontology, or a scene records one. Then the assumption should become an element and the permission should narrow.

## For the operator

- **Debris gap (`st.region_overlap`).** All four NRS-484B-607-1 nodes carry an atom gap on "(k) Debris on the roadway". No atom places a structure region on a roadway region. `st.obstruction` covers "on or beside", `st.on_way` relates only to highways, `st.region_geometry` and `rel.occupies` concern road users. Until a region-overlap relation is added, debris does not make a traffic incident in these nodes. The nodes are accepted with the gap recorded.
- **Regulatory-agency vehicles under 267(2)(f)(2).** The composed NRS 484B.607 rules engage only for the incident kinds listed in 607(3). A regulatory-agency vehicle that is not an emergency vehicle, and is not shown as a slow or stopped vehicle with amber flashing lamps, engages none of them. In that case NRS_484B_267_2f_o2 complies vacuously. This follows the text, but it is a coverage hole worth knowing.
- **257-2 composition of 257-1.** The validator required an execution (`compliance`) composition for "in compliance with the manner prescribed in subsection 1". The composed node NRS_484B_257_1_o1 never engages at non-through intersections, so the conjunct adds nothing there. The place and manner are restated in NRS_484B_257_2_o1's own duty, so the node is not empty.
- **History boundary for the stop duties.** For both rule-4c nodes, when the recording begins inside the stopping zone and shows no halt before entry, the verdict is `violated`. History before the recording is not counted. This is a deliberate choice, and each node has a `history_boundary` scenario covering it.
- **Shoulder incidents and 607-1d.** An incident that occupies no lane does not engage the move-over duty under the literal reading. NRS_484B_607_1a–1c still apply.
- **New parameters proposed:**
  - `p.incident_approach_reach`: stopping-sight-distance convention.
  - `p.flow_neighbour_reach`: neighbourhood used to sample the normal flow.
  - `p.flow_speed_margin`: slow-vehicle margin below the median flow.

  Their values and sources are in the `param_proposals` of the 607 nodes.
- **Turn-prohibition assumption.** NRS_484B_307_8d assumes no other device prohibits the turn, because the ontology has no turn-prohibiting device. A scene with a no-turn sign would therefore be wrongly covered by the permission.

<!-- batch-03 -->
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

<!-- batch-04 -->
# Plan — batch 04 (NRS 484B.450(1)(c)–(f), (i)–(l))

All eight places share one lead-in, so every node carries it the same way. **Decision:** the duty is `drv.motion.at_rest` of the vehicle-aggregate subject `s`, with "stop" read under DEF-NRS-484A-260 ("any halting, even momentarily"), because that definition applies "when prohibited"; stand/park are halts the joined prohibition already covers. The four exceptions are `meets_duty`: conflict avoidance through the `in_path_ahead` / closest-approach pattern the sibling 1g/1h nodes use; "in compliance with law" as `rule_sets required_by halt`; a police officer's direction with indication `stop`; and a stop sign, a red or flashing-red signal at its marked stop point, or an active railway signal or gate (`dev.railway_signal_or_gate` added to the index mapping, following 1g). No law-local aggregates and no new concepts. **Reason:** the lead-in reuses the mappings already published, so the eight places differ only in their place condition. **Reversal signal:** a published sibling that reads "stop" as excluding momentary traffic halts, or that drops the railway device from s7, should be followed here.

**NRS_484B_450_1c (within an intersection).** **Decision:** applicability is `rel.occupies` of an `st.intersection`. **Reason:** the contract of `st.intersection` already excludes alley junctions, which matches DEF-105. **Reversal signal:** if Core ever gets an intersection region that excludes the crosswalks, check whether "within" should still count a footprint overlapping only the crosswalk part.

**NRS_484B_450_1d (fire hydrant).** **Decision:** there are two branches. The first is a hydrant within 15 ft (`st.region_geometry`) where angle parking is *not* permitted. The second is a hydrant within 20 ft where angle parking is permitted, meaning a space governed by a satisfied `angle_parking` sign or with `angle_marking` true, *and* the trace declares `asm.local_ordinance_hydrant_greater_distance`. **Reason:** read literally, "a place where parallel parking is permitted" would vanish right where it matters, because the hydrant itself makes parking unlawful there. The words contrast parallel with angle parking, so I take the parallel branch as the complement of the angle branch. The local ordinance cannot be seen in the scene, so it is an assumption. **Reversal signal:** if an audit finds that the angle branch without the ordinance (a hydrant 15 ft away in an angle space) should still be forbidden, widen the first branch to cover every place.

**NRS_484B_450_1e (on a crosswalk).** **Decision:** `rel.occupies` of an `st.crosswalk`, marked or unmarked. **Reason:** `st.crosswalk` covers both parts of DEF-065. **Reversal signal:** none expected.

**NRS_484B_450_1f (within 20 ft of a crosswalk).** **Decision:** ground distance from the body to the crosswalk, at most the literal 20 ft. Being on the crosswalk counts, at distance zero. **Reason:** "within" is a distance, and `st.region_geometry` is the distance contract. The device exception keeps a legal signal stop at the line from being a violation. **Reversal signal:** a ruling that the 20 ft runs only along the curb on the approach side would need a gap-along reading instead.

**NRS_484B_450_1i (railroad).** **Decision:** `st.railway_track` of kind `railroad` within 50 ft, using the nearest point of the track outline as "the nearest rail". **Reason:** DEF-200 excludes streetcars, which is the kind split. **Reversal signal:** if the track outline is recorded as the right-of-way rather than the outermost rails, the distance is understated and needs a rail-level region.

**NRS_484B_450_1j (fire station).** **Decision:** there are two branches. One is an entrance within 20 ft. The other is the far side of the highway's centre line from an entrance on the same highway (lateral offsets of the centre line and the entrance from s have the same sign, and the centre line's is smaller in magnitude), with the same entrance within 75 ft. **Reason:** "opposite side" means across the dividing line. `st.on_way` ties the entrance to the highway s occupies. **Reversal signal:** traces with no recorded centre line (unmarked roads) will leave branch (ii) unknown. If that is common, a geometric-centre fallback is needed in Core.

**NRS_484B_450_1k (excavation/obstruction).** **Decision:** "alongside or opposite" means s on the same highway as an `st.obstruction`, with `prim.region_gap_along` of zero along a lane s occupies (or else another travel region). "Would obstruct traffic" is an operationalization, not a surrogate: s overlaps a lane of that highway, or leaves less than `p.free_passage_width` between its body and the obstruction. **Reason:** the standard is about the passage left past the obstruction, which can be measured whether or not traffic is present at that moment. **Reversal signal:** if audits show halts on wide shoulders that still block traffic, for example in a single-lane work zone, the lane test needs a check on remaining lane width.

**NRS_484B_450_1l (double parking).** **Decision:** another vehicle `v` at rest, standing at a road edge of a highway it occupies (edge offset within `p.pull_over_edge_offset`). s is abreast of it (`rel.longitudinal_overlap` > 0), on v's side away from that edge, with a lateral surface gap below `p.free_passage_width`. **Reason:** "on the highway side" means beside v, away from the curb, with no lane between them. **Reversal signal:** a queue of cars beside a parked car at a signal is excused only by the s4 or s7 exceptions. If that turns out too narrow in practice, reconsider the abreast test.

## For the operator

All eight nodes validate `accept`. One new assumption is introduced: `asm.local_ordinance_hydrant_greater_distance`. Without it, 1d's 20-ft branch never fires. The validator rejected "reading" narrowings on exception and condition spans, so these readings now live only in the element justifications and in this plan: conflict, police stop, the parallel-vs-angle split, the opposite side, alongside, and double parking. Treat them as interpretive choices open to audit. 1j's opposite-side branch depends on a recorded `st.centre_line`. 1k and 1l depend on `p.free_passage_width`, and 1l also on `p.pull_over_edge_offset`; their values set how strict these readings are.

<!-- batch-05 -->
# Plan — batch 05 (stopping, standing and parking in specified places)

Eight laws, one node each; no concept records, no law-local aggregates (`aggregates.jsonl` is
empty). Every node binds one road user `s` of the admitted aggregate
`DEF-NRS-484A-320::vehicle`; "a person" is `ru.subject`, read through the vehicle's controlled
motion (agency reading). Each node declares the purpose `standing_or_parking`.

**Common reading of "stop, stand or park".** "Stop", when prohibited, is DEF-NRS-484A-260 ("any
halting, even momentarily"), so the prohibition is read as `drv.motion.at_rest`. Standing and
parking are narrower halts, so the stop prohibition covers them. The exceptions DEF-NRS-484A-260
attaches to "stop" travel with the word (rule 0c):
- **Avoiding conflict:** another member of traffic is in the path ahead within
  `p.queue_standstill_gap`, or approaches within `p.conflict_horizon` to below
  `p.conflict_clearance`.
- **A police officer's direction:** a `police_officer` stop direction governs a region `s`
  occupies.
- **A device's direction:** a stop sign or a red/yellow signal governs `s`'s approach carrier,
  with `s` within `p.stop_point_tolerance` of the marked entrance.

In the 450 lines the text states these exceptions itself, so each sits on its own span. In 460,
477 and 500 they are carried in the obligation element from the definition. These spans reuse
the mappings the earlier batches used for the same words in NRS_484B_450_1a/1g. Under all
three readings the exceptions excuse the halt whether it is a stop, a stand or a park. Read
literally, the standing and parking prohibitions would still catch a halt made in a queue,
which would be absurd.
*Reversal signal:* the operator rules that the standing and parking definitions are to be
applied without stop's exceptions.

**"In compliance with law"** (450 lines) is a `required_by halt` rule-set operator on `s`. These
nodes therefore declare no `requires` case.

## Nodes

**NRS_484B_450_1m.**
- **Decision:** applies while `s`'s footprint overlaps an `st.elevated_structure`, which covers
  "bridge, viaduct or tunnel". It reuses LVMC_11_52_130_A16's mapping of the same words.
- **Reversal signal:** a source that tells tunnels apart from bridges under another kind.

**NRS_484B_450_1n.**
- **Distance:** "within 5 feet" is a literal. It is read as the ground distance from `s`'s body
  to a `st.driveway_or_alley_entrance` of kind driveway, private_road or property. The kind alley
  is excluded, because an alley is a highway. The private attribute is not read: the law's words
  "public or private" widen DEF-NRS-484A-190.
- **Pointer to subsection 2:** "Except as otherwise provided in subsection 2" only points to the
  supplementary subsection of this same line. Its exception (a USPS vehicle on official
  business) is carried here directly, on its own spans:
  - **Postal vehicle:** `ru.official_vehicle` of kind postal, beside the vehicle aggregate.
  - **Official business:** the reused `fact.on_official_business`.
  - **Pointer words:** a residue of scope none.
- **Reversal signal:** the operator wants a separate node for subsection 2.

**NRS_484B_450_1o.** "Official traffic-control devices prohibit" is read through two kinds of
device:
- regulatory signs `no_stopping`, `no_standing` or `no_parking` that govern `s`'s region and
  whose conditions hold;
- curb zones of kind `no_stopping` or `no_parking`.

Each prohibition forbids the halt its defined word names:
- **Stopping:** any halt.
- **Standing:** `drv.motion.standing`.
- **Parking:** a halt, except one with a door open lasting at most
  `p.commercial_loading_dwell_time`. This reads DEF-NRS-484A-155's "temporarily ... loading or
  unloading of merchandise or passengers".

This is why the obligation span here also needs the standing and parking concepts, beyond the
index's plain `drv.motion.at_rest`.
*Reversal signal:* the ontology adds a curb kind or a sign code for standing prohibitions.

**NRS_484B_460.**
- **Applicability:** applies on a highway region on which lies a parking space with an angle
  device. Such a device is either an `angle_parking` sign that governs the space and whose
  conditions hold, or the space's official `angle_marking`.
- **Obligation:** a halt is lawful only in such a space with `s`'s heading aligned to the
  space's marked axis, within the proposed `p.parking_angle_heading_tolerance`.
- **When the axis counts as the indicated angle:**
  - where `angle_marking` is true;
  - where a governing sign's legend states no angle;
  - where the sign's legend angle is within the proposed `p.parking_angle_resolution` of the
    space's recorded angle.
- **Limit:** a sign legend angle that differs from the space's angle cannot be compared with a
  heading, because the formula language has no trigonometry. The verdict through that space is
  then unknown.
- **"Other than at the angle":** carried as a `meets_duty` exception.
- **Reversal signal:** an angle-valued heading measure in Core would let the legend angle be
  read directly.

**NRS_484B_477_1a.**
- **Ordinance:** "Unless otherwise provided by ordinance…" is the new assumption
  `asm.local_alley_ordinance` (lifts the duty). It follows the precedent of
  `asm.local_micromobility_ordinance`.
- **Place:** "in a business district" is `asm.in_business_district`; "within an alley" is
  `st.alley` with occupancy.
- **Loading goods:** "expeditious loading or unloading of goods" is a purpose reading: a door open
  during the halt, for at most `p.commercial_loading_dwell_time`. That parameter's convention is
  exactly the expeditious-loading bound.
- **Reversal signal:** a source recording cargo handling.

**NRS_484B_477_1b.**
- **Which alleys:** "in any other alley" is split so each part has one carrier:
  - "in any other": `asm.in_business_district` declared false;
  - "alley": `st.alley`.
- **Width condition:** the width left beside `s` is read across its heading. On each side it
  runs to the nearest road edge, cut short by any halted member of traffic or obstruction lying
  abreast. The larger side is compared with the 10-foot literal.
- **Reuse:** these are the atoms LVMC_11_52_050 uses for the same words, plus `kin.extent` and
  `st.obstruction`.
- **Reversal signal:** an alley-edge atom distinct from `st.road_edge`.

**NRS_484B_477_2.**
- **Decision:** "block the driveway or entrance to any abutting property" is read as `s`'s body
  lying within `p.curbside_feature_reach` of an entrance region of kind driveway, private_road or
  property. That parameter's convention is the distance at which a vehicle "stands in front of
  the feature".
- **Reversal signal:** a source recording the entrance's opening width, which would allow an
  occlusion test.

**NRS_484B_500.**
- **Decision:** the devices "erected at hazardous or congested places" are a `dev.zone_sign` of
  kind `hazardous_place` that does not mark a zone's end and whose conditions hold. The
  designated place is the travel region that sign governs.
- **Congested places:** the ontology has no separate kind, so `hazardous_place` is read as the
  designation these words make. This is disclosed as a status reading.
- **Reversal signal:** the operator says that kind excludes congested places. A
  `congested_place` zone-sign kind would then be filed as an atom gap.

## For the operator
- **New parameters (460):** `p.parking_angle_heading_tolerance` (ratio, 0.97) and
  `p.parking_angle_resolution` (deg, 5). Both need review.
- **New assumption:** `asm.local_alley_ordinance` (477-1a, 477-1b).
- **Stop's exceptions read across stand and park:** the reading of DEF-NRS-484A-260's exceptions
  as excusing standing and parking halts as well is a corpus-wide convention for these stopping
  prohibitions. Confirm or reject it once.
- **Zone-sign kind (500):** `hazardous_place` is read as covering congested places.

<!-- batch-06 -->
# Plan — batch 06

Six laws, eight nodes. No law-local aggregates (`aggregates.jsonl` is empty), no new concept records, no parameter proposals, no gaps. One new assumption (`asm.passenger_loading_zone_hours_in_effect`).

**NRS_484B_503 — no stopping, standing or parking in a passenger curb loading zone.** Decision: one prohibition node on the vehicle aggregate. It applies where the vehicle's footprint is on a `st.curb_zone` of kind passenger_loading. The duty is "not at rest", with three exceptions. The first is the law's own loading exception: at rest with a door open, for no longer than `p.door_open_passenger_time` since the halt began (`meets_duty`). The other two come from the DEF-NRS-484A-260 meaning of "stop": a halt to avoid conflict (a queue behind a road user in the path ahead, or an approaching road user), and a halt complying with an officer, a stop sign or a red signal. The zone's hours of effect go into a new assumption, `asm.passenger_loading_zone_hours_in_effect`, because no atom records when a zone's regulations are in force. "for any purpose or period of time" is a no-effect residue. Reason: "stop" is prohibited here, so DEF-260 rather than DEF-255 applies. "stand" and "park" are halts that "any halting" already covers, so the three words together forbid every halt. "Other traffic" in the conflict exception is read as any road user, because the traffic aggregate is not admitted for this law. Reversal signal: a catalogue atom for curb-zone hours would replace the assumption with a condition. The node should be revisited if traces show a long loading halt being judged a violation only because of `p.door_open_passenger_time`.

**NRS_484B_557_o1 — stop within 50 ft but not under 15 ft of a stop-signed railroad crossing.** Decision: a rule-4c search-in-past duty. The event is the vehicle entering a railroad crossing from a lane governed by a stop sign, on the crossing's highway. The act it looks for is a halt (`drv.motion.at_rest`, DEF-255) with the body 15–50 ft from the crossing outline. The search runs back to the later of two points: the last observation beyond 50 ft, or the previous entry. If it reaches the recording's start without finding the act, the result is violated (the `history_boundary` witness). The designation of the crossing as dangerous and the devices' official status are read through presence. The purpose is `device_instruction`. Reason: the law states what the stop sign instructs. The distance "from the nearest track" equals the distance to the crossing outline, because `st.railway_crossing` carries its nearest rail. The governed region locates the sign, never the place of the halt. Reversal signal: maps that draw the crossing region wider than the rails. In that case the band would be measured from the wrong edge, and the reading would need a rail-specific distance atom.

**NRS_484B_557_o2 — afterward proceed only with due care.** Decision: a separate node for the second obligation span. It applies after a halt in the 15–50 ft band under the sign, while the body stays within 50 ft of the crossing or on it. The duty: be at rest, or have no road user (a train included) approaching within `p.conflict_horizon` to below `p.conflict_clearance`. "Due care" is a surrogate traffic-conflict operationalization. A requires-case (`conflict_after_stop`) is held by halt, drive and creep witnesses, with a `device_instruction` purpose pair. Reason: "may proceed only upon" restricts the permission to proceed, so it states a duty. The earlier halt is carried in its own atoms rather than by composing o1, because the words need the halt itself, not compliance with o1. Reversal signal: if downstream review wants o2 to apply even when o1 was violated (no halt in the band), that would need a different trigger, such as entering after any approach under the sign.

**NRS_484B_560_7a — do not stop on a railroad crossing before completely crossing it.** Decision: a prohibition node. It applies while the vehicle is on a railroad crossing, or has been on it and has not yet got 15 ft or more clear of it. The 15 ft comes from subsection 8's definition of "completely cross", carried as a literal on the definitional span. The duty is "not at rest", with the DEF-260 exceptions for conflict avoidance and compliance with directions. The two causes subsection 7(a) names (no space beyond, insufficient undercarriage clearance) are read through the halt they explain (an `observable_reading` narrowing for purpose). Reason: "stopping" here is the prohibited sense, so DEF-260 applies. The 15 ft past the nearest rail is read as the whole body's ground distance from the crossing outline, the same device used in 557. A road user standing still ahead does not trigger the conflict exception, because the halt behind it is exactly the "insufficient space" the law forbids. Reversal signal: if the law's list goes on to a cause (3) not shown in this batch's text, the purpose narrowing needs to be widened to cover it.

**NRS_484B_603_1_o1 — duty to decrease speed despite a lawful speed.** Decision: a surrogate standard node. Its circumstances are near or in an intersection, curvature, a crest within reach, a narrow lane, a pedestrian or traffic member ahead or approaching, and weather or surface or darkness. The duty is speed at or below every bound those circumstances set: a stopping sight distance against the sight limit, a stopping distance against the gap ahead, a side-friction curve bound, and a lane-keeping margin. "lower than the prescribed limits" is a no-effect residue. Three readings, all placed on the standard span: curvature is read at the vehicle's position only, "may exist" hazards are read only through road users present, and "other highway conditions" are read only through surface, light and visibility. Reason: this is a speed standard with no number in it. Engineering conventions give each circumstance a bound, and I wrote my own operationalization rather than composing NRS_484B_600_1a so that the crest and intersection factors this law adds are covered. Reversal signal: if traces show compliant drivers flagged at curves they had already slowed for, the position-only curvature reading is too late, and a look-ahead curvature atom is needed.

**NRS_484B_603_1_o2 — speed must be decreased as necessary to avoid collision.** Decision: a separate node for the second obligation span. It applies when a person, vehicle or conveyance (traffic and vehicle aggregates) on or entering a highway is in the path ahead or approaching. The duty has two parts: the stopping distance must be within the gap to anyone ahead, and every serious conflict must be answered by braking beyond `p.conflict_response_deceleration` or by a halt. "legal requirements and ... due care" is read only through that collision-avoidance bound. The blind witness masks `rel.surface_gap` together with `kin.extent`, so Core cannot recompute the gap. Reason: the clause names its own objects and purpose, so it stands apart from o1's circumstance list. Reversal signal: if a full-braking answer to a conflict is judged a violation only because the gap rule fails, the two prongs should be made alternatives.

**NRS_484D_220_1 — headlamps lit at the times in NRS 484D.100, except when parked.** Decision: a node on the motor-vehicle aggregate. It borrows NRS 484D.100(1)'s three times as a definition reference with a stated `why`. The times are darkness, visibility below `p.lamps_required_discernment_distance`, and a governing lamps_on sign. The obligation is a headlamp state of low_beam or high_beam. "except when the vehicle is parked" is a `lifts_duty` exception read as `drv.motion.standing`, following the NRS_484D_165_4 precedent. Reason: the 1,000 ft figure is in the borrowed law, not in this one, so it stays a parameter here. Only the qualifiers are borrowed; 484D.100's own lamps duty does not need to be met for this node. Reversal signal: a vehicle halted at a red light with its doors closed reads as "parked" and is excused. If that excusal shows up in traces as a hole, "parked" needs a reading separate from standing.

**NRS_486_251_1 — motorcycles and mopeds display lighted lamps at night and in poor visibility.** Decision: a node on the motorcycle and moped aggregates. It applies while the vehicle is moving on a highway, in darkness or with visibility below the literal 1,000 ft. The obligation is the headlamp lit and the position lamps lit. "operated" is read as moving (agency narrowing). "lamps and illuminating devices" is read through headlamp plus position or tail lamps. Reason: the law states its own times and figure, and they map to `env.darkness` and `env.visibility` as in NRS_484D_100_1. Reversal signal: if a motorcycle halted in traffic at night is meant to be covered, "operated" needs a reading that includes halts in a lane.

## For the operator

- All eight nodes accept with the validator. In the first run, the purposes used camelCase names, five condition, exception or definitional spans carried narrowings (now moved or removed), the NRS_484D_220_1 definition reference had no `why`, and the 603_1_o2 blind mask could be recomputed. The second run asked for the halt/drive/creep and purpose-pair witnesses on 503 and 557, which are now in place.
- New assumption to register: `asm.passenger_loading_zone_hours_in_effect` (NRS_484B_503).
- Where "traffic" appears in 503, 557 and 560 and the traffic aggregate is not admitted, conflict exceptions are written over any other road user.
- NRS_484B_603_1_o1 does not compose NRS_484B_600_1a. If a shared basic-speed operationalization is preferred across the corpus, this is the node to fold in.
