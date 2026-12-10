# Plan — batch 04 (iteration 001)

Eight law lines, ten nodes. No new concepts and no law-local aggregates (`aggregates.jsonl` is empty). The validator accepts all ten nodes. `LVMC_11_52_130_A9` has an atom gap, so it will not be coded until a later record carries that span without the gap.

## LVMC_11_52_130_A9 — fire station (gap)

**Decision.** The node follows the A-list siblings planned in earlier batches (A1–A16):
- **Subject and act.** `(A) No person` maps to `ru.subject`. `shall stop, stand or park` maps to `drv.motion.at_rest`.
- **Exceptions.** Conflict with other traffic maps to `in_path_ahead` and closest approach with the traffic aggregate. `in compliance with law` is `required_by` halt. A police officer's direction and the halting devices map to the same atoms as the earlier A11 node.
- **Places.**
  - Within twenty feet: the body-to-region distance to `st.fire_station_entrance`.
  - The opposite side: across the centre line from the entrance, on the highway where the entrance lies (`prim.region_lateral_offset` of the centre line and of the entrance).
  - "Within seventy-five feet of such station": an **atom gap** (`st.fire_station`). The ontology carries only a station's driveway entrance. Measuring from the entrance would narrow where the duty applies, which is not allowed on a condition span.

**Reversal signal.** An ontology revision that adds a region for the station's premises, or an operator reading that a station is measured from its entrance. Either one lets a later record carry a11 without the gap.

## LVMC_11_52_305_A — commercial vehicles, trailers, combinations

**Decision.**
- **Obligation.** `drv.motion.standing`. Parking and storing are both kinds of standing.
- **Subject.** The commercial vehicle and trailer aggregates, plus `ru.vehicle_combination`. A trailer tracked on its own uses the trailer aggregate. A combination tracked as one body uses the combination class (the validator required the trailer aggregate to be claimed on that span too).
- **Size.** The length and weight qualifier is read as applying to all three road users (series qualifier). Length is `kin.extent`, compared with 24 ft. Unladen weight is `ru.unladen_mass`, compared with 8000 lb.
- **Places.** "Street" uses `asm.within_city_limits`. The residence district uses `asm.in_residence_district`, which also carries the law's own definition sentence. "Public school or public park" uses a new assumption, `asm.adjacent_to_public_school_or_park`.
- **Exceptions.**
  - "As permitted by posted sign" is a `parking_permitted` regulatory sign whose conditions hold for the vehicle.
  - B(1) is read as at rest with a door open. "Expeditiously" is operationalized by `p.commercial_loading_dwell_time`.
  - B(2) uses a new declared fact, `fact.essential_work_nearby`.
  - "Except as otherwise provided in this Section" is a residue: subsection (B) is carried in this line, and no other subsection is in the corpus.

**Reversal signal.** A ruling that "having …" qualifies only the combination (drop the size condition for commercial vehicles and trailers). Or an operator statement that school or park adjacency is a map-record fact about a region rather than an assumption.

## LVMC_11_60_030_A2 — bus loading stops

**Decision.**
- **Subject.** A bus (aggregate) that is not a tour bus.
- **Act.** A prohibited "stop" (DEF-NRS-484A-260): at rest, and carrying that definition's exceptions whole (conflict with other traffic; directions of an officer or device).
- **Purpose of loading.** Read through `sig.door_open`, as the mapping index does for A4.
- **Exceptions.**
  - Bus stop, bus stand and passenger loading zone: a `st.curb_zone` the bus overlaps. The signed designation is borrowed from DEF-LVMC-11-60-010 as a `definition` reference.
  - The route terminus: the existing `fact.route_terminus_at_region`.
  - The emergency: `fact.emergency_at_hand`.
- **"Traffic".** The definition's "other traffic" is read over every road user of the scene other than the bus, because the run admits no traffic aggregate for this law.

**Reversal signal.** The traffic aggregate being admitted for this law (then claim it in place of "every road user").

## LVMC_11_60_090 — cab right turn after leaving a stand

**Decision.**
- **Cab.** `ru.taxicab`, which cites both taxicab definitions; no aggregate is admitted for this law.
- **Stand.** The word here is the noun: a `st.curb_zone` of kind `taxicab_stand`, not the act DEF-NRS-484A-250 defines.
- **Posted sign.** Read as a `right_turn_only` regulatory sign that applies to the cab and governs the region it occupies as it leaves the stand.
- **First intersection.** The intersection whose entry is the only rise of intersection occupancy since the cab left the stand.
- **Right turn.** At the observation the cab leaves that intersection, its `heading_change_since_entry` is at most minus `p.turn_heading_min`. This is the same mapping the index uses for "to turn right".

**Reversal signal.** A source that records a dedicated sign code for stand exit notices, or one that places the sign at the intersection rather than at the stand.

## NRS_484A_450_2 and NRS_484A_450_3 — stop sign and yield sign stopping points

**Decision.**
- **Approach duties (rule 4c).** Each node carries one obligation span holding its three alternative places, in the order its words give: crosswalk, then pavement stop line, then the carrier's entrance end. Atoms follow the earlier plan for LVMC_11_20_040. The full search bound is written in `obligation`, and each node has a `history_boundary` scenario.
- **The view clause.** "The point nearest the intersecting highway where the driver has a view" is a disclosed reading: it is taken as the entrance end, because a view does not shrink as the vehicle nears the highway.
- **Yield-sign safety condition.** "If required for safety to stop" (450-3) is operationalized by the conflict test (`p.conflict_horizon`, `p.conflict_clearance`) against traffic-aggregate road users at any observation of the approach. The test is read across the whole approach so that a vehicle that stopped, waited and then entered is still judged.

**Reversal signal.** A labelled recording where the nearest point with a view lies upstream of the entrance end (non-monotone sight). That would require reading `st.sight_along_way` with a sight-distance parameter.

## NRS_484B_227_1_o1 and _o2 — divided highway

**Decision.** The line has two duties:
- **o1 (right-hand roadway).** The vehicle must not move against the designated direction of the lane it occupies (or of the roadway, where it occupies no lane) on a highway where a median lies. This reuses the `moves_against_carrier` mapping.
- **o2 (no crossing).** Moving while the footprint overlaps a median with no opening and no intersection. It declares a `requires` halt case.
- **The turns in o2.** The left, semicircular and U-turns are read through the crossing of the dividing section they make. This is a disclosed reading.
- **The exception.** It is read for both nodes: an opening or crossover is the median's `opening` attribute, plus any intersection.

**Reversal signal.** A ruling that the exception does not reach o1 (make it `sibling` there). Or a labelled U-turn made inside one roadway that o1 fails to flag; that would argue for `drv.motion.turns_to_opposite_direction` with a declared occasion.

## NRS_484B_250_4_o1 and _o2 — inoperative signal

**o1 decision.** The stop, using the places in this law's own order: stop line, then crosswalk, then entrance end.
- **Signal condition.** At the entry, some uncovered head governs the approach or the intersection, and every uncovered governing head is `dev.inoperative`.
- **"As if a stop sign".** Read as the stop and yield the sentence then states (a disclosed reading).

**o2 decision.** The yield at entry, to two groups:
- vehicles within the intersection that are in conflict with the subject;
- vehicles at rest on another approach since before the subject's halt began.

"Proceed cautiously" is operationalized as no conflict with any road user while in the intersection. "After making such a stop" refers to the stop the o1 words define (g7); the o2 condition element restates that stop with its full place. That place is not reduced to "a halt somewhere".

**Reversal signal.** A labelled case where a vehicle that never stopped is held to the yield. That would make "After making such a stop" order words rather than a condition.

## Mapping index reuse

- "upon any" reuses "on any" → `rel.occupies`, `st.highway`.
- "street" is carried by `asm.within_city_limits`, as LVMC_11_60_030_A1 does.
- The no-stopping exception atoms are those of LVMC_11_52_130_A11.

The only departure is LVMC_11_60_030_A2's "traffic", for the reason given above.

## For the operator

- **Gap.** `st.fire_station` (place) blocks LVMC-11-52-130-A9.
- **New assumption.** `asm.adjacent_to_public_school_or_park`.
- **New fact.** `fact.essential_work_nearby` (kind `duty`, subject `user`).
- **Literal unit.** The literal "eight thousand pounds" uses unit `lb`, which is not in the planner's unit list; the validator accepted it.
- **Combinations in LVMC_11_52_305_A.** For a combination tracked as one body, the drawn unit's exclusion from the LVMC trailer definition (recreational vehicles, commercial vehicles) is not observable. The combination class carries the words.
- **Concept defects.** None found.
