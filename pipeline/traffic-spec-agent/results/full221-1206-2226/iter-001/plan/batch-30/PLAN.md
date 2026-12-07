# Plan — batch 30 (stopping, standing and parking; railroad crossings)

Ten nodes, all `accept` by the validator. No law-local aggregates (`aggregates.jsonl` is empty), and no new concept records: every derived concept is one already proposed this iteration (`drv.motion.at_rest`, `drv.motion.standing`, `drv.interaction.in_path_ahead`, `drv.interaction.abreast`, `drv.position.halted_short_of_entrance_mark`).

**NRS_484B_510 (restricted parking zone).** Decision: I read "stop, stand or park … for any purpose or length of time" as one prohibition of halting (`drv.motion.at_rest`). The exception that the definition of "stop" (DEF-NRS-484A-260) carries is applied to the whole halt: a conflict with traffic, a police officer's stop direction, a stop sign or red signal at the approach stopping place, or a railway signal or gate. The zone's own purpose (t4) is read through the posting's structured conditions (`prim.conditions_hold`) and lifts the duty. The passenger exception meets the duty. It uses door open, `p.passenger_loading_stop_time` for "temporarily", and `p.loading_zone_approach_reach` for "does not interfere with" a vehicle waiting for the zone. The waiting vehicle's purpose is read through the same posting. Reason: this matches how the corpus reads its other stop-stand-park prohibitions, and every word maps to an observable. Reversal signal: a trace in which a vehicle halted for a stop direction counts as "parked" under the stop-definition exception. That would mean standing and parking must be judged apart from stopping. Another reversal signal is a posting whose purpose is not expressible as structured conditions.

**NRS_484B_513 (bus/taxicab outside a stop or stand in a business district).** Decision: the business district is the reused assumption `asm.in_business_district`. The class-matched bus stop or taxicab stand lifts the duty ("respectively" pairs bus with bus stop and taxicab with stand). The temporary passenger stop meets the duty through door open, `p.passenger_loading_stop_time` and, for "expeditious", `p.door_open_passenger_time`. "In accordance with other stopping, standing or parking regulations" is the rule set `lawful`, scope purpose `standing_or_parking`, with no purpose declared on this node. Reason: the node's own exception quantifies over the `standing_or_parking` rules. Declaring the purpose here would put the node inside its own rule set, which is a self-loop. "At any place" is a residue with no effect. Reversal signal: Core resolving `lawful` rule sets with the self-reference excluded. Then the purpose can be declared like the sibling stop-stand-park nodes.

**NRS_484B_517 (bus stops and taxicab stands).** Decision: "other than a bus" and "or a taxicab" lift the duty, each for its own zone kind. Official designation and signing are read through the recorded curb zone's presence (status reading). The passenger exception uses the same parameters as 510 and 513. "Any bus or taxicab waiting to enter" is read through `in_path_ahead` within `p.loading_zone_approach_reach`. The purpose `standing_or_parking` is declared. Reason: the text gives a class-by-zone carve-out and the same passenger allowance as 510. Reversal signal: a source that records curb zones which are not officially signed. Designation would then need its own attribute or an assumption.

**NRS_484B_533 (unattended vehicle on a grade).** Decision:
- The halt is `drv.motion.standing`; the agency of "shall not be permitted" is read through the vehicle.
- "Unattended" is `ru.occupant_count` equal to zero.
- "Perceptible grade" is `st.grade` beyond `p.grade_resolution`.
- The exception needs all three: engine stopped, parking brake set, and front wheels turned. Turned means `kin.steer_angle` beyond `p.steer_angle_resolution`, with its sign equal to the sign of the lateral offset of the nearest road edge on the highway the vehicle occupies.

Reason: each requirement maps to one atom. The validator does not allow narrowings on condition or exception spans, so three readings are disclosed here instead:
- A person beside the vehicle is not counted as attending it.
- "Effectively" setting the brake is read as the brake being set; its holding force is not measured.
- `kin.steer_angle` is read left positive, like `prim.region_lateral_offset`.

Reversal signal: an atom card saying `kin.steer_angle` is right positive (the sign comparison then flips), or a source that reports an attendant outside the vehicle.

**NRS_484B_557_o1 (stop between the two literal distances before a signed railroad crossing).** Decision: the law has two duties, so I split it. o1 is the stop, judged by the approach convention:
- Event: the body first comes within the near literal distance of the crossing, with the crossing ahead along a carrier a stop sign governs.
- Act: a halt between the two literal distances.
- Search: back to the approach start (the last observation beyond the far literal distance) or to the previous event. An open history gives unknown.

The stop sign is tied to the crossing through the carrier: a sign governing the carrier on whose highway the crossing lies ahead. The validator does not allow a narrowing on the trigger, so this is disclosed here: the map does not record which crossing a sign serves. Authority designation and official status are status readings. I dropped the `history_boundary` scenario: the gate admits an unknown witness only through a masked atom, and the open-history case has none, so the blind scenario (speed masked) is the unknown witness. Reversal signal: a map that links stop signs to the crossings they serve, or two crossings on one carrier where the reading picks the wrong one.

**NRS_484B_557_o2 (proceed only with due care).** Decision: this is a surrogate. Due care while proceeding after the required halt, and before passing the crossing, is read as no road user (a train included) approaching within `p.conflict_horizon` to below `p.conflict_clearance`. The prior halt between the literal distances is the "afterward" referent (x5 is a condition here). Reason: care is not observed, only its outcome. Reversal signal: conflicts that arise without any want of care by the subject, such as a train exceeding its permitted speed. That would call for a check of the subject's own lookout or speed instead.

**NRS_484B_560_3_o1 (keep as far right as possible when stopping at a crossing).** Decision: "When stopping is required" is the rule set `required_by`, conduct halt (it is the only carrier of y2). "At a railroad crossing" means on the crossing, or with the crossing ahead along the carrier within `p.crossing_queue_reach`. This reading is disclosed here, since the validator forbids narrowing a trigger. "As far right as possible" means every same-direction lane the vehicle occupies is the rightmost lane of its direction, unless a road user of traffic is abreast on its right. Reason: lanes are the observable unit of rightness, and a vehicle abreast on the right is what makes further rightward movement impossible. Reversal signal: shoulders or unmarked width where a vehicle could have moved further right than the rightmost lane.

**NRS_484B_560_3_o2 (do not form two lanes unless marked for four or more).** Decision: forming two lanes is the vehicle being abreast of another road user of traffic heading the same way (literal "two"). The exception (literal "four") counts painted-marked lanes on the highway, same direction plus opposite direction. It lifts the duty. Reason: the literal counts map to a count of lanes, and side-by-side queuing is the conduct forbidden. Reversal signal: an authority reading "marked for four lanes" as four lanes in one direction. The count would then exclude opposite-direction lanes.

**NRS_484B_560_7a (completely cross without stopping).** Decision: the duty applies from the vehicle's first overlap of the crossing until its body is the literal distance past it (supplementary definition 8, carried as a definitional span with its literal). It is violated by a halt there "due to" insufficient space or clearance:
- Space: a road user of traffic in the path ahead within `p.queue_standstill_gap`.
- Clearance: throttle above `p.throttle_resolution` while the vehicle is at rest. This reading is disclosed here; the validator forbids narrowing a condition.

Of the stop-definition exceptions, closest-approach conflict, police direction and intersection device still excuse the halt. The queue ahead is not an excuse, because it is the cause the law names. The railway signal or gate is not an excuse either, because it warns of the danger the halt creates. Reversal signal: undercarriage hang-ups recorded without throttle input (for example a stalled engine). Clearance would then need a different observable.

**NRS_484B_560_7b (obey a device or police officer at a crossing).** Decision: the device half is a composition of `NRS_484B_300_1` as compliance, mapping s to s, with purpose `device_instruction` and its on/off witnesses. The police half reads each indication:
- stop: at rest.
- slow: at rest, or decelerating beyond `p.deceleration_resolution`.
- proceed or turn: a breach if the vehicle is at rest throughout a `p.perception_reaction_time` window of that direction. The direction of a turn is not read.

The required case `police_directs_stop_at_crossing` has halt, drive and creep witnesses. "At a crossing" reuses the `p.crossing_queue_reach` reading. Reason: 300(1) already carries general device obedience, so composing it avoids a second reading of device semantics. Reversal signal: `NRS_484B_300_1` changes its subject binding, or a direction atom starts recording turn direction (then the turn should be checked).

## For the operator

- The validator returned `accept` for all ten nodes and all reused concepts.
- New parameters are proposed in the nodes that use them: `p.passenger_loading_stop_time`, `p.crossing_queue_reach`, `p.throttle_resolution` and `p.adjacent_line_lateral_gap`. Every other parameter is re-proposed with its catalogue-consistent name, value, unit and convention.
- Core's purpose names are `standing_or_parking` and `device_instruction`. Compositions take `rule` and `as`.
- Readings on trigger, condition and exception spans cannot be recorded as narrowings, so they are disclosed only in this file:
  - 533: unattended, effective brake, steer-angle sign.
  - 557: stop sign tied to the crossing through the carrier.
  - 560-3 and 7b: the reach of "at a railroad crossing".
  - 560-3 o2: the lane count.
  - 560-7a: the clearance cause.
- The open-history unknown of the 557 approach search has no scenario. The gate cannot witness an unknown that comes from missing history rather than a masked atom.
- 513 deliberately has no purpose declaration (see above).
