# Plan — batch 12 (iteration 1)

Eight laws, eight nodes, one new concept (`drv.motion.reversing`). No law-local aggregates (`aggregates.jsonl` is empty), no gaps. All nodes and the concept pass the validator.

## LVMC_11_60_030_A5 — bus not to stand past the designated time
The subject is a bus (`DEF-NRS-484A-030::bus`), and a tour bus (`DEF-LVMC-11-02-150::tour_bus`) is excluded. These are the same mappings the index records for A1. "stand or park" maps to `drv.motion.standing`. That concept carries both definitions' passenger exceptions: a halt with a door open is not standing. The place is either a `bus_stop` curb zone the bus occupies, or a region the source declares an origin or destination point of the bus's route (the reused `fact.route_terminus_at_region`).

"in accordance with Section 11.60.010" is a `definition` reference. The borrowed words are "he may designate the length of time that a bus may stand or park at each", together with that section's "designated by appropriate signs". So the designated period is the duration limit a sign's legend states (`dev_zone_sign_duration_limit`), on a sign governing a travel region the bus occupies at the same time. The period counted is the time since the bus's current standing at that place began.

Reversal signal: a label that counts boarding time with the doors open as part of the period. The rule would then measure from the start of the halt (`drv.motion.at_rest`) instead of from the start of the standing.

## LVMC_11_60_040 — taxicab stands only in a taxicab stand
- **Subject:** a taxicab (`DEF-LVMC-11-02-140::taxicab`).
- **Place:** "upon any" maps to a highway region the taxicab occupies. "street" is cut into its own span and carried by the city-limits assumption `asm.within_city_limits`, as A1 did.
- **Condition:** the taxicab overlaps no `taxicab_stand` curb zone. "so designated" is read from the curb zone's presence.
- **Exception:** the second sentence is a `meets_duty` exception. It is read through a halt with a door open, which is also not standing.
- **Residue:** "in accordance with other stopping or parking regulations" is a scope-`none` residue. Those regulations judge the stop themselves, and the verdict here is the same either way.

Reversal signal: a label that counts a long door-open halt outside a stand as a violation. That would need a bound on "expeditious".

## LVMC_11_60_080 — taxistands: use by others
"stop" is a prohibited stop here, so `DEF-NRS-484A-260` applies: any halt (`drv.motion.at_rest`). Its exceptions are carried with the word:
- **Conflict:** another road user in the vehicle's path ahead, within `p.queue_standstill_gap`.
- **Directions:** a halt directed by a police officer, a red or flashing-red signal, a stop sign, or a railway signal or gate governing the vehicle's region. This follows the A2 and 11_60_020 pattern.

Other parts of the node:
- **Taxistand:** the definition reference to 11.60.050 ("marked by appropriate signs and curb painting") gives a `taxicab_stand` curb zone.
- **Proviso:** an unloading stop is read through an open door. "expeditiously" is bounded by `p.door_open_passenger_time` on the time since the halt began. "does not interfere" is bounded by any taxicab outside the stand that has the halted vehicle in its path ahead within the new parameter `p.taxistand_approach_reach`.
- **Residues (scope `none`):** "for any purpose or period of time" and "subject to the provisions of this Code". I did not use a rule-set `lawful` operator here, because its scope would include this rule itself and the verdict would stay unknown.

Decision: a taxicab subject is excluded. "any such other vehicle" together with "any cab lawfully entitled to occupy such stand" shows that cabs are the stand's lawful occupants (the section's title is "Use by others"). Reversal signal: a label holding that a cab waiting at its own stand violates this section.

## LVMC_11_60_090 — right turn after leaving a stand
The subject is "cab", which has no applicable definition, so it maps to the class atom `ru.taxicab`. "stand" here is a noun naming the place. The table's standing definition (a halting) cannot name a place, so the word is read as the `taxicab_stand` curb zone.

The duty is judged when the cab leaves the first intersection it entered after leaving the stand ("first" is written as a past *since* with no intersection entered in between). It requires `drv.motion.heading_change_since_entry` to be at most minus `p.turn_heading_min`, and applies only where a `right_turn_only` regulatory sign governed its approach carrier or the intersection. "street" is carried by the city assumption.

Reversal signal: a label that requires the turn where the sign stands only at the stand's exit and not on the approach.

## NRS_484A_450_2 — stop at a stop sign
This mirrors LVMC_11_20_040 and is a rule-4c duty: one obligation span, with the halt searched for back from the event. The `obligation` field spells out:
- the order of places: crosswalk first, then a pavement stop line, then the carrier's entrance end;
- the events: entering the crosswalk, or entering the intersection;
- the bound of the backward search, the unknown cases, and the case of several carriers.

"the point nearest the intersecting highway where the driver has a view …" is read as the carrier's entrance end. The view there is not measured; this is disclosed as a narrowing. A `history_boundary` scenario is planned, and the purpose is `device_instruction`.

Reversal signal: a label that faults a halt at the edge because the view there was blocked. That would need `st.sight_along_way` with a bound.

## NRS_484A_450_3 — stop at a yield sign when safety requires
This is the same structure on a yield-sign approach. "if required for safety to stop" is operationalized through the traffic-conflict technique: some road user in the intersection, on another approach, or in the near crosswalk would come within `p.conflict_clearance` of the vehicle inside `p.conflict_horizon`, at some observation of the approach. If no conflict ever arises, the duty does not arise (not applicable).

Reversal signal: a label requiring a stop for a pedestrian on the far side of the intersection.

## NRS_484B_110 — no driving through a safety zone
This is identical in structure to LVMC_11_22_070: the vehicle must be at rest while its footprint overlaps a safety zone. It declares a `requires` halt case (`within_safety_zone`) with its halt, drive and creep witnesses.

## NRS_484B_113_2 — no backing into an intersection, over a crosswalk, or around a corner
The obligation is "Shall not back", carried by the new concept `drv.motion.reversing`: the velocity component along the heading is negative, beyond the speed resolution. Backing is read from kinematics, never from the gear. The places are condition spans:
- entry into an intersection while reversing;
- reversing while the footprint overlaps a crosswalk;
- within a city ("street", by assumption), reversing while turning on an intersection, with |yaw rate| above the new resolution parameter `p.yaw_rate_resolution`.

Reversal signal: a label that faults backing round a curb corner outside the intersection polygon.

## Concept defects
None found.

## For the operator
- **New parameters (provisional values):** `p.taxistand_approach_reach` (12 m) and `p.yaw_rate_resolution` (1 deg/s).
- **LVMC_11_60_080:** taxicabs are excluded from the subject by reading "such other vehicle" and "lawfully entitled". The proviso's unloading is read through an open door, so a door-open *loading* halt within the time bound is excused as well.
- **NRS_484A_450_2 and NRS_484A_450_3:** "where the driver has a view of approaching traffic" is not measured. The third stopping place is the carrier's entrance end.
- **LVMC_11_60_030_A5:** a sign whose legend states no duration reads unknown. Under the measure's contract, "no duration" cannot be told from "legend not read".
