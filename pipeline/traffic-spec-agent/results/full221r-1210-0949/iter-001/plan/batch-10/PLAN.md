# Plan — batch-10

Eight stopping, standing and parking prohibitions. All of them share one reading of "stop": the word is used in a prohibition, so DEF-NRS-484A-260 governs it, and that definition's exceptions travel with the word:

- avoiding conflict with other traffic: a road user in the path ahead within the queue standstill gap, or a closest approach inside the conflict horizon and clearance;
- a police officer's stop direction;
- a stop sign or a red or flashing-red signal at the entrance to an intersection.

"Stand" and "park" are halts that "stop" already covers. Every node therefore keys on `drv.motion.at_rest`. No new concept, gap or `requires` case is planned. There are no law-local aggregates, so `aggregates.jsonl` is empty.

**NRS_484B_450_1o: no stopping, standing or parking where devices prohibit it.**
- Decision: the three acts are read distributively against the device that prohibits each:
  - a no_stopping sign or curb zone forbids being at rest;
  - a no_standing sign forbids `drv.motion.standing`;
  - a no_parking sign or curb zone forbids a halt not engaged in loading. Loading means a door open now or within the loading dwell ahead, in a halt no longer than that dwell.
- The four exceptions are conflict avoidance (with the admitted traffic aggregate), compliance with law (`required_by halt`), a police direction, and a device directing a stop.
- Reason: the device names the act it forbids, and the definitions of standing and parking separate those acts through door state and dwell.
- Reversal signal: traces where a door is open at a no_parking curb for long stretches and reviewers read that as parking. Shorten the dwell or drop the look-ahead.

**NRS_484B_457_1: curb parking within the stated distance.**
- Decision: the duty applies to an unexcepted halt on a highway with a road edge on it. The vehicle complies in any of three ways:
  - the right-side body is within the literal distance of a road edge on its right, with the heading parallel to the carriers it occupies (`p.curb_parallel_heading_tolerance`);
  - under the declared left-curb ordinance assumption, the same on its left on a one-way roadway;
  - it stands in an angle-marked or angle-sign-governed parking space.
- Halts excepted by DEF-260 (a queue, for example) are not_applicable.
- The Department of Transportation proviso is read as presumed from the lawful presence of the markings or sign (status).
- Reason: the wheels are read as the body side, and the curb as `st.road_edge`.
- Reversal signal: many violations from vehicles stopped in a travel lane on purpose, such as double-parked delivery vehicles. That would argue for limiting the node to parking only.

**NRS_484B_460: angle parking at the indicated angle.**
- Decision: the duty applies where the vehicle occupies a parking space on the highway that is angle-marked, or governed by an angle_parking sign whose conditions hold. An unexcepted halt there must have its heading along the space's marked axis (`p.stall_axis_heading_tolerance`, proposed).
- Where only a sign states the angle and the space has no angle marking, the result is unknown. The formula language cannot compare a heading with a legend angle.
- Reason: the marking's axis is the only observable carrier of "the angle indicated".
- Reversal signal: many unknowns on sign-only angle parking. That would call for a concept or primitive that compares a heading with a legend angle.

**NRS_484B_477_1a: alleys in business districts.**
- Decision: the node applies when the vehicle is in an alley, the business-district assumption is declared, and the new `asm.local_alley_ordinance` is not declared (lifts_duty).
- An unexcepted halt violates, unless it is expeditious goods loading. That means a door open now or within the loading dwell, in a halt no longer than `p.commercial_loading_dwell_time` (the "expeditious" operationalization).
- Reason: the door is the observable conduct of loading; goods cannot be told from passengers.
- Reversal signal: reviewers judging long door-open halts in alleys as expeditious, or short closed-door halts as loading. The dwell or the door reading would then need revisiting.

**NRS_484B_477_1b: other alleys, less than the stated width left free.**
- Decision: the node applies in an alley outside a business district (assumption negated), with no ordinance declared. On each side, a road edge or a halted road user abreast leaves less than the literal width. An unexcepted halt there violates.
- Reason: the width "available" is the wider of the two passages beside the vehicle, and "under such conditions" brings in the other halted road users.
- Reversal signal: alleys whose edges are mapped as several fragmented road edges and give spurious narrowness. The node would then need the alley's own boundary instead.

**NRS_484B_477_2: blocking an entrance to abutting property from an alley.**
- Decision: the node applies when the vehicle in an alley overlaps a driveway or alley entrance of kind driveway, private_road or property. An unexcepted halt violates.
- Reason: standing on the place where the entrance meets the alley is what blocks it.
- Reversal signal: vehicles that obstruct an entrance without overlapping its mapped point, for example where the entrance is mapped narrower than its apron. That would argue for a clearance parameter around the entrance.

**NRS_484B_500: hazardous or congested places designated by devices.**
- Decision: the node applies when the vehicle occupies a travel region governed by a beginning hazardous_place zone sign whose conditions hold. An unexcepted halt violates.
- That the place is hazardous or congested, and that the device is official, are both read from the sign's presence (status).
- Reason: the sign is the designation.
- Reversal signal: congested-place devices that the ontology codes as some other sign kind and that this node misses. Extend the sign kinds accepted.

**NRS_484B_503: passenger curb loading zones.**
- Decision: the node applies when the vehicle overlaps a passenger_loading curb zone and the new `asm.passenger_loading_zone_hours_in_effect` is declared. An unexcepted halt violates, unless a door is open now or within the passenger boarding time, in a halt no longer than `p.door_open_passenger_time` (the "expeditious" operationalization).
- "For any purpose or period of time" is an emphasis residue (scope none).
- Reason: as for 477-1a, with passengers in place of goods.
- Reversal signal: ride-hail pick-ups that legitimately wait longer than the boarding time and that reviewers count as compliant.

## For the operator

- **New assumptions** must be declared per trace:
  - `asm.local_alley_ordinance` (477-1a, 477-1b): declare it true only where a local ordinance governs alley stopping. Declared true, the two alley nodes become not_applicable.
  - `asm.local_ordinance_left_curb_parking` (457-1).
  - `asm.passenger_loading_zone_hours_in_effect` (503): undeclared, the node is unknown in passenger zones.
  - The 477 nodes also reuse `asm.in_business_district`.
- **New parameter:** `p.stall_axis_heading_tolerance` (ratio, the cosine of the residual yaw of a vehicle pulled into a marked stall) is proposed for 460 and needs confirmation.
- **Shared reading:** all eight nodes read the DEF-NRS-484A-260 exceptions as covering the whole prohibited halt, standing and parking included. In the five laws without an admitted traffic aggregate, "other traffic" is read as any other road user.
- **460 blind scenario:** at the validator's direction it masks `rel.bearing` and `rel.surface_gap` beside `kin.heading`.
- **Known limitation:** angle parking indicated only by a sign's legend angle is unknown (460) until the language can compare a heading with a stated angle.
