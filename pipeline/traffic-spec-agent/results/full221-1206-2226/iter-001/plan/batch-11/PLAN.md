# Plan — batch 11 (iteration 1)

Eight laws, eight nodes, no new concepts, no law-local aggregates (`aggregates.jsonl` is empty).
Every node reuses the concepts earlier batches of this iteration proposed (`drv.motion.at_rest`,
`drv.motion.standing`, `drv.interaction.in_path_ahead`). Every node declares the purpose
`standing_or_parking` and plans the `purpose_standing_or_parking_halt` / `_move` pair. The
validator accepts all eight. The three LVMC 11.60.030 nodes carry one atom gap (`st.bus_stand`)
and are not coded until it is resolved.

Reuse of the mapping index: the words "park" / "shall park" / "stand or park" map to
`drv.motion.standing`, as LVMC_11_52_050 and LVMC_11_52_040_A map them. "No person" maps to
`ru.subject` with an agency reading. "street" is split from its preposition, as LVMC_11_48_050 splits it:
`rel.occupies` + `st.highway` on the preposition span, and `asm.within_city_limits` on "street" for
the city-limits part of DEF-NRS-484A-265. One mapping differs from the index: "shall stop, stand or park"
in LVMC_11_60_020, explained in that node's paragraph.

## LVMC_11_52_180_C — alleys, thirty minutes within any hour
- **Mapping.** One node. The subject is the vehicle aggregate. "parked in an alley" maps to
  `drv.motion.standing` with `rel.occupies` over `st.alley`.
- **Obligation.** `durationWithin` (1 h literal, step `p.heading_since_step_carla_scene_graph`) of
  "standing on an alley" `gt` 30 min (literal). This is the strict comparison "greater period than"
  states, and the window behind each observation covers "any one-hour period".
- **"otherwise lawfully".** Carried as a scope-`none` residue. The phrase concedes that the parking
  may be lawful on every other ground. It does not exempt an unlawfully parked vehicle from the
  limit, so the verdict is the same either way. A `lawful` rule-set reading was rejected: its scope
  `standing_or_parking` would include this node itself, so its own verdict would stay unknown.
- **Reversal signal.** A reviewer reads the phrase as restricting the rule to vehicles that comply
  with every other parking rule. The span would then need a rule-set operator that excludes this
  node, and the formula language has none, so it would become an `operator` gap.

## LVMC_11_52_300 — nighttime, non-motor vehicles
- **Mapping.** The subject is the vehicle aggregate. The exception "Except for a motor vehicle" is
  the motor-vehicle aggregate (`lifts_duty`). The hours are a clock condition, carried by a new
  assumption `asm.between_one_am_and_six_am`, following `asm.between_seven_pm_and_six_am`.
- **"for a period of time longer than thirty minutes".** Read as one continuous parking period:
  `Term.sinceRise` of "standing on a highway" `gt` 30 min. It has role `condition` so that the line
  keeps one obligation span ("shall park"); the obligation formula uses it.
- **Reversal signal.** A reviewer reads the period as cumulative over the night. The node would then
  use `durationWithin` over a five-hour window instead.

## LVMC_11_52_305_A — commercial vehicles, RVs and trailers near residences, schools and parks
- **Subject and qualifier.** The binder class is the vehicle aggregate. The applicability requires
  one of four kinds: the commercial-vehicle, recreational-vehicle or trailer aggregate, or
  `ru.vehicle_combination`. It also requires `kin.extent` length ≥ 24 ft or `ru.unladen_mass`
  > 8000 lb (literals; unit `lb` accepted by the validator).
- **Series-qualifier reading (not recorded in the node).** I read the length or weight qualifier as
  applying to every listed kind, not only to the combination. The validator refuses a narrowing on
  a subject span, so this reading is not disclosed in the record itself.
  - Reversal signal: the operator's reading of the series. Under the last-antecedent reading, the
    size condition would attach to `ru.vehicle_combination` only.
- **Place.**
  - "adjacent to a residence district, public school or public park" is a legal region class,
    carried by a new assumption `asm.street_adjacent_to_residence_school_or_park`.
  - The section's own definition of residence district (s11) is carried by the same assumption,
    because the trace's declaration must follow that definition.
- **"permitted by posted sign".** Read as a `parking_permitted` regulatory sign governing an
  occupied travel region, whose conditions hold for the vehicle (`lifts_duty`).
- **Exception (B)(1).** Loading is read through its conduct: the vehicle at rest with a door open.
  "expeditiously" is a standard. It is bounded by `Term.sinceRise(at_rest)` ≤ a new parameter,
  `p.commercial_loading_dwell_time`, proposed from urban delivery dwell-time studies.
- **Exception (B)(2).** A new declared fact `fact.essential_work_nearby` (kind `duty`). Its
  true/false records fix "immediate neighborhood" as the same street, or property abutting it
  within the block.
- **"Except as otherwise provided in this Section".** A residue. The only other part of the
  section in the corpus is (B), which this line carries in its own exception spans. No other node
  of 11.52.305 exists to compose.

## LVMC_11_52_340 — municipal spaces
- **The space.** The first sentence (the Council's power to designate) and "duly posted or marked"
  are read from `st.parking_space` with **designation** `municipal` (an observable reading of
  status). The occupied space is anchored by `rel.occupies`.
- **"City vehicle".** Read as `ru.official_vehicle` kind `municipal`. No posted definition
  applies, so there is no aggregate to claim.
- **Reversal signal.** The operator rules that City vehicles include City-owned emergency vehicles
  the source lists only as `ru.emergency_vehicle`. The node would then need a gap for a City-owned
  vehicle class.

## LVMC_11_60_020 — bus stops and taxicab stands
- **Places.** `st.curb_zone` of kind `bus_stop` and of kind `taxicab_stand`. Each place's exemption
  is its own class: the bus aggregate in a bus stop, the taxicab aggregate in a taxicab stand.
- **Why "stop" differs from the index.** "stop" is prohibited here, so DEF-NRS-484A-260 applies by
  its own scope. Its exceptions are carried with the word, because the text does not state them:
  - conflict with other traffic: `drv.interaction.in_path_ahead` within `p.queue_standstill_gap`,
    whichever lane the other road user is in;
  - directions of a police officer or a traffic-control device: an officer showing stop, a red or
    flashing-red signal, a stop sign, or an active railway signal or gate governing an occupied
    travel region.

  The index maps the same words to `drv.motion.at_rest` and `drv.motion.standing` only, for
  LVMC_11_52_130_A3, because there the text states these exceptions in its own span.
- **Effect of the literal reading.** "stand" and "park" carry no such exception, so a halt with the
  doors closed is standing and is violated even when traffic ahead caused it. Only a halt with a
  door open can be excused, and only as a stop.
- **Reversal signal.** The operator adopts a corpus convention that lets the stop exception relieve
  the whole "stop, stand or park" prohibition.

## LVMC_11_60_030_A1, _A2, _A4 — bus operators (blocked on the `st.bus_stand` gap)
- **What they share.**
  - Subject: the bus aggregate, with the tour-bus aggregate excepted.
  - Bus stop and passenger loading zone: `st.curb_zone` kinds.
  - The route's origin or destination point: a new declared fact `fact.route_terminus_at_region`
    (kind `assignment`, subjects `user_region`).
  - "designated in accordance with Section 11.60.010": a `definition` reference quoting "every such
    bus stop, bus stand, taxicab stand, other stand or origin or destination point shall be
    designated by appropriate signs". It is named in `source_spans` of the bus-stop and bus-stand
    elements.
- **The gap.** "bus stand" (DEF-NRS-484A-035, an area exclusively for buses' layover or for
  receiving passengers) has no atom.
  - `st.curb_zone` has no such kind; mapping it to `bus_stop` would merge two places the words
    list apart.
  - Without it, A1 and A2 would call a bus at a bus stand violated, and A4 would leave such a bus
    unjudged.
  - Filed as the atom gap `st.bus_stand` on each node.
  - Reversal signal: the operator adds the atom or a `bus_stand` kind of `st.curb_zone`. The spans
    are then remapped with nothing else changed.
- **A1.** "Not stand or park" maps to `drv.motion.standing` on a street. The permitted places are
  `meets_duty` exceptions.
- **A2.**
  - "for the purpose of loading or unloading passengers or their baggage" is read as a door open
    (observable reading of purpose).
  - "stop" is prohibited, so DEF-NRS-484A-260's exceptions are carried, as in LVMC_11_60_020.
  - "in case of an emergency" is a new declared fact `fact.emergency_at_hand` (kind `emergency`).
    The existing `fact.emergency_call_response` means an emergency call answered, which is
    narrower than these words.
- **A4.**
  - "Enter" is the trigger, read as occupancy of the place.
  - "when stopped to load or unload" is `drv.motion.at_rest` with a door open. DEF-NRS-484A-255
    applies here: the stop is neither required nor prohibited.
  - The obligation is the body-to-curb distance (`st.region_geometry`) to a `st.road_edge` lying
    on the bus's right (`prim.region_lateral_offset` below zero), at most 18 in (literal). The
    body side stands for the right-hand front wheel (a reading).
  - "approximately parallel … so as not to unduly impede" is one standard. It is bounded by the
    absolute cosine between heading and occupied-lane direction, against a new parameter
    `p.curb_parallel_heading_tolerance`. Undue impediment is read only through the prescribed
    position.

## For the operator
- Atom gap `st.bus_stand` (place) blocks LVMC-11-60-030-A1, A2 and A4. A `bus_stand` kind of
  `st.curb_zone` would resolve it equally.
- New assumptions:
  - `asm.between_one_am_and_six_am`
  - `asm.street_adjacent_to_residence_school_or_park`
- New declared facts:
  - `fact.essential_work_nearby`
  - `fact.route_terminus_at_region`
  - `fact.emergency_at_hand`
- New parameters, with provisional values in `param_proposals` awaiting review:
  - `p.commercial_loading_dwell_time` (s)
  - `p.curb_parallel_heading_tolerance` (ratio)
- Readings to confirm:
  - The series qualifier in 11.52.305(A) applies to every listed kind.
  - The literal "stop, stand or park" reading in 11.60.020 leaves the conflict exception only on
    the "stop" branch.
  - "City vehicle" is read as `ru.official_vehicle` kind `municipal`.
