# Plan — batch 03 (iteration 1)

No new concepts are proposed. Every node uses `drv.motion.at_rest` from this iteration's earlier batches, plus atoms and primitives. `aggregates.jsonl` is empty because none of these laws defines its own class of road users.

The span "No person" keeps the index mapping `ru.subject`, read through the vehicle with an `agency` reading. The phrases "ride or drive", "be driven" and "operate" are read through the vehicle's motion (not `drv.motion.at_rest`). This follows the reading that `LVMC_11_22_040_o1` and `LVMC_11_22_020` gave "drive".

## LVMC_11_22_070 — safety zone
**Decision:** The rule applies to a vehicle whose footprint overlaps a `st.safety_zone`. The duty is that the vehicle be at rest. It declares the `requires halt` case `within_safety_zone`, with the halt/drive/creep witnesses.

**Reason:** "at any time" leaves no exception. "driven through or within" means motion while the footprint is on the zone. The zone's official, plainly marked status is presumed from the mapped zone (`status`).

**Reversal signal:** a gate finding that a vehicle at rest that has entered a zone should count as violated (it was driven in). In that case the at-rest branch would read the entry instead.

## LVMC_11_22_090_o1 — opening a door on the traffic side
**Decision:** The rule fires when a door on the `traffic` side changes to open (`sig.door_open`) on a motor vehicle. "reasonably safe" means that no moving member of the traffic aggregate has a closest approach within `p.door_opening_horizon` that comes below `p.door_opening_clearance`.

**Reason:** "moving traffic" provides the class (`DEF-NRS-484A-285::traffic`) and the motion (not at rest) of the road users the bound reads. "unless and until" is judged at the moment the door opens. This is not a surrogate, because the concrete act is opening the door.

**Reversal signal:** labelled dooring cases where the conflict comes from a road user at rest, or from a door already open when the cyclist arrives.

## LVMC_11_22_090_o2 — leaving a door open
**Decision:** The rule is violated when a traffic-side door has been open throughout a window of `p.door_open_passenger_time` (`holdsFor` over time).

**Reason:** Whether passengers are loading cannot be observed (`purpose` reading). Necessity is bounded by the time a passenger needs to board or alight. "available to moving traffic" describes the side (the attribute `traffic`). It does not require traffic to be present.

**Reversal signal:** the validator or gate asking for the traffic aggregate on span s10, or labels that scale the time with the occupant count.

## LVMC_11_22_100 — new pavement or closed street
**Decision:** The rule applies to a vehicle on a travel region governed by a `dev.temporary_traffic_control` (barrier or temporary sign), a `dev.human_direction` showing `stop`, or a `closed_to_traffic` regulatory sign. The duty is to be at rest. The employees' exception is the new declared fact `fact.paving_or_repair_work_on_region` (duty, user_region), which lifts the duty.

**Reason:** This follows the ontology's reading of a road-surface state marked by a barrier or warning (`status`): "newly laid or repaired" is never assumed without the device. "at or near" is read through `dev.governs`, never through distance.

The node declares the purpose `device_instruction` and the halt case `on_marked_pavement`.

**Reversal signal:** traces where cones channelize traffic through a work area that remains open. In those traces, `dev.governs` on the open lanes would make driving there a violation, and the device would need narrowing to a closure.

## LVMC_11_22_120_B — nonmotorized street closures (gap)
**Decision:** The rule would be: a road user of a class the sign restricts does not occupy a roadway governed by the sign while its conditions hold (`device_instruction`). The node carries two `atom` gaps:
- **a3:** no class or sign code denotes a "motor-driven cycle" (`ru.moped` covers only one kind of motor-driven cycle).
- **a4:** "other nonmotorized traffic" needs to know whether a road user is motor-propelled. `ru.pedestrian` joins persons afoot with persons in motorized wheelchairs, and the traffic aggregate admits both kinds.

The (A) words are handled as follows:
- **Designation:** read through the posted sign (`status`).
- **"streets":** `asm.within_city_limits`.
- **The engineer's duty to erect signs:** a `none` residue.

**Reversal signal:** an ontology row giving the road-user classes of `nonmotorized_prohibited`, or the two proposed atoms.

## LVMC_11_27_010_A — motorized vehicles on trails
**Decision:** The rule applies to a vehicle (aggregate, minus `ru.trailer` for "motorized") on a travel region governed by both a `dev.zone_sign` of kind `trail` (condition 1, `status`) and a `motor_vehicles_prohibited` regulatory sign (condition 3). The trace must also declare the new assumption `asm.trails_dedicated_to_city` (condition 2: dedication of land is a legal region class that no feature shows). The duty is to be at rest.

The (B) exceptions all lift the duty:
- `ru.emergency_vehicle`
- the new fact `fact.maintenance_work_on_region`
- `ru.pedestrian`, for the motorized wheelchair or mobility device

"Except as otherwise provided in Subsection (B)" is part of the obligation span. Its content is carried by the (B) spans, which are part of this line, not another rule.

**Reversal signal:** a gate finding that the trail zone sign should not be required where only the prohibition sign is posted. That would move condition 1 to an assumption.

## LVMC_11_28_060_o1 — equipment (gap)
**Decision:** The rule is "no vehicle equipped with a siren, whistle or bell". It cannot be expressed, because `sig.siren` records only a sound and nothing records fitted equipment. The node carries the `atom` gap `ru.warning_device_fitted` on s2, s5, s7 (commercial-vehicle theft alarm) and s9 (the emergency vehicle's siren audible from the literal 500 ft).

**Reversal signal:** an equipment atom is admitted.

## LVMC_11_28_060_o2 — use of a siren, whistle or bell
**Decision:** `sig.siren` must not sound on a vehicle. The duty is lifted for an authorized emergency vehicle that is answering an emergency call (`fact.emergency_call_response`, kind emergency) or in immediate pursuit (`fact.pursuit_of_violator`, kind duty).

**Reason:** "except as otherwise permitted in this Section" points to permissions stated in this same line. They are carried on their own spans, and the phrase itself is a `none` residue. No composition is used.

The commercial vehicle's theft-alarm permission covers equipment only, and that device "cannot be used by the driver", so it permits no use (sibling here). If a source records a theft alarm's sound as `sig.siren`, this rule judges it as a use.

**Reversal signal:** labelled theft-alarm soundings.

## LVMC_11_28_060_o3 — emergency vehicle's siren outside an emergency
**Decision:** An authorized emergency vehicle with neither fact true must not sound `sig.siren`. The siren's audibility specification (s9) is omitted under `equipment_specification_of_observed_use`, so this is partial coverage. "such siren" is read as any siren, whistle or bell, because the atom does not tell them apart.

**Reversal signal:** a gate refusal of the abstraction.

## LVMC_11_28_060_o4 — sounding the siren when necessary
**Decision:** The rule applies to an authorized emergency vehicle with either fact true. Where a pedestrian or another vehicle (read as "other drivers" through the vehicles they control) approaches within `p.siren_warning_horizon` to below `p.siren_warning_clearance`, `sig.siren` must sound.

**Reason:** "said latter events" is read as both events (the s13 `none` residue points to s11 and s12). The audibility specification is omitted under the same abstraction. This is not a surrogate, because the act is concrete. One scenario has no other road user and is compliant.

**Reversal signal:** labels requiring the siren without any nearby road user. That would make the standard the whole duty.

## LVMC_11_30_060_A / LVMC_11_30_060_B — pedestrian yields outside a crosswalk / at a grade separation
**Decision:** The rule applies to a pedestrian on a roadway who is either (A) on no `st.crosswalk` (which covers marked crosswalks and unmarked ones at an intersection) or (B) overlapping a `st.pedestrian_grade_separation`. The duty is that the pedestrian is not moving while any vehicle on the same roadway is in conflict with them. Conflict is measured by closest approach within `p.pedestrian_crossing_conflict_horizon` to below `p.pedestrian_crossing_conflict_clearance`, which operationalizes the right-of-way definition's "danger of a crash".

**Reason:** I used new parameters instead of `p.pedestrian_yield_*`, whose catalogued convention describes the vehicle giving way. (C) refers to LVMC 11.30.070, which has no node. Its stated condition ("when pedestrians are prohibited from crossing at certain designated places") is read through a `pedestrians_prohibited` sign governing that roadway (`status`) and lifts the duty. The node declares the halt case `conflict_with_vehicle_on_roadway` with its three witnesses.

**Reversal signal:** LVMC 11.30.070 entering the library. (C) then becomes a composition of that node. A second reversal signal is labels judging a pedestrian who stands still in a vehicle's path as not yielding.

## For the operator
- **Gaps filed:** `ru.motor_driven_cycle`, `ru.motor_propelled` (LVMC-11-22-120-B) and `ru.warning_device_fitted` (LVMC-11-28-060 o1). LVMC-11-28-060 stays blocked until the equipment atom exists, even though o2–o4 validate.
- **Right-of-way in LVMC-11-27-010-A:** the definition that applies (NRS 484A.210) is a right of precedence and cannot denote the strip of land the law means. The plan reads the word as the trail region the signs govern. A posted land-sense definition would settle this.
- **New parameters (provisional values):**
  - `p.door_opening_horizon`, `p.door_opening_clearance`, `p.door_open_passenger_time`
  - `p.siren_warning_horizon`, `p.siren_warning_clearance`
  - `p.pedestrian_crossing_conflict_horizon`, `p.pedestrian_crossing_conflict_clearance`
- **Re-proposed with the earlier value:** `p.halt_speed_tolerance`.
- **New declared ids:**
  - facts: `fact.paving_or_repair_work_on_region`, `fact.maintenance_work_on_region`, `fact.emergency_call_response`, `fact.pursuit_of_violator`
  - assumption: `asm.trails_dedicated_to_city`
- **Code meanings:** the regulatory-sign codes `nonmotorized_prohibited` and `pedestrians_prohibited` have no contract stating which road users they restrict or which crossing they prohibit.
