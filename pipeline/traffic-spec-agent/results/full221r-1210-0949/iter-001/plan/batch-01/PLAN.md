# Plan — batch 01 (iteration 001)

Eight laws give ten nodes. None needs a new concept, aggregate, parameter, assumption id, fact or gap. `aggregates.jsonl` is empty: no clause defines, adds or excludes members of its own. The validator accepts all ten nodes.

## LVMC_11_12_070_A_o1 — stop at the entrance to a through highway
**Decision.** The obligation "shall stop" maps to `drv.motion.at_rest`. DEF-NRS-484A-255 ("when required") applies; DEF-NRS-484A-260 ("when prohibited") does not, so its exceptions are not carried. "as required by this Code" names the Code as a whole, not one rule. It is therefore the rule-set operator `required_by halt s` (rule 5a). The validator would not accept a rule set on a `reference` span, so the span is a `condition`. The duty is: at the entrance, s is at rest wherever some rule of the library requires it to halt.

"at the entrance to a through highway" places s on an approach carrier c into intersection x, with c not lying on the through highway h. h must satisfy `drv.road.priority_way_at x h`; that concept carries DEF-NRS-484A-275's "required by law to yield ... in obedience to either an authorized stop sign or a yield sign". Lanes are taken first.

**Disclosed reading.** The concept reads the through highway only from stop signs, yield signs and flashing-red heads. An "other official traffic-control device" of another kind is not read.

**Consequence.** The approach stop at a stop sign is a search into the past (LVMC_11_20_040) and declares no `requires` case. So on its own, this node does not catch a vehicle running a stop sign; it does catch a halt that some case requires (e.g. NRS_484B_350_1a `guard_directs_stop`).

**Reversal signal.** The operator decides that "as required by this Code" may be read as composing LVMC_11_20_040 (`as: compliance`).

## LVMC_11_12_070_A_o2 — yield to through-highway traffic
**Decision.** Yielding the right-of-way (DEF-NRS-484A-210, "grants precedence") is read as s not entering x (`drv.position.enters_region`) while another vehicle v either:
- (a) occupies x and has done so at every observation since it was on a carrier of h entering x (`Formula.since`), or
- (b) is on such a carrier with its body's distance to x below its speed × `p.yield_critical_gap`.

Case (b) operationalizes "so closely ... as to constitute an immediate hazard" with the catalogued gap-acceptance convention, written without a division. A scenario with no other road user is planned.

**Reversal signal.** Labels show conflicts where s was already inside x when v became a hazard. That would need the duty read at every observation in x, not only at entry.

## LVMC_11_12_070_B — through-highway traffic yields to the entering vehicle
**Decision.** "Said driver having so yielded" refers to the act stated in (A). It is composed `as: compliance` with LVMC_11_12_070_A_o2, mapping that rule's `s` to the entering vehicle `w`. The compliance is read at w's entry into x, while w overlaps a carrier into x that does not lie on h. That conjunction is exactly the engagement of A_o2, so the composition shows the act occurred, not merely that the rule was disengaged.

"may proceed" grants w's movement and is carried as w's entry (`drv.position.enters_region`). No prohibition is derived from it.

The obligation: s, approaching x on the priority way h, does not enter x while such a w occupies x. "about to enter" is an imminent movement, read by the entry itself (`observable_reading`, intention).

**Dependency.** This node waits on A_o2 under the dependency order.

**Reversal signal.** A_o2 is restructured, or labels need w protected while it is still waiting at the entrance.

## LVMC_11_16_040 — fifteen mph at an obstructed intersection
**Decision.** The obligation is `kin.speed` ≤ the literal 15 mph while s occupies x since its latest entry. "the last one hundred feet of his approach" is a `.path` window of the literal 100 ft on s at its entry (`Formula.onceWithin`); this claims `kin.path_length`. The view of x and of traffic reuses the LVMC_11_16_030 mappings:
- the view of x is clear unless `st.sight_distance` < the distance from s to x;
- the view along the ways is clear unless `st.sight_along_way` < the literal 100 ft on some highway x lies on.

Subject: "the driver" is not an aggregate, so the class is `ru.subject` with an agency reading, as in LVMC_11_16_060 and LVMC_11_16_020.

The validator rejects narrowings on trigger, condition and exception spans, so three readings are disclosed here instead:
1. "or street or highway" names the ways meeting at "such intersection".
2. "any traffic" is read through `st.sight_along_way`, whose contract speaks of a vehicle.
3. A "traffic-controlled intersection" is one with a stop-and-go signal (`drv.control.stop_go_signal_operating`) or a yield-controlled carrier entering it (`drv.road.yield_controlled_carrier`).

Because of reading 3, the through-street exception (`drv.road.priority_way_at`) is carried but adds nothing beyond it. The prima facie limit is read as a maximum; this narrowing is on the obligation.

**Reversal signal.** The operator reads "traffic-controlled" as signal-only. The exception would then narrow to `stop_go_signal_operating`.

## LVMC_11_18_020 — School-Xing crosswalk
**Decision.** The two sentences granting the City Traffic Engineer power to mark crosswalks and display "School-Xing" are `condition` residues of scope `none`. The prohibition reads any crosswalk where the sign is displayed, whatever its paint or width, and the sign's presence evidences its status.

The obligation is s's entry into crosswalk k (`drv.position.enters_region`). The sign is a `dev.zone_sign` of kind `school_crossing` that governs s's carrier c. It is tied to k through `st.entrance_of k c`, never by distance.

"upon the side of the roadway on which said vehicle is coming" means a person p overlapping k and a carrier whose entrance k marks. "any person attempting to cross" means a road user other than s that is not of the vehicle aggregate and is not moving along that carrier (`observable_reading`, intention). "the street" carries `asm.within_city_limits`, from DEF-NRS-484A-265.

**Disclosed reading.** A School-Xing legend painted on the pavement is read only where the source records it as such a zone sign. A mid-block crosswalk is not tied to a sign.

**Reversal signal.** Labels include mid-block school crosswalks. That would need a sign-to-crosswalk relation the ontology lacks, i.e. an atom gap.

## LVMC_11_20_040 — stop-sign compliance
**Decision.** This is a rule 4c duty under the approach convention. The event is s's entry into x through a carrier c that a stop sign governs. The places are taken in the words' order:
1. short of the crosswalk marking c's entrance, within `p.stop_point_tolerance`, without overlapping it;
2. else at a pavement-marked stop line ("clearly marked", `observable_reading` status);
3. else at x's edge.

The search runs back to the approach start or to s's previous entry into x. The duty is owed through every carrier into x that s occupies. Purpose `device_instruction` is declared, with its on/off witnesses.

**History boundary.** The validator admits no `unknown` witness without a masked atom. The obligation therefore applies rule 4d: history before the recording is not counted, and a search that reaches the first observation without a halt finds none. The `history_boundary` witness expects `violated`.

**Reading.** A stop sign governing only the intersection itself (no governed carrier) is not read as governing an approach.

**Reversal signal.** The operator rules that a search reaching the recording start must report `unknown`. That needs an operator decision on how such a witness is gated.

## LVMC_11_30_100 — walking where there is no sidewalk
**Decision.** "Where sidewalks are not provided" and "walking along and upon" reuse the LVMC_11_30_090 mapping: no sidewalk on the same way within `p.sidewalk_reach`, and `drv.motion.moves_along_carrier` on a lane, else the roadway or shoulder. "a street" carries `asm.within_city_limits`.

"when practicable" (with "shall") is the standard. It is operationalized as: no impassable section lies on s's left (`prim.region_lateral_offset` positive) within `p.obstruction_reach`. This narrowing is disclosed.

The obligation "walk only on the left side ... facing traffic" is `drv.motion.moves_against_carrier` on every carrier s occupies. "traffic which may approach" is potential traffic, read through the carrier's designated direction, so no road user is quantified and the traffic aggregate is not claimed.

**Reversal signal.** Shoulders without a recorded direction leave walkers there `unknown` too often. The fallback would be the adjacent lane's direction.

## LVMC_11_40_080 — no-turn signs for bicycles, e-bikes and e-scooters
**Decision.** The subject is any of the three admitted LVMC aggregates. A `dev.regulatory_sign` coded `no_right_turn`, `no_left_turn` or `no_u_turn`, with `prim.conditions_hold`, applies where it governs the carrier s entered x through (or x itself). Within x:
- a right or left turn is `drv.motion.heading_change_since_entry s x` reaching −/+ `p.turn_heading_min`;
- a U-turn is `drv.motion.turns_to_opposite_direction` (DEF-NRS-484B-077 quoted); it is also read on any travel region a `no_u_turn` sign governs.

Because the U-turn concept is a windowed act, `occasion` is declared:
- `boundary: window` on `p.u_turn_window`;
- `under_way` reads the yaw rate above `p.yaw_rate_resolution`;
- `q1` and `q2` are read `some_moment`, with their occasion witnesses.

Purpose `device_instruction` is declared.

**Reading.** Turns into driveways between intersections are not read.

**Reversal signal.** Labels show prohibited mid-block turns.

## LVMC_11_46_030_o1 — stop at least fifty feet from a school pedestrian lane
**Decision.** This is a rule 4c duty. The "school pedestrian lane" is the nearest crosswalk ahead on the way of the carrier governed by an active `dev.crossing_warning_signal`, or by a `dev.human_direction` (flagger, school crossing guard or police officer) showing stop. Its school status is read through that warning (`observable_reading` status). That children are about to cross is read through the warning given (the device active, or the person showing stop), never through the children; a person showing `slow` is not read as a warning. This reading is disclosed in the justification because the validator refuses condition narrowings.

The event is s's body coming within the literal 50 ft of k while the warning is given. The act is a halt at ≥ 50 ft during the warning. The search ends at warning onset or at the previous event, and the history before the recording is not counted. "the street" carries `asm.within_city_limits`.

**Reversal signal.** Labels show school lanes away from any governed carrier.

## LVMC_11_46_030_o2 — do not proceed until the warning ends
**Decision.** "proceed" is moving after a halt made while the warning was given, while the warning is still given (`Formula.since`). The three "until" spans end the duty when, respectively:
- the device is no longer active or present;
- the person shows `proceed`;
- the person no longer governs the carrier ("left the locality").

The node declares the `requires halt` case `warning_still_given`, with halt/drive/creep witnesses and purpose `device_instruction`.

**Reading.** Where a device and a person both warn, the duty lasts while either still warns. A vehicle that never halted is judged by o1.

**Reversal signal.** Labels treat a guard's "go" as ending the duty while a device is still active.

## For the operator
- **Rule-set operator span role.** The validator refuses a rule-set operator on a `reference` span ("as required by this Code"), while rule 5a places such words on the operator. LVMC_11_12_070_A_o1 carries it on a `condition` span. Confirm this is intended.
- **History before the recording (approach searches).** The ontology says a search that reaches neither the approach start nor a previous event is `unknown`. The gate admits no `unknown` witness without a masked atom. The history-boundary witnesses of LVMC_11_20_040 and LVMC_11_46_030_o1 therefore follow rule 4d ("history before the recording is not counted") and expect `violated`. A decision on which governs is needed for every approach-convention rule.
- **Readings no longer recorded in the blueprint.** These readings on applicability spans could not be recorded as narrowings (the validator refuses them) and are kept in the element justifications instead:
  - the through highway read only through stop/yield/flashing-red devices;
  - the traffic-controlled-intersection reading;
  - "any traffic" read through sight along the way;
  - the warning read through the device or person indication.
