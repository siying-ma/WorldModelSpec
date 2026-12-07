# Plan — batch 07 (iteration 001)

Eight law lines, ten nodes, one new concept (`drv.motion.circulates_clockwise_about`). No gaps and no law-local aggregates. The validator accepts every node and the concept.

## Concept

**`drv.motion.circulates_clockwise_about`** (new, formula, args `u:track`, `r:region`, param `speed_tolerance`). This concept says whether a road user's velocity has a clockwise component about a region's reference point. It is computed from a cross product, with no division, so it obeys the restriction on `Term.div`. The roundabout needs it because no catalogued concept gives a sense of rotation about a place. `kin.yaw_rate` cannot give it either, because a vehicle that enters correctly turns right first. The concept takes the region as a formal argument. It does not find a region itself, so the caller passes in the roundabout that the words single out.
*Reversal signal:* a reviewer finds that `st.region_geometry`'s reference point for a roundabout cannot be read as its centre. In that case, file an `atom` gap for the roundabout's central-island centre.

## Nodes

**`LVMC_11_43_010_A`.** The words "within a roundabout" are read as `rel.occupies` on an `st.roundabout` region. Travel "in a counterclockwise direction" is violated when the vehicle's velocity turns clockwise about that roundabout by more than `p.halt_speed_tolerance`. Purely radial motion (entering or leaving) is not judged as wrong-way. This is disclosed as a narrowing on the obligation span. The roundabout's reference point is read as the centre of its circulatory roadway, as DEF-LVMC-11-02-040 supports ("used by vehicles to travel counterclockwise around a central island").
*Reversal:* a witness in which the region's reference point is away from the island makes correct circulation read as clockwise.

**`LVMC_11_43_010_B_o1` / `_o2`.** The line holds two verbs, "shall yield … to vehicles already in the roundabout" and "wait for a gap in traffic before entering", so it becomes two nodes, each segmenting the whole line.
- Both are judged at the subject's entry (`drv.position.enters_region`, reused). The yield is to whoever is in conflict at that moment.
- o1's parties are the vehicle aggregate, limited to road users that occupy `r` and are not entering it at the same observation (that is, "already" in the roundabout).
- o2's parties are the whole admitted traffic aggregate, wherever it is.
- The right-of-way standard (o1) and the "gap" standard (o2) are both operationalized with `prim.closest_approach_within` and `prim.closest_approach_distance`, using `p.yield_critical_gap` and `p.conflict_clearance`.
- "Wait" is read as requiring no halt of its own.

*Reversal:* the operator reads the two clauses as one duty. The o2 node would then be withdrawn and o1 widened to the traffic aggregate.

**`LVMC_11_43_010_C1` / `C2`.** "who intends to exit" is about the subject, so it is the declared intention `int.exit` at the roundabout. That place is cut into its own span ("a roundabout") and anchored there. The intention is read only in the past, between the latest entry and the exit.
- The turn is recognized at the exit (`drv.position.leaves_region`) from the net heading change since entry (`drv.motion.heading_change_since_entry`, step `p.heading_since_step_carla_scene_graph`).
- A left turn is a change of at least `p.turn_heading_min` to the left. A U-turn (DEF-NRS-484B-077) turns further still, so it falls inside the left-turn bound. A right turn is a change of at least that amount to the right.
- "Use the left/right lane" means: at every observation from the latest entry to the exit, every lane the footprint overlaps has ordinal 1 (C1), or ordinal equal to the lane count (C2), read from `st.lane_adjacency`.
- The obligation is no act concept, so no `occasion` is declared. The event, recognition point and history bound (the latest entry, never earlier) are stated in the obligation, as rule 4d requires.

*Reversal:* if sources never declare `int.exit`, the verdicts are always unknown. The operator may then accept a `scope: none` residue on the words, because every observed exit was intended.

**`LVMC_11_46_030_o1` / `_o2`.** The line holds two obligations: "fail to stop" (o1) and "unlawful to proceed" (o2).
- **The crossing.** The "school pedestrian lane" is an `st.crosswalk` on the same highway as the subject's carrier. Its "school" status is read from a `school_crossing` zone sign governing that carrier (an `observable_reading` of category status).
- **The warning.** The device or person "stationed" at the crossing is read as one governing the carrier the crossing lies across (`dev.governs`). The warning is an active `dev.crossing_warning_signal`, or a `dev.human_direction` showing stop. These readings are disclosed in the justifications. The validator does not allow a narrowing on a condition span.
- **The distance.** "Not less than fifty feet from the nearest side" is `prim.region_gap_along` along the carrier (the literal 50 ft), with `prim.region_offset_along` ≥ 0 meaning the vehicle is not past the crossing.
- **o1.** The vehicle is violated when it crosses into the fifty-foot zone while the warning is given, unless it halted outside the zone since the current warning began (a `since` bounded by the warning, never by the recording).
- **o2.** The vehicle must be at rest while it is in the zone and the warning stands. The warning ends when the device stops or is removed, or when a person shows proceed or leaves, all read through the same atoms as a `lifts_duty` exception. o2 declares the `requires` case `within_warned_crossing_zone` with its three stop witnesses.
- Both nodes declare the `device_instruction` purpose and its witness pair.
- "stop" here is a stop that is required, so DEF-NRS-484A-255 applies (the definition `drv.motion.at_rest` quotes).
- The word "pedestrian" in "school pedestrian lane" names the crossing, not a road user the duty turns on, so the pedestrian aggregate is not claimed.

*Reversal:* a labelled recording of a school crossing with no `school_crossing` sign would show the status reading too narrow.

**`LVMC_11_48_050`.** The subject is the vehicle aggregate with `ru.unladen_mass` above the literal 8000 lb. The validator accepted the unit `lb`.
- "operated or moved" requires the vehicle to be at rest. This gives the `requires` case `heavy_vehicle_on_residence_street_at_night` and its three stop witnesses.
- "street" was re-cut. "upon any" carries `rel.occupies` and `st.highway`. "street" carries the existing `asm.within_city_limits` for the definition's city-limits part, because the validator forbids two carriers on one span.
- The residence district and the hours are new assumptions: `asm.in_residence_district` and `asm.between_seven_pm_and_six_am`. A clock condition is an assumption under termination rule 5.
- "(other than a truck route)" is a `truck_route` regulatory sign governing a travel region the vehicle occupies (status reading).
- The Department's special permit, including the conditions it imposes, is the declared fact `fact.special_movement_permit` (kind `permit`). Both exceptions are `lifts_duty`.
- "truck" in "truck route" is a place name, so the truck aggregate is not claimed.

**`LVMC_11_48_060`.** The passive "shall not be used" names no user. It is read as use by trucks (the admitted aggregate DEF-NRS-484A-305::truck), the vehicles truck routes serve. This is disclosed with an agency reading.
- **Event:** arrival on a truck-route travel region `t2` after a stretch with no truck-route region, which began on region `t1` on another highway. "Another" means a different highway; this is in the justification.
- **Violation:** the stretch included a non-intersection travel region that no `truck_route` sign governs. A direct transfer through the junction of the two routes is no use of a third street.
- **Exception:** "pick-up, delivery or essential use … required enroute" is the declared fact `fact.call_due_enroute` (kind `assignment`), declared at some observation of the stretch.
- **History:** bounded by the departure from `t1`. A departure before the recording leaves the rule unengaged.

*Reversal:* if the operator reads the section as binding every vehicle, the subject becomes `DEF-NRS-484A-320::vehicle`.

**`LVMC_11_52_030_A`.** This is one node.
- **Item (1) is a residue.** Its "indicates no parking" restates, for red paint alone, part of the (A) prohibition, so it is carried as a `scope: none` residue. "Whether or not attended / engine running" and the item-(4) signage clause are also `scope: none` residues.
- **The three defined words combined.** Stopping (DEF-260), standing (DEF-250) and parking (DEF-155) are each a halting, and together they forbid every halt. The exceptions the definitions carry spare only a halt that is both:
  - an excepted stopping: necessary to avoid conflict, or in compliance with an officer or device; and
  - no standing: passengers being received or discharged, observed as a door open (`drv.motion.standing` false).
  
  The stopping exceptions are carried in full. Conflict is read through `prim.closest_approach_*` with `p.conflict_horizon` and `p.conflict_clearance` against any road user. Compliance is read from the named instruction sources as atoms (an officer showing stop, a red or flashing-red head, or a stop sign governing a region the vehicle occupies). An earlier draft used a `required_by` rule set on the obligation span, but the validator forbids two carriers on one span.
- **Items (2) and (3).** The signage limiting parking is the same red `st.curb_zone` with kind `tour_bus_loading` or `bus_stop`. The vehicles are the admitted tour bus, shuttle bus, limo and RTC bus aggregates. The limit is the literal thirty minutes since the vehicle came to rest. The passenger purpose is a door opened during the halt (purpose reading).
- **Item (4).** Armored car (`ru.official_vehicle` kind `armored_car`) and `ru.emergency_vehicle`, with `fact.business_call_at_region` (kind `duty`).
- **Item (5).** The words relate the drop box to the curb, two regions that no relation atom connects. They are read instead through the vehicle on the red zone with an `st.obstruction` of kind `mail_drop_box` within the new `p.mail_drop_box_reach` of its body. The "period necessary to expeditiously deposit mail" is operationalized as the time at rest, bounded by the new `p.mail_deposit_stop_time`.
- **Purpose:** `standing_or_parking`, with its witness pair.
- "stop" in (5) is a halting the item permits, so DEF-NRS-484A-260 applies.
- "road surface" names the pavement edge recorded as a red curb zone, not the "road" legal region (DEF-NRS-484A-215, outside city limits).

*Reversal:* a reviewer may require (1) to be a node of its own. It would then become `_o2`, a duty of no parking with the same exceptions.

## Mapping-index reuse

"The operator of a vehicle" is mapped like "The driver of a vehicle", to the vehicle aggregate with an agency reading. The "shall yield …" spans reuse `drv.position.enters_region`, as the index does. No different mapping was needed.

## For the operator

- **New parameters to review:**
  - `p.mail_drop_box_reach` and `p.mail_deposit_stop_time`, both for LVMC-11-52-030-A item (5). Their values are in `param_proposals`.
  - These earlier-batch parameters are re-proposed unchanged: `p.halt_speed_tolerance`, `p.yield_critical_gap`, `p.conflict_clearance`, `p.conflict_horizon` and `p.turn_heading_min`.
- **New assumptions:** `asm.in_residence_district` and `asm.between_seven_pm_and_six_am`.
- **New declared facts:** `fact.special_movement_permit`, `fact.call_due_enroute` and `fact.business_call_at_region`.
- **New declared intention:** `int.exit`.
- **Readings the operator may wish to confirm:**
  - The roundabout's reference point is read as its centre (LVMC-11-43-010-A).
  - "School" is read from the `school_crossing` zone sign, and "stationed" from `dev.governs` of the carrier (LVMC-11-46-030).
  - Trucks are read as the users LVMC-11-48-060 governs.
  - The stopping, standing and parking prohibitions are read together and forbid every halt except one that is both an excepted stopping and a passenger halt (LVMC-11-52-030-A).
