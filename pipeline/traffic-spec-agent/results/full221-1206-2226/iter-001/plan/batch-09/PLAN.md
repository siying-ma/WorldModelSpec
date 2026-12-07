# Plan — batch 09: LVMC 11.52.130(A)(1), (10)–(16)

All eight lines share the stem of subsection (A): "No person shall stop, stand or park a vehicle except when necessary to avoid conflict with other traffic in compliance with law or the directions of a police officer or a traffic control device, in any of the following places". Each line has one obligation and so one node, `LVMC_11_52_130_<item>`. The stem is segmented the same way in every node, and the same way as the planned `LVMC_11_52_130_A3`:

- **Who the duty binds.** `(A) No person` maps to `ru.subject`, with an `agency` observable reading. `a vehicle` maps to the admitted aggregate `DEF-NRS-484A-320::vehicle`.
- **What is prohibited.** `shall stop, stand or park` maps to `drv.motion.at_rest` and `drv.motion.standing`. "Stop" is ambiguous in the definitions table, but this text prohibits it, so DEF-NRS-484A-260 applies by its own scope ("when prohibited, any halting, even momentarily"). Parking is a kind of standing and is read through `drv.motion.standing`, as the mapping index already reads "shall park". Joined by "or", the three words make any halt the prohibited conduct.
- **Exceptions.** All three exception spans are `lifts_duty`:
  - "in compliance with law" is a `required_by halt` rule-set operator. Because of it, no node declares a `requires` case.
  - "the directions of a police officer or a traffic control device" is read from the instruction source and its association with the subject, never from the source's presence alone:
    - an officer (`dev.human_direction` with role `police_officer` and indication `stop`) who governs the subject's region; or
    - a stop sign, a red or flashing-red signal head, or an active railway signal or gate that governs the subject's carrier, with the subject's body within `p.stop_point_tolerance` of that carrier's entrance mark, its intersection or its railway crossing.
- **Purpose.** Every node declares the purpose `standing_or_parking` and its halt/move witness pair.

**Disagreement with the earlier-batch mapping (rule 7).** For "except when necessary to avoid conflict with other traffic", `LVMC_11_52_130_A3` maps the words to `prim.closest_approach_*`. I read the same words differently, and these are my reasons:

- With the subject at rest, a closest approach of centres measures other road users coming toward the halted vehicle. That excuses the halt exactly when the halt is in someone's way, which inverts paragraph (15).
- It also misses the plainest necessary halt: a stationary queue ahead, which the ontology names explicitly ("never only a queue ahead").

Instead I propose `drv.interaction.in_path_ahead(a, b)`: b is in front of a within the width a's body sweeps going straight on. The exception holds where a road user of the `traffic` aggregate lies in the subject's path ahead, in any lane, with `rel.surface_gap` at most the new `p.queue_standstill_gap`. **Reversal signal:** if the operator or A3's review confirms the closest-approach reading for the corpus, swap the s4 element back. The exception's description in each node is self-contained, so nothing else changes.

## LVMC_11_52_130_A1 — posted signs and painted curbs

- **Decision.** The place is a travel region governed by a regulatory sign (`no_stopping`, `no_standing`, `no_parking` or `parking_permitted`) or a `parking_restricted` zone sign whose `prim.conditions_hold`, or a curb zone of a restricting kind. The obligation reads each restriction for what it forbids:
  - stopping, for `no_stopping` and `fire_lane`;
  - standing or parking, for `no_standing` and `no_parking`;
  - "a period longer", as `sinceRise(at_rest)` compared with `dev_zone_sign_duration_limit`;
  - "purpose other than permitted", read through conduct (an `observable_reading` of category `purpose`): an open door in passenger and freight loading zones, and the bus, taxicab or tour-bus class at bus stops, taxicab stands and tour-bus loading zones.
- **Paragraph (3).** "Except as otherwise described in Paragraph (3)" is composed as an exception with `reads: rule` on `LVMC_11_52_130_A3`. The places (3) describes are carved out of (1) as a whole, and A3's own exceptions (for example "EMERGENCY VEHICLES ONLY") give the same right the other way.
- **Supplementary (B).** It lifts the duty for `ru.official_vehicle` of kind `postal` while the new declared fact `fact.on_official_business` (kind `duty`, subjects `user`) holds. The weaker-fact pair is `branch_3` / `branch_4`.
- **Reading of painting.** A painted curb's restriction is read from `st.curb_zone` kind, never from its colour, because the colour code belongs to another section's words.
- **Reversal signal.** If A3's review finds that its applicability does not cover the (3) places as a whole, change the composition to `reads: case` naming a case A3 must declare.

## LVMC_11_52_130_A10 — double parking

- **Decision.** Some other vehicle b is at rest within the new `p.curb_adjacency_reach` of a road edge lying on a highway. The subject is beside b (`rel.longitudinal_overlap` above zero), within the new `p.double_parking_lateral_gap` of it, and farther from that same edge than b. That is the street side.
- **Reading of "stopped, standing or parked".** These words describe b's state rather than prohibit it, so neither scope of "stop" applies. They are read as b at rest.
- **The gloss.** "(i.e., to "double park")" is a residue of scope `none`.
- **Reversal signal.** A labelled double-parked recording where the two vehicles stand farther apart than the gap parameter.

## LVMC_11_52_130_A11 — within fifteen feet of an intersection

- **Decision.** `st.intersection` together with the ground distance from the subject's body, using `st.region_geometry` and the literal "fifteen feet".
- **DEF-NRS-484A-105.** The definition's alley exclusion is already in the `st.intersection` contract.
- **Reversal signal.** None expected.

## LVMC_11_52_130_A12 — within twenty feet of a marked crosswalk

- **Decision.** `st.crosswalk` with `marked` true, together with the `st.region_geometry` ground distance and the literal "twenty feet". The word "marked" leaves out the unmarked crosswalks that the definition also admits (`branch_1`).

## LVMC_11_52_130_A13 — within thirty feet of a roadside device — carries a gap

- **What is carried.** The distance from the subject's body to `dev.position` is read through `kin.position`, `kin.heading` and `kin.extent`, using the literal "thirty feet".
- **The gap.** "located at the side of any roadway, highway, street or other public thoroughfare" is recorded only for signal heads, through `dev.traffic_signal` `mounting`. Signs, beacons and other devices have no such record, so the span is an `atom` gap proposing `dev.mounting`.
- **Consequence.** The node is not coded and the law is blocked.
- **Reversal signal.** An ontology revision that records mounting for every device kind, or a decision by the operator that only signal heads are meant.

## LVMC_11_52_130_A14 — bike lane

- **Decision.** The subject's footprint overlaps an `st.bicycle_lane_or_path` and an `st.roadway`.
- **Why both.** The atom joins lanes and separate paths. "traffic lane" keeps only the lane, and a lane is "a longitudinal strip of roadway", so the subject must also overlap a roadway. "designated and posted" is a `status` reading.
- **Reversal signal.** A source whose roadway polygons exclude the bicycle lanes. The rule would then miss those halts, and the right fix would be an atom gap for a lane-or-path kind attribute.

## LVMC_11_52_130_A15 — obstruction, pedestrian hazard, visual obstruction

The three standards bound where the concrete prohibition applies, so the node is **not** a surrogate. Each standard is operationalized:

- **Obstruction of traffic.** A traffic road user in whose path the subject lies is held behind it at rest within `p.queue_standstill_gap`, or approaches it within `p.conflict_horizon` to below `p.conflict_clearance`.
- **Hazard for pedestrians.** A pedestrian is within `p.pedestrian_yield_clearance` of the subject, and either the subject stands on a crosswalk or sidewalk, or the pedestrian walks in the roadway outside a crosswalk.
- **Visual obstruction.** A moving vehicle and a traffic road user are converging within the conflict horizon. The other road user is not visible to the motorist (`rel.visible` false), and the subject lies across the line of sight between them (`rel.bearing`, `kin.extent`).

The aggregate words ("traffic", "pedestrians", "motorists") are cut into their own condition spans so that each aggregate is claimed. "motorists" is read as the vehicle aggregate, because `ru.motor_vehicle` would drop motorcyclists. Each standard carries a narrowing that says what it does not read.

**Reversal signal:** labels show obstruction without a road user present, which would require a capacity-based bound.

## LVMC_11_52_130_A16 — bridge, elevated structure, tunnel, underpass

- **Decision.** `st.elevated_structure`, which per its contract is a bridge, viaduct or tunnel. The subject is on or in it where its footprint overlaps the structure, or where its ground distance (`st.region_geometry`) to the structure is zero.
- **Underpass.** The ground-plane distance is what carries an underpass: a vehicle beneath a structure that carries another way.
- **Reading of pedestrian overpasses.** `st.pedestrian_grade_separation` is not read. Its contract joins pedestrian tunnels with pedestrian overpasses, and a vehicle above a pedestrian tunnel is in no underpass.
- **Reversal signal.** A source that records `st.region_geometry` per layer, so that a vehicle beneath a bridge reads a non-zero distance.

## For the operator

- **New concept `drv.interaction.in_path_ahead`.** It is used by all eight nodes and replaces A3's closest-approach reading of the conflict exception for this batch. Please settle one corpus-wide reading of "necessary to avoid conflict with other traffic": A3 and these nodes currently differ.
- **New parameters, all awaiting your review:**
  - `p.queue_standstill_gap` (4.0 m)
  - `p.curb_adjacency_reach` (0.6 m)
  - `p.double_parking_lateral_gap` (1.5 m)
- **Gap `dev.mounting` (A13).** It proposes recording roadside, overhead or on-pavement mounting for every traffic-control device, not only signal heads.
- **A1 composition on A3.** It reads A3's whole applicability as the carve-out. A3 declares no cases, which is consistent with A3 reading `required_by`.
- **New declared fact `fact.on_official_business`.** Kind `duty`, subjects `user`; used for the postal exception in (B).
