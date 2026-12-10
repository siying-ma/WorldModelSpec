<!-- batch-01 -->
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

<!-- batch-02 -->
# Plan — batch 02 (LVMC 11.52.040(A), 11.52.060, 11.52.130(A)(1), (10)–(14))

Each law line has one obligation, so each has one node. No concept is proposed and no law-local aggregate is written (`aggregates.jsonl` is empty). No gaps. The validator accepts all eight nodes.

## Shared reading of the 11.52.130(A) prohibition (A1, A10–A14)

These paragraphs share the lead-in "No person shall stop, stand or park a vehicle except when necessary to avoid conflict with other traffic in compliance with law or the directions of a police officer or a traffic control device". "Stop" is ambiguous between DEF-NRS-484A-255 and DEF-NRS-484A-260. Each definition states its own scope, and the words here *prohibit*, so DEF-NRS-484A-260 ("when prohibited", "any halting, even momentarily") applies. Every standing and every parking is a halting, so forbidding all three acts in a place means s must not be at rest there (`drv.motion.at_rest`). A1 is the exception, because there the posting decides which act is forbidden (see below).

The exceptions are read as four alternatives joined by "or". The definition attaches the same exceptions to "stop", and they are carried whole:
- **(a) conflict:** a road user of the traffic aggregate approaches s, measured by closest approach under `p.conflict_horizon` and `p.conflict_clearance`, or lies in s's path ahead within `p.queue_standstill_gap`.
- **(b) "in compliance with law":** `required_by halt s`.
- **(c) police officer:** a police officer's stop direction governs a region s occupies.
- **(d) traffic control device:** s halts within `p.stop_point_tolerance` of the stop line or crosswalk at the entrance of a carrier governed by a stop sign or a red signal, or on a carrier governed by a warning railway signal or gate.

This mirrors the atoms LVMC_11_52_130_A3 claims for the same words. Because the nodes read a rule-set operator, they declare no `requires` case. Each declares the purpose `standing_or_parking`.

*Reversal signal:* a label where a queued vehicle beside a stop line is judged violated, or a device-directed halt that is not at the entrance mark, would widen (d).

## LVMC_11_52_040_A

**Decision:** "stand or park" is the trigger, read as `drv.motion.standing` (parking is a kind of standing). "In a roadway" is a condition. The obligation is that s's heading lies along the designated direction of each lane it occupies, within `p.curb_parallel_heading_tolerance`. One cosine bound carries both "parallel" and "headed in the direction".

**Choices:**
- Where s occupies no lane (a curb parking strip), the carrier is the lane of the same highway nearest its body. The edge carries no direction of its own, so it is read through the lanes.
- "Except as otherwise provided in this Chapter" is composed `exception`/`reads: rule` with LVMC_11_52_070. That rule's whole applicability, where angle parking is permitted, is the situation in which the Chapter provides otherwise.
- The admitted traffic aggregate is not claimed: "direction of lawful traffic movement" names the carrier's designated direction, not any road user.

**Reversal signal:** another node of Chapter 11.52 shown to relieve the parallel-parking duty, or the gate requiring the traffic aggregate to be claimed.

## LVMC_11_52_060

**Decision:** the subject is a vehicle or a trailer, both admitted aggregates. "Any part ... part of the load" is read through `kin.extent`, the tracked body outline including any carried load.

**Choices:**
- "Project into the street" is judged only of a vehicle at rest whose body lies within `p.curb_standing_reach` of its nearest road edge. This parameter is newly proposed. Without it, every vehicle driving or halted mid-street would "project" more than fifteen feet. This is disclosed as a reading.
- The reach is measured at right angles to the curb axis toward the street side, to the farthest point of the outline. The curb axis is the direction of the nearest lane of the same highway. The literal is fifteen feet.
- "In no case" is a scope-none residue.

**Reversal signal:** a label judging a moving or mid-street vehicle under this section, or a source that records a curb direction.

## LVMC_11_52_130_A1

**Decision:** the place is any region s occupies that is governed by a no_stopping, no_standing or no_parking sign whose conditions hold, or by a sign with a posted duration limit, or any curb zone of kind no_stopping, no_parking, passenger_loading or freight_loading.

**The forbidden act follows the posting:**
- a halt under no_stopping;
- standing under no_standing;
- parking under no_parking, meaning standing, or a door-open halt that has lasted the whole `p.commercial_loading_dwell_time` (the definition's "temporarily");
- a halt beyond the posted duration limit (time since coming to rest compared with `dev_zone_sign_duration_limit`);
- standing with no door open in a loading zone (the purpose reading).

**Choices:**
- "Except as otherwise described in Paragraph (3) [LVMC-11-52-130-A3]" is the referring span. It is composed `unless` with LVMC_11_52_130_A3 (`reads: rule`) and scopes the place condition s10, so places A3 governs leave (1).
- Supplementary (B) lifts the duty for an official vehicle of kind postal that is declared `fact.on_official_business`. That fact id is reused from the catalogue.
- Curb zones that restrict by vehicle class (bus stop, bus stand, taxicab stand, tour bus loading) are outside "period or purpose" and are read by the laws that name them.

**Reversal signal:** a labelled no_parking halt with a door open longer than the dwell window judged compliant.

## LVMC_11_52_130_A10

**Decision:** "on the street side of any vehicle which is stopped, standing or parked at the edge or curb of a highway" is read as follows:
- some other vehicle v is at rest on a highway, within `p.pull_over_edge_offset` (lateral) of a road edge lying on it;
- s is abreast of v (longitudinal overlap greater than zero);
- s is on the side of v away from that edge (opposite signs of the bearing's lateral component and the edge's lateral offset);
- the gap between the bodies is at most `p.free_passage_width`, so no vehicle could pass between them.

"(i.e., to "double park")" is a scope-none residue. The blind scenario masks `kin.speed` because Core recomputes `rel.bearing` from other atoms.

**Reversal signal:** a label counting a vehicle a full lane further out as double parked.

## LVMC_11_52_130_A11 / A12 / A14

- **A11:** the body is within the literal fifteen feet of an intersection (`st.region_geometry` ground distance). `st.intersection` already carries the definition's alley exclusion.
- **A12:** the body is within twenty feet of a crosswalk whose `marked` attribute is true. "Marked" leaves out the unmarked sidewalk prolongations.
- **A14:** the footprint is on a `st.bicycle_lane_or_path`. "Designated and posted" is a status reading. The kind does not tell a lane from a separate path, which is disclosed.

**Reversal signal:** a source that tells a bicycle lane from a separate path.

## LVMC_11_52_130_A13

**Decision:** the body is within thirty feet of the position of any roadside-mounted signal or sign of the listed device kinds. The distance is computed from the footprint rectangle (position, heading, full extent) to `dev.position`, squared and compared with the square of thirty feet. "Located at the side of any roadway…" is `dev.mounting` roadside. "Official" is a status reading.

Cones, barricades and persons directing traffic carry no mounting record and are not read.

**Reversal signal:** a source that records a mounting for temporary traffic control devices.

## For the operator

- **Proposed parameter `p.curb_standing_reach`** (m, provisional value 0.6) for LVMC_11_52_060. It is the largest body-to-curb distance at which a halted vehicle stands at the curb. It is entered as a value awaiting your review.
- **The traffic-control-device exception** (A1, A10–A14) is read only as a halt at the entrance mark of a carrier governed by a stop sign or red signal, or on a carrier governed by a warning railway device. Every other device-caused halt relies on the conflict or queue exception, or on `required_by`. `required_by` is only as complete as the library's declared halt cases.
- **"Except as otherwise provided in this Chapter" (040(A))** is disposed of only through LVMC_11_52_070. No bracketed id names the Chapter's other nodes, and none of them provides otherwise for the parallel-parking duty.

<!-- batch-03 -->
# PLAN — batch 03: LVMC 11.52.130(A)(2), (4), (5), (6), (7), (8), (15), (16)

All eight lines share the lead-in of 11.52.130(A): "No person shall stop, stand or park a vehicle
except when necessary to avoid conflict with other traffic in compliance with law or the directions
of a police officer or a traffic control device, in any of the following places". Each line is one
node with one obligation span, so the node ids are the law ids with `-` → `_` and no ordinal. No
concept record, no gap, no aggregate of my own (`aggregates.jsonl` is empty).

## Shared decisions (all eight nodes)

- **Subject.** `(A) No person` → `ru.subject`, with an `observable_reading` (agency) narrowing:
  the conduct of whoever controls the vehicle is judged on the vehicle. `a vehicle` →
  `ru.aggregate=DEF-NRS-484A-320::vehicle`, the admitted aggregate. The only binder is `s`.
  *Reversal signal:* the operator admits a person-level subject class.
- **Obligation.** `shall stop, stand or park` → `drv.motion.at_rest`. This reuses the mapping of
  A1, A3 and A11. "Stop" is ambiguous in the definitions table. Here it is a prohibition, so
  DEF-NRS-484A-260 governs ("any halting, even momentarily"). Standing and parking are halts too,
  so the duty is "not at rest at the place". This is disclosed as a reading narrowing on the
  obligation span. DEF-260's exceptions are word for word the law's own exception spans, so
  they are carried once, by those spans. *Reversal:* a gate finding that a halt with a door
  open, as for loading, must stay outside "stop".
- **Exceptions** (all `meets_duty`; the halt is compliant):
  - `except when necessary to avoid conflict with other traffic` is read through s's path.
    Some road user `t` of the traffic aggregate (`DEF-NRS-484A-285::traffic`) is in s's path
    ahead (`drv.interaction.in_path_ahead s t`). Either `t` is within `p.queue_standstill_gap`
    (`rel.surface_gap`), or it closes on `s` within `p.conflict_horizon` to below
    `p.conflict_clearance` (`prim.closest_approach_*`). This uses the same atoms as A11's span.
    I require `t` to be in s's path for both branches. The reason: with `s` at rest, closest
    approach alone would excuse any halted vehicle that traffic merely drives past, or comes
    up behind. *Reversal:* a labelled recording where a halt for a crossing road user, not yet
    in s's path, is excused.
  - `in compliance with law` → rule-set operator `required_by`, with conduct `halt` and who `s`
    (rule 5a). It names no rule.
  - `or the directions of a police officer`: a `dev.human_direction` with role `police_officer`
    and indication `stop`, governing a travel region s occupies. This is the same mapping as
    A11's.
  - `or a traffic control device`: a stop sign, a red/yellow/flashing-red signal head, or an
    active railway signal or gate governs the carrier `s` occupies. The halt must be at that
    device's place:
    - within `p.stop_point_tolerance` of a stop line or crosswalk marking the carrier's
      entrance (`st.entrance_of`);
    - or, where none marks it, within that tolerance of the intersection the carrier enters
      (`st.lane_enters`);
    - or, for a railway device, within `p.crossing_queue_reach` of the crossing, off the
      crossing.

    Vehicles queued behind are excused by the conflict exception. This span claims more atoms
    than A11's (`st.lane_enters`, `st.intersection`, `st.railway_crossing`) for two reasons:
    A8's place lies within 50 ft of a track, and an unmarked entrance should not leave a
    device-directed halt unexcused. *Reversal:* the coder declares the railway branch
    unstatable.
- **Purpose.** Each node declares `standing_or_parking`, because the words constrain where a
  vehicle may stand or be parked. Each has the paired witnesses `purpose_standing_or_parking_halt`
  and `_move`. No node declares a case, since each reads `required_by`.

## LVMC_11_52_130_A2 — fire lane
- **Place:** the fire lane span → `rel.occupies` + `st.curb_zone` kind `fire_lane`, the same as
  "(A) red" of LVMC_11_52_030_A. "Designated and posted ... pursuant to the City's Fire Code" is
  a legal status read from the zone's presence (`observable_reading`, status).
- **Residue:** "whether the vehicle is attended or unattended ... public or private property"
  is a scope-`none` residue. It restricts nothing.
- **Reversal:** a source that records fire lanes off the curb (a lot aisle) as no curb zone.

## LVMC_11_52_130_A4 — fire hydrant
- **Distance:** the body-to-hydrant ground distance (`st.fire_hydrant`, `st.region_geometry`)
  against the literals 15 ft and 20 ft.
- **20 ft condition:** the 20 ft limit applies where angle parking is permitted or no parking is
  permitted:
  - angle parking: `dev.governs_parking_space` of an `angle_parking` sign over the space `s`
    occupies, which reuses LVMC_11_52_070's mapping;
  - no parking: a `no_parking`/`no_standing`/`no_stopping` sign whose conditions hold governs
    s's region, or a `no_parking`/`no_stopping`/`fire_lane`/red curb zone. This reuses
    NRS_484B_410's mapping.
- **15 ft condition:** "(a) At a location where parallel parking is permitted" is a
  scope-`none` residue. Every location falls under (a) or (b), and 20 ft covers 15 ft, so the
  15 ft limit holds everywhere.
- **Residue:** the "whether or not posted / painted / public or private" words are also a
  scope-`none` residue.
- **Reversal:** the operator holds that a location of a fourth kind (e.g. a bus zone) takes
  neither distance.

## LVMC_11_52_130_A5 — sidewalk elevator or chute
- **Elevator:** `st.obstruction` of kind `sidewalk_elevator_or_chute`.
- **"In front of ... or within five feet on each side":** read along the curb as
  `prim.region_gap_along` ≤ 5 ft (literal), along a carrier `s` occupies (lanes first). The
  primitive leaves the bound across the direction to the rule. That bound is the body-to-outline
  ground distance ≤ `p.curbside_feature_reach`, a new parameter. I propose it with value 4.0 m:
  a sidewalk width plus curb shy distance.
- **Reversal:** a recording where a vehicle in a second lane counts as "in front of" the
  elevator.

## LVMC_11_52_130_A6 — sidewalk
- **Place:** "On or blocking a sidewalk" → `rel.occupies` + `st.sidewalk`. The atoms follow
  LVMC_11_22_040_o2's mapping of "stand thereon".
- **"Blocking" as overlap:** a body that overlaps no part of the sidewalk leaves it unblocked.
- **Reversal:** a labelled case of blocking without overlap, such as a load or an open door over
  the sidewalk.

## LVMC_11_52_130_A7 — driveway (with 11.52.130(B))
- **Place:** a `st.driveway_or_alley_entrance` of kind `driveway`, `private_road` or `property`,
  read with the same along-curb geometry as A5 (5 ft literal, `p.curbside_feature_reach`).
  - DEF-NRS-484A-190 makes a driveway a privately owned way. But the law's own words "public or
    private driveway" widen it, so the `private` attribute is not read for the place.
  - Alleys are not driveways.
- **Owner exception (`lifts_duty`).** It holds where:
  - `s` is parking (`drv.motion.standing`, the defined "parking", as LVMC_11_52_300 maps it);
  - the same driveway `d` is recorded private;
  - a new declared fact `fact.owner_or_invitee_of_region` (kind `permit`, subjects
    `user_region`) is true for `s` and `d`.

  A halt with a door open is stopping or standing, not parking, so it is not excepted (branch_2).
  *Reversal:* the operator reads "parking" here to include every halt by the owner.
- **(B) postal exception (`lifts_duty`):** `ru.official_vehicle` kind `postal` (as A1 maps it)
  plus the catalogued `fact.on_official_business`.
  - The words "Paragraphs (1) and (7) of Subsection (A)" only pick out which provisions (B)
    exempts. For this node that is itself, so they are kept inside the exception span, not made
    a composition.
  - Paragraph (1) is A1's concern; its plan carries the same exemption.

## LVMC_11_52_130_A8 — railroad track
- **Place:** body-to-track ground distance ≤ 50 ft (literal). `st.railway_track` is the outline
  of the outermost rails, so this distance is the distance to the nearest rail. The kind is
  `railroad`: DEF-NRS-484A-200 excludes streetcars (branch_1).
- **Halts at a crossing:** a halt at an active crossing is excused by the railway branch of the
  device exception (permit scenario).
- **Reversal:** a source whose track outline is a centreline.

## LVMC_11_52_130_A15 — undue obstruction, pedestrian hazard, visual obstruction
- **Spans:** the three standards are standard spans. The aggregate words get element spans of
  their own: "traffic" → traffic, "pedestrians" → pedestrian, "motorists" → the vehicle
  aggregate, read as a moving vehicle. "Motorist" has no posted definition. I do not claim a new
  aggregate for it.
- **Not a surrogate.** The prohibited act, a halt, is concrete. The standards bound where it is
  forbidden.
- **Operationalizations:**
  - *Undue obstruction or interference:* some traffic road user `t` has `s` in its path ahead,
    and is either held at rest within `p.queue_standstill_gap` or in a serious conflict with `s`
    (`p.conflict_horizon` / `p.conflict_clearance`). An obstruction traffic passes freely is not
    undue.
  - *Hazard for pedestrians:* `s` on a crosswalk or sidewalk, with a pedestrian within
    `p.pedestrian_vicinity_reach`.
  - *Visual obstruction:* a moving vehicle `m` is in conflict with a road user `x` that is not
    visible from `m` (`rel.visible`), and `x` is within the new parameter `p.occlusion_reach`
    (proposed value 2.0 m) of `s`.
- **Narrowings:** each reading is disclosed as a narrowing on its standard span.
- **Reversal:** label-check disagreement on recordings of curbside halts beside moving traffic.

## LVMC_11_52_130_A16 — bridge, elevated structure, tunnel, underpass
- **Place:** `rel.occupies` + `st.elevated_structure` ("bridge, viaduct or tunnel carrying the
  roadway"). An underpass, the passage carrying a roadway beneath another way, is read as a
  tunnel of that kind where the source records it.
- **Reversal:** a source that records underpasses under no structure region. That would be
  filed as an atom gap.

## For the operator
- Two new parameters are proposed, with provisional values for review:
  - `p.curbside_feature_reach` (4.0 m), used by A5 and A7;
  - `p.occlusion_reach` (2.0 m), used by A15.
- A new declared fact is proposed: `fact.owner_or_invitee_of_region` (permit, user_region), used
  by A7.
- The conflict exception of 11.52.130(A) is read through s's path ahead in this batch. A11–A14
  of the earlier batch read the same span with the same atoms. If their coded reading lets a
  road user outside s's path excuse a halt, the two batches should be reconciled toward the
  path-based reading.
- A4 reads (a) "parallel parking is permitted" as every location that is not under (b). The
  15 ft limit therefore applies at every location.

<!-- batch-04 -->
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

<!-- batch-05 -->
# Plan — batch-05 (run full221r-1210-0949, iteration 1)

All 13 nodes pass the validator (`accept`). There are no law-local aggregates, so `aggregates.jsonl` is empty. One gap is recorded, on NRS_484B_267_2f_o2 (see the operator section).

**NRS_484B_250_1** — *Decision:* a driver approaching an intersection yields by not entering it while a vehicle that has already entered from a different highway would come within `p.conflict_clearance` inside `p.conflict_horizon`. "Different highway" is read by checking which highway each approach carrier lies on (`st.on_way`). The section's exceptions lift the duty. The first is an intersection controlled by an uncovered signal head, a stop sign or a yield sign. The second is opposite-direction approach, judged by the carriers' designated directions, combined with a left turn by either vehicle: the subject's turn is read from its declared `int.left_turn`, the other vehicle's from its signal or from a turn already under way. The "except as otherwise provided in subsection 4" carve-out is disposed of as `disjoint` against both NRS_484B_250_4 nodes. *Reason:* subsection 4 applies only where a signal head is installed and uncovered, and those intersections are already outside this section. The words "when the driver of one of the vehicles is intending to or is making a left turn" are carried as written; the node attaches them to the opposite-direction branch only. *Reversal signal:* if 250-4 is ever read to reach intersections without an uncovered signal head, or the left-turn clause is held to qualify the controlled-intersection branch too, the disjoint entries or the exception structure must change.

**NRS_484B_250_2** — *Decision:* this has the same structure as 250-1. The subject is the vehicle on the left, read through `rel.bearing`. The protected vehicle is the one on the right that enters within `p.simultaneous_entry_time` of the subject's own entry; this operationalizes "approximately the same time", and is not a surrogate. The blind scenario masks `kin.heading` alongside `rel.bearing`, because Core can otherwise recompute the bearing. *Reason:* the right-of-way definition (DEF-NRS-484A-210) puts the danger at the point of entry, and the bearing at the subject's entry decides which vehicle is on the left. *Reversal signal:* if Core comes to read "on the right" by approach-carrier geometry rather than instantaneous bearing.

**NRS_484B_253_o1** — *Decision:* a driver already inside the intersection with a declared `int.left_turn` must be at rest, or decelerating by at least `p.conflict_response_deceleration`, whenever an opposite-direction vehicle is in conflict with it. Such a vehicle counts if it is inside the intersection, or close enough that its distance to it is below its speed × `p.yield_critical_gap` ("immediate hazard", operationalized by gap acceptance). The permission clause "having so yielded … may make such left turn" is a `meets_duty` exception with a residue of scope none. *Reason:* the subject is already in the intersection, so its entry cannot be what is judged; holding or slowing is the observable way to grant precedence. *Reversal signal:* if reviewers want the signalling element of the permission to restrict the yield duty itself rather than being left to NRS 484B.413.

**NRS_484B_253_o2** — *Decision:* oncoming drivers must not enter the intersection while a vehicle making a left turn would come within the conflict bound. The duty only arises toward a left turner that (a) had "so yielded", meaning that when its present movement in the intersection began, no opposite-direction vehicle was inside or an immediate hazard; (b) signalled left at some point since occupying its approach carrier; and (c) complied with NRS_484B_413_2 (composed, subject mapped to t). *Reason:* NRS_484B_253_o1 cannot be composed, because it reads the declared intention of its own subject, so "having so yielded" is rebuilt from atoms. *Reversal signal:* if Core allows a composition to reference another road user's intention, or if "so yielded" is read as compliance at every observation rather than at the start of the movement.

**NRS_484B_257_1_o1** — *Decision:* this is a rule-4c act owed at a place before entry. A stop is required at a stop sign; at a yield sign the driver may stop or slow by at least `p.deceleration_resolution`. The place follows the statute's order: the pavement stop line recorded as marking the carrier, otherwise before the crosswalk, otherwise at the carrier's entrance end. The search runs back to the start of the approach or to the driver's previous entry, and conduct before the recording starts is not counted (history_boundary scenario → violated). The exception for a police officer or an operating traffic-control signal lifts the duty. *Reason:* the point "where the driver has a view of approaching traffic" cannot be measured, so it is read as the carrier's entrance end, the point nearest the intersection; "yield" is read as "slowed or stopped", following the next sentence. *Reversal signal:* if sight-distance data become available, or if yield-sign compliance is held to require more than slowing at the place.

**NRS_484B_257_1_o2** — *Decision:* after stopping or slowing on the controlled approach, while moving across or within the intersection, the driver must be at rest or decelerating whenever a conflict exists. A conflict means a through-highway vehicle that has already entered the intersection, or whose distance is below its speed × `p.yield_critical_gap`. If the driver never stopped or slowed, the node is `not_applicable` (branch_1); that failure belongs to 257_1_o1. *Reason:* the words make this yield follow "having stopped". *Reversal signal:* if the yield is held to bind a driver who ran the sign.

**NRS_484B_257_2_o1** — *Decision:* this is the same rule-4c stop or yield as 257_1_o1, but it applies at any intersection with a stop or yield sign at its entrance; the place and act are stated in full here. The reference "in compliance with the manner prescribed in subsection 1" is carried by a `compliance` composition of NRS_484B_257_1_o1. NRS_484B_257_1_o2 is marked `cumulative` no_effect, because subsection 2 restates its own yield. "Although not a part of a through highway" is a residue of scope none: "although" concedes the case rather than restricting it. *Reason:* the validator requires an execution composition for "in compliance with"; restating the manner keeps the duty in force where subsection 1 does not apply. *Reversal signal:* if "although" is read as limiting the subsection to intersections that are not part of a through highway.

**NRS_484B_257_2_o2** — *Decision:* the yield after stopping is owed to vehicles whose approach is governed by no stop or yield sign. "Proceed cautiously" is operationalized only through the yielding the words attach to it (conflict bound plus response deceleration). It is not a surrogate, and no further manner of proceeding is checked. *Reason:* caution beyond the yielding has no observable content the ontology can carry. *Reversal signal:* if a catalogued speed or approach standard for "cautiously" at controlled intersections is admitted.

**NRS_484B_267_1b_o1** — *Decision:* on the immediate approach of an authorized emergency vehicle or a regulatory-agency official vehicle showing a red flashing front lamp, the subject must reach a qualifying position within `p.pull_over_time`. The position must be within `p.pull_over_edge_offset` of the road edge, in a lane with no same-direction neighbour to its right, heading parallel to its carrier, and clear of any intersection. The reference to NRS 484A.480(3) is a definition composition with an `equipment_specification_of_observed_use` abstraction. "Except as otherwise provided in this paragraph" is an exception with a residue of scope none. *Reason:* the edge is read as the roadway edge, so reaching it never requires entering the signed shoulder that the paragraph's other sentence forbids. *Reversal signal:* if "right-hand edge … of a highway" is read as the shoulder's outer edge; in that case the carve-out has effect and must become a lifted case.

**NRS_484B_267_1b_o2** — *Decision:* during the same window, the subject must not drive onto a paved shoulder that carries a `shoulder_use_permitted` regulatory sign and come to rest there. The DEF-NRS-484A-260 exceptions to "stop" (conflict avoidance; officer or device direction) are carried in full. The appended NRS 484B.210(4) list is carried as definitional elements: the vehicle aggregate, the emergency-vehicle, tow-car and bus aggregates, and the sign. *Reason:* the signage is what the condition reads, and none of the listed vehicles need be present. *Reversal signal:* if signage legends with hours or vehicle classes need to be read rather than presumed from the sign's presence.

**NRS_484B_267_1c** — *Decision:* once the immediate approach has lasted `p.pull_over_time`, the subject must be at rest until the approach ends, and must also comply with NRS_484B_267_1b_o1 ("in such position", composed for compliance). There is a `requires`/halt case with halt, drive and creep scenarios, under the purpose `device_instruction`. *Reason:* the emergency vehicle's warning lamps instruct a required stop, and DEF-NRS-484A-255 makes that a complete cessation; "has passed" is read as the end of the immediate-approach bound. *Reversal signal:* if "has passed" must be read as the emergency vehicle being wholly ahead of the subject, rather than the closest-approach bound lapsing.

**NRS_484B_267_2f_o1** — *Decision:* when the emergency vehicle (moving or preparing to move, with a red flashing front lamp) approaches the driver's vehicle, the driver must comply with NRS_484B_267_1a, 1b_o1, 1b_o2 and 1c. These are composed for compliance on the cut-out reference span "as required pursuant to subsection 1 […]". "Preparing to move" is read from the definition in subsection 4: a movement, a visible turn indicator, or a hand signal. *Reason:* "proceed as required pursuant to subsection 1" adds no conduct of its own. *Reversal signal:* if subsection 4's open list ("without limitation") is held to cover indications other than these.

**NRS_484B_267_2f_o2** — *Decision:* when the emergency vehicle stops, the reference "as required pursuant to NRS 484B.607" cannot be composed, because no NRS_484B_607 node is accepted or in this plan. It is carried by a residue, and the validator records a scope gap on f14. Applicability (lamp, at rest, preparing to move, approach) is fully stated; the conduct is not. *Reason:* the conduct is whatever 484B.607 requires, and stating it here would duplicate or guess at that section. *Reversal signal:* the 607 nodes being accepted. Then the residue on f15 must be replaced with `compliance` compositions of NRS_484B_607_1a–1d.

## For the operator

- **Gap on NRS_484B_267_2f_o2, span f14.** No NRS_484B_607 node exists in the accepted set or in this plan, so this node states applicability only and checks no conduct. When the 607 nodes are accepted, replace the f15 residue with four `compliance` compositions (map `{"s":"s"}`) and restore permit/forbid scenarios that turn on 607 conduct.
- **NRS_484B_267_2f_o1 composes NRS_484B_267_1c and both 1b nodes from this same batch.** If any of those nodes is later rejected, 2f_o1 must be revalidated.
- **The NRS_484B_267_1c case purpose was chosen from Core's two options** (`device_instruction`, `standing_or_parking`). `device_instruction` was used because the halt is required by the warning lamps. If the lamps are not to be treated as an instruction, the purpose and its on/off scenarios need revisiting.
- **The 257_2_o1 residue on "although not a part of a through highway" and the 1b_o1 residue on "Except as otherwise provided in this paragraph"** both rest on readings recorded above. They are the two places where a different legal reading would change node structure rather than just parameters.

<!-- batch-06 -->
# Plan — batch 06 (NRS 484B.270(1), 484B.297(1)–(2), 484B.307(2)(a)–(6)(a))

No law-local aggregates (`aggregates.jsonl` is empty). No new concepts, parameters, assumptions, intentions, facts or gaps. Every parameter is in the catalogue.

## Readings shared by several nodes

- **"lawfully" said of another road user** (270-1, 307-2a/3a/4a/5a). `lawful` with scope `every`, applied to a road user other than the subject, would range over library rules that read declared intentions (`int.left_turn`, `int.right_turn`, `int.exit`). Core rejects that as a check defect. So I follow the ontology's provision for this case: lawfulness is read through that road user's place and movement, and is disclosed as `observable_reading`/`status`.
  - Reversal signal: a narrower `lawful` scope whose rules read no intentions.
- **"facing the signal"** (all 307 nodes). The head g "faces" the subject where it governs (`dev.governs`) the carrier the subject approaches the intersection through (`st.lane_enters`). Lanes are taken first; another travel-region kind counts only where the subject occupies no lane entering x. Once the subject is inside the intersection, g is the head that governed its approach at its latest entry. The duty is owed through each such carrier.
- **"yield the right-of-way"** (307 yield nodes). I reuse the NRS_484B_253_o1 mapping. The danger of a crash in DEF-NRS-484A-210 is a closest approach within the conflict horizon to below the conflict clearance. Pedestrian parameters apply when the other road user is a pedestrian; vehicle parameters apply otherwise. The subject yields if it is at rest or decelerating at `p.conflict_response_deceleration`.
- **"adjacent crosswalk"**. A crosswalk is tied to x by relation atoms, never by distance: it must be recorded as marking (`st.entrance_of`) the entrance of a carrier that enters x. A crosswalk across a leg that only leaves x (for example, the exit side of a one-way street) marks no entrance and is not read.
  - Reversal signal: a reviewer shows such crosswalks are common in the corpus maps. That would call for an atom relating a crosswalk to the intersection it serves.

## NRS_484B_270_1 — surrogate

The duty is "shall not intentionally interfere with the movement of a person lawfully riding…". The validator requires one obligation span, so the whole phrase is that span, carried by a surrogate operationalization.

- **Interference** is a conflict with a moving bicycle, e-bike or e-scooter rider r. This reuses NRS_484B_270_7a's mapping: `prim.closest_approach_*` with `p.conflict_horizon` and `p.conflict_clearance`.
- **Intent** cannot be observed. It is bounded by the vehicle not responding: it neither halts nor decelerates at `p.conflict_response_deceleration`.
- **"The driver of"** is an `observable_reading` (agency).
- r is quantified inside the obligation, so with no rider present the duty is met.

Reversal signal: the operator rejects non-response as the surrogate for intent.

## NRS_484B_297_1

The duty: a pedestrian on a lane, or on a roadway or shoulder where it occupies no lane, of highway h, off every sidewalk, with a sidewalk on h within `p.sidewalk_reach`, must not move along that carrier.

- "Upon an adjacent highway" is read as the highway's travel regions. The highway's whole width includes the very sidewalk the law sends the pedestrian to; this is disclosed as a narrowing on the obligation span.
- "Except as otherwise provided in subsection 6" composes NRS_484B_297_6_o1 and _o2 as `exception`, `reads: rule`:
  - Each node's whole applicability is the detour situation in which subsection 6 lets the pedestrian onto the highway.
  - The only case o1 declares, `travel_in_bicycle_lane`, is narrower than that permission. That is why the validator's note about reading o1 as a whole is accepted.
  - I did not use `no_effect` (cumulative) for o2: o2 never applies outside o1's situation, so its witnesses could not make this node applicable.

Reversal signal: subsection 6 gains a case covering the whole detour permission. Then `reads: case` would replace `reads: rule`.

## NRS_484B_297_2

The duty: a pedestrian moving along a lane or shoulder of h, with no sidewalk on h within `p.sidewalk_reach`, must move against the designated direction of each carrier it occupies. This reuses LVMC_11_30_100's mapping, and subsection 6 is composed as in 297-1.

"Facing the approaching traffic" is read through the carrier's direction. No traffic need be present, so I did not claim the traffic aggregate; the validator accepted this.

Reversal signal: the selection role insists that the "traffic" term be claimed.

## NRS_484B_307_2a, _3a, _5a_o2 — yield owed to those within at the onset

The applicability has two cases:
- **(A)** the subject is on an approach carrier whose head shows the indication, or
- **(B)** the subject entered x under that indication and has stayed in x since.

The duty is to yield to others (vehicles and pedestrians; for 3a, pedestrians in an adjacent crosswalk and any traffic in x) that were within their region when g's indication rose and have stayed there since.

- "At the time the signal is exhibited" is read at the onset: the clearing traffic the green finds there. 307-4a omits these words, and that contrast is the reason for this reading.
- Those who enter during the green are protected by 484B.253 and 484B.283.
- A green that rose before the recording began protects no one; history before the recording is not counted.
- Branch scenarios separate an entry before the onset from an entry after it.
- In 2a, "unless another device … prohibits … turns" qualifies only the permission. It is a residue with scope `none`.
- In 3a, the "advised that…" sentence is advisory and recorded as a residue.

Reversal signal: the operator reads "at the time … exhibited" as "while exhibited". Then the past-operator condition is dropped and the duty becomes continuous, like 4a_o2.

## NRS_484B_307_4a_o1 / _o2

- **o1.** "May proceed only in the direction indicated" confines the conduct to that direction, so it is a duty. It is judged at the observation the subject leaves x after entering under a turn arrow alone, on `drv.motion.heading_change_since_entry`: left ≥ `p.turn_heading_min`, right ≤ −`p.turn_heading_min`, U-turn ≥ `p.u_turn_heading_min`.
- **o2.** The yield duty, continuous: to pedestrians in an adjacent crosswalk and to traffic within x at the judged observation.

Reversal signal: a gate asks for an `occasion` on the heading-change judgement.

## NRS_484B_307_5a_o1 / _o2

- **o1.** "Must not turn right or left": once the subject has entered under the straight arrow alone, the magnitude of its heading change since entry stays below `p.turn_heading_min`. This is judged while it is in x and when it leaves.
- **o2.** As described for 2a above.

## NRS_484B_307_6a

A vehicle that has stayed on an approach carrier since the head governing it showed a steady circular yellow alone must not enter x at an observation where that head shows circular_red. The warning words are recorded as a residue. The red is read on the same head.

Reversal signal: the operator wants a red arrow following a yellow arrow covered here rather than under a yellow-arrow provision.

## For the operator

- 270-1 is a surrogate: its verdicts are evidence of conduct, not a legal finding of intent.
- `lawful` cannot be applied to another road user while the library holds intention-reading rules. Every "lawfully" about another road user in this batch is therefore an `observable_reading`.
- No atom ties a crosswalk to the intersection it serves other than through the entrances it marks. A crosswalk across a one-way leg that only leaves x is therefore outside the adjacent-crosswalk reading in 307-2a, 3a, 4a_o2 and 5a_o2.

<!-- batch-07 -->
# Plan — batch-07

No law-local aggregates (`aggregates.jsonl` is empty). Every atom, concept and parameter comes from the catalogue; there are no parameter proposals, gaps or new concepts.

**NRS_484B_307_7a_o1 — flashing yellow arrow: movement only, cautiously.** Decision: judge the movement when the subject leaves the intersection, using its heading change since entry against the turn and U-turn thresholds and the arrow read at entry. "Other such movement as is permitted by other signal indications displayed at the same time" is a meets-duty exception, read inline: a circular green permits straight and either turn, and an arrow permits its own direction. "Cautiously" is operationalized by the traffic-conflict technique: at entry, no traffic member approaches the subject within the conflict horizon to below the conflict clearance. Reason: the arrow, the movement and the caution are all observable at the entry and exit. The other indications are on the same heads, so no composition is needed. Reversal signal: if the library gains a node stating what a circular green permits, replace the inline reading with a composition. If cautiousness is judged differently elsewhere, for example by speed at entry, adopt that operationalization.

**NRS_484B_307_7a_o2 — flashing yellow arrow: yield to pedestrians.** Decision: a yield duty bounded by the pedestrian-crossing conflict clearance and horizon. It protects pedestrians in the intersection or in a crosswalk marking an entrance to it. Their lawfulness is read through place, as a status observable reading. The duty is met by being at rest or by slowing at the conflict-response deceleration. Reason: the right-of-way definition speaks of proximity giving rise to the danger of a crash, and the catalogue's closest-approach concepts with conflict conventions are the sanctioned reading. Reversal signal: if the validator demands that lawfulness of pedestrians be composed from their rules, compose the pedestrian device-instruction rules instead.

**NRS_484B_307_7a_o3 — flashing yellow arrow: yield to other traffic.** Decision: the same shape as o2, but over traffic members within the intersection and with the vehicle conflict parameters. Reason: the words split the two protected classes. Reversal signal: the same as o2.

**NRS_484B_307_8a_o1 — steady red alone: stop before the mark.** Decision: an approach duty under the ontology's approach convention. The event is the subject's footprint entering the place P while red alone governs its carrier. P is a stop line marking the carrier, else the crosswalk marking its entrance, else the intersection. The act is a halt short of P within the stop-point tolerance. The search runs back to the approach start or the previous event, and history before the recording is not counted. Reason: the words order the places, with the sign or marking stating where the stop is made. Reversal signal: if the place order should put the crosswalk before a stop line placed beyond it, swap the order in the place reading.

**NRS_484B_307_8a_o2 — steady red alone: remain stopped.** Decision: a `requires` case `remain_stopped_on_red`. It applies from the halt for as long as red alone governs and the subject stays on the carrier. Exceptions are composed from paragraph (c) (case `turn_on_red`) and paragraph (d) (case `proceed_after_two_cycles`), each read by case. Reason: the words name both paragraphs as exceptions, and both are permissions with observable situations. Reversal signal: if paragraph (d) turns out to be intended as a separate statute rather than the "(d)" the cross-reference names, the composition still stands because the reference carries its id.

**NRS_484B_307_8c — turn on red: yield, with a `permits` case.** Decision: an obligation node. Its applicability is the turn-on-red situation: stop rule complied with since the halt; rightmost lane with a declared right turn onto a two-way or right-bound one-way street; or leftmost lane of a one-way with a declared left turn onto a left-bound one-way. Its duty is to yield to pedestrians and traffic proceeding as directed by the signal, read through the green or walk indication governing their place. Case `turn_on_red` permits proceeding. Reason: the paragraph both permits and binds; the permission is the exception the remaining-stopped rule reads. Reversal signal: if declared intentions are unavailable in traces, the turn direction must be read from the heading change after entry instead.

**NRS_484B_307_8d — two-cycle permission for small vehicles.** Decision: a permission node with case `proceed_after_two_cycles`. Its conditions are: stop rule complied with; the subject waited at rest while a green rose on the other approaches more times than the literal count; its own red alone held throughout; no applicable no-turn sign is broken; and it yields. The cause of the signal not changing (malfunction or non-detection) is read through its outcome. Reason: causes of device behaviour are unobservable, and green rises on cross approaches bound complete cycles. Reversal signal: if signal phase data becomes observable, count cycles from the phase record.

**NRS_484B_307_8e — no cutting through property to avoid the red.** Decision: forbids the event of entering a travel region of the intersecting highway, not governed by red, from a driveway or from off-highway ground. This applies after facing red alone and without passing through the intersection. The purpose "to avoid the red signal" is a purpose observable reading through that conduct. "Street" carries the within-city-limits assumption. Reason: the act and the circumvention are both observable. Reversal signal: if the city-limits assumption is judged over-narrow, drop it and read "street" as any highway.

**NRS_484B_307_9a_o1 — steady red with green arrow: movement only.** Decision: the movement must match a displayed green arrow, judged at exit as in 7a_o1. Paragraph (b) is composed as an exception by case. The advisory sentence is a residue. Reversal signal: none expected.

**NRS_484B_307_9a_o2 — steady red with green arrow: yield.** Decision: yield to pedestrians in an adjacent crosswalk and to traffic in the intersection, with lawfulness read through place. Reversal signal: the same as 7a_o2.

**NRS_484B_307_9b — two-cycle permission against the arrow.** Decision: a permission node with case `proceed_after_two_cycles`. It carries the stop-at-place condition inline, because the paragraph states its own stop. The movement must be straight or opposite to the arrow, and the other conditions follow 8d. Reason: the paragraph's stop is not the 8(a) duty, since the signal differs. Reversal signal: if a library rule states the stop for red-with-arrow, compose it as compliance instead.

**NRS_484B_300_1 — obey official traffic-control devices.** Decision: compliance with every rule of the run that declares purpose `device_instruction` (rule set `lawful`, scope purpose). The obligation words are cut three ways: "to disobey the instructions" is the obligation (element), "of any official traffic-control device" carries the rule set, and "placed in accordance with…" is a condition read through the device's presence (status observable reading). A police officer directing traffic at the subject's place lifts the duty. Paragraphs 8(d), 9(b) and 12(a) are composed as case exceptions. The other cited paragraphs are no-effect: cumulative for vehicle duties, disjoint for pedestrian ones. The node declares no purpose itself, so it does not read itself. Reversal signal: if the purpose set proves too narrow, for example if sign rules do not declare the purpose, extend the set.

## For the operator

- All twelve nodes are `accept` from the validator. Every obligation node declares purpose `device_instruction`, and each carries the `purpose_device_instruction_on`/`_off` scenario pair. 8(a) remaining-stopped also carries the halt/drive/creep triple for its `requires` case, and 300-1 carries the witness pairs for all its no-effect entries.
- Readings of condition and exception spans are written directly into applicability and obligation, not as reading narrowings. This covers "facing the signal" as the head governing the subject's carrier, the 8(a) place order, the other-indication permissions in 7(a), and the cycle counting and cause-of-no-change in 8(d)/9(b). The validator rejects narrowings on spans that decide applicability.

- NRS-484B-307-11 is cited by 300-1's reference but has no node in the library; it is not composed and not listed as no-effect.
- Lawfulness of pedestrians and other traffic in 7a, 8c, 8d, 9a and 9b is read through place or the indication governing it (observable reading, status), not by composing their rules.
- The permissions in 7a granted by other indications at the same time are read inline from the indication itself.
- "Street" in 8(e) reuses the within-city-limits assumption.
- The 8(a) place order is stop line, then crosswalk, then intersection edge.
- Complete cycles in 8(d) and 9(b) are counted from green rises on the other approaches.

<!-- batch-08 -->
# Plan — batch 08

Ten nodes across NRS 484B.310(1), 484B.440(1)–(2) and 484B.450(1)(a)–(f), plus 450(3). No law-local aggregates (`aggregates.jsonl` is empty). No new concept records. One new assumption (`asm.local_ordinance_greater_hydrant_distance`) and one parameter proposal (`p.curbside_feature_reach`). The validator returns `accept` for every node.

## Nodes

**NRS_484B_310_1** — flashing red: stop before the nearest crosswalk, at a marked limit line, or else before the intersection. This is a stop-before-event duty. The search runs back from s's entry into the intersection and ends at the approach start or at the previous entry. A halt found is compliant. Reaching an end with no halt is violated. Reaching neither end is unknown. A pavement-marked stop line and the crosswalk marking the carrier's entrance are both acceptable stopping places. Only where neither marks the carrier, and the source's entrance lists are complete, is the place the intersection's edge. "Used in conjunction with an official traffic-control device" is read from the presence of the signal head (observable_reading, status). The subject is the traffic and vehicle aggregates ("vehicular traffic"). *Reason:* the text fixes the place of the stop and the event it must come before. *Reversal signal:* if a stop line that a sign indicates, rather than one marked on the pavement, should count as a "limit line when marked", add sign-marked lines to t8.

The clause "the right to proceed shall be subject to the rules applicable after making a required stop" is carried as a `reference` span with one residue of scope none. I first planned it as a second node (o2) with `rule_sets required_by halt` on that span. The validator refuses rule_sets on a reference span: a reference must name nodes to compose or mark `no_effect`. The clause names no rule. Each rule that governs proceeding after a stop already binds through its own node. *Reversal signal:* suppose a library node turns out to govern proceeding after a stop at a stop sign, and its words don't reach a flashing-red stop by themselves. Then this residue should become a composition of that node, restricted to the flashing-red stop.

**NRS_484B_440_1_o1** — outside business and residence districts, don't stop, park or leave a vehicle standing on the roadway when it's practicable to halt off it. Any halt (`drv.motion.at_rest`) is forbidden unless it falls under one of DEF-260's exceptions for "stop". Those exceptions (conflict with other traffic, a police officer's direction, a device's direction) are carried whole on a5. I claim the traffic aggregate for "other traffic" even though the section's text doesn't use the word. The definition brings it in, and the validator accepts it. "Practicable" is operationalized as a shoulder of the same highway lying within `p.offroad_refuge_reach`. The district condition uses the existing `asm.in_business_or_residence_district`, read as false. "The paved or main-traveled part" is read as `st.roadway`. Subsection 2 (vehicle disabled) is two exception spans that lift the duty through `ru.disabled`. "Whether attended or unattended" is a residue of scope none. *Reversal signal:* if practicability should also need the shoulder to be wide enough or free, add a width or occupancy reading to the operationalization.

**NRS_484B_440_1_o2** — "in every event", leave an unobstructed width opposite a standing vehicle for free passage. The node applies to a vehicle standing on the roadway outside the districts. The clear width on at least one side must be at least `p.free_passage_width`. Each side is measured to the road edge (`prim.region_lateral_offset` less half of `kin.extent` width) and to any road user abreast (`rel.longitudinal_overlap`, `rel.bearing`, lateral component of `rel.surface_gap`). *Reason:* "unobstructed width ... for the free passage of other vehicles" is a clearance beside the body. *Reversal signal:* if fixed obstacles that aren't road users must also count as obstructions, the ontology needs an obstacle region for this to read.

**NRS_484B_440_1_o3** — a clear view of a stopped vehicle from 200 feet in each direction. When a non-excepted halt is on the roadway, `st.sight_distance` at s's place must be at least the literal 200 ft. Where the source gives one value for the place, it is read for both directions. *Reversal signal:* if the source starts giving sight distance per direction, read the minimum of the two.

**NRS_484B_450_1a … 1f** — don't stop, stand or park on a sidewalk, in front of a driveway, within an intersection, near a hydrant, on a crosswalk, or within 20 ft of a crosswalk. All six share one obligation: s is not at rest. There are four exceptions, each of kind meets_duty:
- conflict with the traffic aggregate, through in_path_ahead within the queue gap or a closest approach inside the conflict thresholds;
- "in compliance with law", as `rule_sets required_by halt`;
- a police officer's stop direction;
- a stop sign or a red / red-arrow / flashing-red head governing s's carrier, with s at the stopping place that device fixes.

Clause by clause:
- **(a)** sidewalk: `rel.occupies st.sidewalk`. The "except as provided in subsection 3" span and subsection 3 itself are residues of scope none. Bicycles, e-bikes and e-scooters are already outside the vehicle aggregate under DEF-484A-320.
- **(b)** in front of a driveway: s overlaps the entrance, or is abreast of it along an occupied carrier (`prim.region_gap_along` = 0) within `p.curbside_feature_reach`. This parameter is a new proposal, on the same convention as earlier batches; its value is in `param_proposals`.
- **(c)** within an intersection: occupancy of `st.intersection`.
- **(d)** two branches. Within the literal 15 ft of a hydrant where parallel parking is permitted: no prohibiting sign or curb zone, and no angle-parking sign governing a space s occupies. Or within the literal 20 ft where an angle_parking sign governs s's space, and the trace declares the new `asm.local_ordinance_greater_hydrant_distance`.
- **(e)** crosswalk occupancy, marked or unmarked.
- **(f)** within the literal 20 ft of a crosswalk, by `st.region_geometry`.

*Reversal signal:* if the library adds a case for railway or lane-control halts, it is picked up through the "law" exception with no change here.

## For the operator

- **310(1) now has one node, not two.** The "right to proceed ... subject to the rules applicable" clause is a residue (scope none), because the validator refuses rule_sets on a reference span. Check whether any stop-sign-after-stop rule in the library fails to reach flashing-red stops by its own words. If one does, the residue should become a composition.
- **The `history_boundary` scenario for 310 expects `violated`.** The recording starts upstream of the stopping zone, so the search reaches the approach start. The validator only admits an `unknown` witness when an atom is masked, so the "search reaches neither end" case isn't represented as a scenario. It is stated in the obligation text.
- **I claim the traffic aggregate (DEF-285) in 440 o1/o3** for the "other traffic" exception that DEF-260 brings in.
- **Several readings now live only in justifications.** The validator refuses narrowings on condition and exception spans, so I removed them. They cover: "when marked" = a pavement-marked stop line; "in front of" = abreast within the curbside reach; "parallel parking permitted" = no prohibition and no angle-parking governance; the device-direction exception limited to stop signs and red / flashing-red heads; "paved or main-traveled part" = roadway; "temporarily" in 440(2) not read.
- **Two new names need review:** `asm.local_ordinance_greater_hydrant_distance` and `p.curbside_feature_reach` (its proposed value and source are in the 450(1)(b) node).

<!-- batch-09 -->
# Plan — batch 09 (NRS 484B.450(1)(g)–(n))

These eight nodes share one duty: a vehicle shall not stop, stand or park at a listed place, with four `meets_duty` exceptions. Because the halt is prohibited, "stop" takes DEF-NRS-484A-260 (any halting). Stand and park are both kinds of halting. So the obligation reduces to `drv.motion.at_rest` and needs no passenger or loading carve-out. The exceptions are read the same way in every node, reusing the sibling mapping indexes:

- **Conflict with other traffic:** a queue directly ahead, or a closest-approach conflict with the `traffic` aggregate.
- **Compliance with law:** `required_by` with `halt` for `s`.
- **Police officer's direction:** a stop indication from a `police_officer` that governs s's region.
- **Official traffic-control device:** a stop sign, or a red indication, governing an approach to an intersection while s is at its stop point.

Each node carries `purpose standing_or_parking` with its halt/move scenario pair. `aggregates.jsonl` is empty: every term resolves to an admitted aggregate or an ontology atom. All eight nodes print `accept`.

**NRS_484B_450_1g (approach to a roadside signal)**
- **Decision:**
  - The place is within the literal distance of a signal head whose `dev.mounting` is `roadside` and which lies ahead along the designated direction of the carrier s occupies.
  - "Traffic-control signal" follows DEF-290 (alternately directs stop and proceed). It therefore takes traffic, pedestrian and railway-crossing heads, but not lane-control signals.
- **Reason:** "upon the approach to" describes position on the carrier relative to the head, not s's heading. "located at the side of a highway" is exactly what `dev.mounting` records.
- **Reversal signal:** reverse this if a reviewer or source reads "approach" as a measured approach zone ending at a stop line, or reads DEF-290 as covering lane-control signals.

**NRS_484B_450_1h (safety zone)**
- **Decision:**
  - The "adjacent curb" is a road edge on the zone's own side of the highway, with no centre line between them.
  - "Between" means s is abreast the zone, with the zone and the curb on opposite sides of s.
  - "Points on the curb opposite the ends" are reached with a Euclidean combination: the along-carrier gap beyond the zone's end, plus the ground distance to the curb, within the literal.
- **Reason:** the ontology has no "curb point opposite" atom. The along-gap and lateral offsets compose it without reading a gap as a distance.
- **Reversal signal:** reverse this if scenes record safety zones with no road edge on their side, such as medial islands with curbs on both sides. In that case the adjacency rule picks the wrong edge.

**NRS_484B_450_1i (railroad)**
- **Decision:**
  - The place is within the literal distance of a `st.railway_track` of kind `railroad`. Streetcar tracks are excluded by DEF-200.
  - The device exception adds `dev.railway_signal_or_gate` (lights flashing, or gate lowering, down or raising) to the sibling's stop-sign and red-signal reading.
- **Reason:** this is a deliberate departure from rule 7's reuse of the 1a index. DEF-145 names devices "placed ... by a public authority or railroad". At this place the halt a device most often commands is the railroad's own crossing signal. Without it, a driver stopped short of the track for flashing lights would be read as violating.
- **Reversal signal:** reverse this if the library gains a rule that requires a halt at active crossing devices. That halt would then arrive through `required_by` (s6), and the railway device could be dropped from s8 to restore the shared index.

**NRS_484B_450_1j (fire station entrance)**
- **Decision:**
  - Two places:
    - near the `st.fire_station_entrance`, within the first literal;
    - on the opposite side of the highway, within the second literal of that same entrance.
  - "Opposite side" means the highway's centre line lies between s and the entrance across s's heading.
  - DEF-190's private-ownership condition on "driveway" is not carried.
- **Reason:** the atom names the station's own driveway entrance. Requiring private ownership would leave publicly owned stations unprotected, which the words do not do.
- **Reversal signal:** reverse this if the scenes record highways without centre-line regions. The opposite-side test would then be undecidable, and a road-edge-based side test should replace it.

**NRS_484B_450_1k (excavation or obstruction)**
- **Decision:**
  - "Alongside or opposite" means a zero along-carrier gap to any `st.obstruction` on the same highway.
  - The standard "would obstruct traffic" is operationalized as the lateral clearance between s's body and the object being below `p.free_passage_width`. This is not a surrogate, and a `reading` narrowing records that only that width is read.
  - "traffic" in the standard is not claimed as an aggregate.
- **Reason:** the halt is judged on its geometry whether or not traffic comes.
- **Reversal signal:** reverse this if case law or a reviewer requires actual traffic to be impeded, or requires the width on the far side of the object to count. That would need the `traffic` aggregate and a different concept.

**NRS_484B_450_1l (double parking)**
- **Decision:**
  - The "vehicle stopped or parked" is another member of the vehicle aggregate, at rest under DEF-255's plain cessation of movement (not DEF-260's prohibited stop). It stands within `p.pull_over_edge_offset` of a road edge.
  - s is "on the highway side" when all three hold:
    - it overlaps that vehicle longitudinally;
    - it lies on the side away from that edge;
    - the lateral gap between them is below `p.free_passage_width`.
- **Reason:** the gap bound keeps a vehicle across the roadway from counting as "on the highway side".
- **Reversal signal:** reverse this if the scenes show vehicles stopped well off the edge, such as on a wide shoulder, being missed by the edge-offset test.

**NRS_484B_450_1m (bridge, elevated structure, tunnel)**
- **Decision:** the place is any overlap with `st.elevated_structure`, whose contract includes tunnels carrying the roadway. Both spans read the same atom.
- **Reason:** the atom's contract ("bridge, viaduct or tunnel carrying the roadway") covers every structure the words name.
- **Reversal signal:** reverse this if the ontology splits tunnels from elevated structures, or if a tunnel not carrying a highway appears.

**NRS_484B_450_1n (driveway, postal exemption)**
- **Decision:**
  - The place is within the literal distance of a `st.driveway_or_alley_entrance` of kind `driveway`, `private_road` or `property`. Alleys are excluded; public and private both count.
  - Subsection 2 lifts the duty for an `ru.official_vehicle` of kind `postal`, within the vehicle aggregate, when `fact.on_official_business` is declared true.
  - "Except as otherwise provided in subsection 2" is a `lifts_duty` exception carried as a scope-`none` residue, because its content is carried on s15 and s16.
- **Reason:** official business is not observable, so it is read as a declared fact rather than inferred from livery.
- **Reversal signal:** reverse this if the scene source cannot declare that fact. Postal vehicles would then always be read as non-exempt, and the exemption would need an observable reading of postal service.

## For the operator

- All eight nodes validate as `accept`. No parameter proposals, gaps or law-local aggregates were needed, and every parameter is already in the catalogue.
- Three choices deserve a reviewer's eye:
  - **1i:** the railway crossing device is added to the shared device exception. This departs from the sibling index.
  - **1k:** "would obstruct traffic" is read as a free-width test with no actual traffic required.
  - **1n:** the postal exemption depends on the scene source declaring `fact.on_official_business`. Without that declaration, postal vehicles are judged like any other.
- The 1a and LVMC 11.52.130(A)(11) mapping indexes were reused verbatim for the exception spans everywhere except 1i's device span.

<!-- batch-10 -->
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

<!-- batch-11 -->
# Plan — batch 11 (eight Nevada lines, ten nodes)

All ten nodes accept by the validator. `aggregates.jsonl` is empty: every class the text names is one of the admitted aggregates (vehicle, motor_vehicle, passenger_vehicle, bus, taxicab, pedestrian, traffic).

## Nodes

**NRS_484B_507_1 (freight curb loading zone, with 507(2)).** One node for both subsections: the duty applies to a vehicle on a curb zone of kind freight_loading, provided the trace declares the new assumption `asm.freight_loading_zone_hours_in_effect`. The vehicle must not be at rest. The excepted halts are the DEF-NRS-484A-260 exceptions, carried whole with the word "stop" (avoiding conflict with traffic; obeying an officer, a stop sign, a red signal or an active railway signal/gate); expeditious loading of materials (a door open within a `p.commercial_loading_dwell_time` window, with the vehicle not at rest throughout it); and passenger loading under subsection 2. The passenger exception is lost when a motor vehicle carrying materials (new fact `fact.transporting_materials`) is off the zone and has s in its path ahead within the new `p.curb_zone_approach_reach`. Why: subsection 2 only widens the exception of subsection 1, so it cannot stand alone. Reverse if: the corpus gets an observable for freight versus passenger loading, or a zone-hours contract replaces the assumption.

**NRS_484B_510 (restricted parking zone).** The node covers a vehicle on a curb zone of kind restricted_parking. "The purpose to which parking is restricted" is read as the structured conditions of the parking_restricted zone sign holding for s (`prim.conditions_hold`). A waiting vehicle's purpose gets the same reading, applied to that vehicle. Why: the sign's legend is the only observable statement of the restriction. Reverse if: zones are recorded with restrictions that are not on a sign.

**NRS_484B_513 (bus/taxicab in business district).** Covers a bus or taxicab on a highway, with `asm.in_business_district` reused. Allowed halts: a bus on a bus_stop zone, a taxicab on a taxicab_stand zone, the DEF-260 exceptions, and an expeditious passenger halt. That passenger halt must itself comply with every standing-or-parking rule engaged (`lawful`, scope purpose `standing_or_parking`). The node does **not** declare the `standing_or_parking` purpose itself. Declaring it would make its own exception quantify over itself, which is a self-reference. Reverse if: the rule-set operator gains an "other than this rule" form, in which case declare the purpose.

**NRS_484B_517 (bus stops and taxicab stands).** Covers a vehicle on a bus_stop zone that is not a bus, or on a taxicab_stand zone that is not a taxicab. "Officially designated and appropriately signed" is read as the zone being present in the source (status). The passenger-vehicle loading exception is lost when a bus or taxicab off the zone has s in its path ahead within `p.curb_zone_approach_reach`. Reverse if: the map distinguishes signed from unsigned stops.

**NRS_484B_557_o1 (stop 15–50 ft before a stop-sign railroad crossing).** This is an approach/history-bound duty. The trigger is s entering a railroad crossing from a carrier governed by a stop sign. The act is a halt on that carrier with body-to-crossing distance between 15 ft and 50 ft (literals), crossing ahead. The search runs back to the approach start or to the previous entry. Where the recording starts inside the zone, the verdict comes from the recording alone (history_boundary → violated). No atom ties a sign to a crossing, so the sign counts as the crossing's only when its carrier is recorded as entering no intersection. A stop sign for a junction beyond the tracks is therefore not read as the crossing's. This choice is in the element justification; a narrowing on a condition span is not allowed. Reverse if: the ontology gains a device-to-crossing relation.

**NRS_484B_557_o2 (proceed only with due care).** "Afterward" (span e6) points back to the stop defined in span e5, with all its qualifications. So the duty applies only at an entry preceded by a halt inside the band since the approach start. Due care is a surrogate: no rail vehicle approaching within `p.conflict_horizon` to below `p.conflict_clearance`. Reverse if: a rail-approach-warning contract or a sight-distance contract becomes available.

**NRS_484B_560_3_o1 (keep right when stopping is required at a railroad crossing).** "When stopping is required" is `required_by` (who s, conduct halt). "At a railroad crossing" reuses the existing `p.crossing_queue_reach` mapping. "As far to the right as possible" means the rightmost lane of s's direction (with intrusion tolerance), or a lane whose right neighbour is occupied abreast. "The driver" is claimed as the vehicle aggregate and read through the vehicle's motion; the validator accepted this. Reverse if: the validator or a reviewer requires `ru.subject` for a bare "the driver".

**NRS_484B_560_3_o2 (do not form two lanes).** Under the same trigger, no other member of the traffic aggregate at the crossing is abreast of s. The exception (lifts_duty) applies where the highway carries four (literal) lanes, each with a painted marking. The blind scenario masks `rel.longitudinal_overlap` together with `kin.extent` and `rel.surface_gap`, so that Core cannot recompute it. Reverse if: "two lanes of traffic" is read as a lane count instead of side-by-side queuing.

**NRS_484B_560_7a (fail to completely cross the tracks).** The node judges a halt made while s has not yet completely crossed a railroad track. "Completely cross" uses the §8 definition: `prim.region_gap_along` of at least 15 ft (literal), with the track behind. The halt counts only when it has one of the two listed causes. Insufficient space: a road user in s's path ahead within `p.queue_standstill_gap`. Insufficient undercarriage clearance: s recorded as `ru.disabled`. The undercarriage cause is read through its outcome, so a breakdown on the tracks recorded as disabled is also caught. The validator does not allow a narrowing on a condition span, so this is disclosed here. A halt with neither cause (for example for a lowered gate) does not violate this node. Reverse if: the source records hang-ups separately from breakdowns.

**NRS_484B_603_1 (duty to decrease speed).** The duty applies in any of the listed situations: approaching or crossing an intersection; within `p.curve_approach_reach` of a curve; near a crest (reused mapping); a narrow lane (`p.narrow_lane_width`), a narrow_highway sign, or winding curvature; a pedestrian or traffic hazard; adverse weather or surface. In those situations s must comply with NRS_484B_600_1a (composition, as compliance) or be decelerating beyond `p.deceleration_resolution`. "In compliance with legal requirements and the duty of all persons to use due care" describes who is protected. No contract observes that, so every road user counts. The span is carried by the composition, and this reading is disclosed here because the validator rejected a narrowing on it. "Is lower than the prescribed limits does not relieve" is a residue with scope none. Reverse if: NRS_484B_600_1a is re-planned so that it no longer carries the collision-avoidance bound.

## Notes

- The DEF-NRS-484A-260 element ("stop/stand/park" when prohibited) is the same in 507, 510, 513 and 517. Its conflict exception ranges over any road user, because the traffic aggregate is not admitted for those laws.
- The `standing_or_parking` purpose is declared by 507, 510 and 517, each with the required halt/move purpose scenarios. It is not declared by 513 (see above).
- New parameters: `p.curb_zone_approach_reach` (m), `p.curve_approach_reach` (m), `p.narrow_lane_width` (m). New assumption: `asm.freight_loading_zone_hours_in_effect`. New fact: `fact.transporting_materials` (kind duty, subjects user).

## For the operator

- 513 leaves out the `standing_or_parking` purpose on purpose, to avoid self-reference in its own `lawful` exception. If Core excludes the calling rule from `lawful`, add the purpose to 513 together with its halt/move scenarios.
- The three proposed parameter values (15 m, 65 m, 3.0 m) come from the cited design conventions. They are proposals for calibration, not law text.
- The 557 sign-to-crossing reading (carrier entering no intersection) and the 560-7a "disabled" reading are two choices that would most affect verdicts on real traces. Both are disclosed above.

<!-- batch-12 -->
# Plan — batch 12

## NRS_484B_627_2 (NRS 484B.627(2))

**Decision.** This is one node with one binder, `s`, of the admitted aggregate `DEF-NRS-484A-320::vehicle`. It applies while `s` is at rest (`drv.motion.at_rest`) with its footprint on a roadway (`rel.occupies`, `st.roadway`). It is violated where a member `b` of the traffic aggregate (`DEF-NRS-484A-285::traffic`) is impeded or blocked by `s`. That member must be on a highway, since the definition says "using any highway", and `s` must lie in `b`'s path ahead (`drv.interaction.in_path_ahead` of `b` and `s`).
- **Impede:** `b` closes on `s` to a conflict, meaning it comes within `p.conflict_horizon` to a closest-approach distance below `p.conflict_clearance`.
- **Block:** after such an approach, `b` has been held behind `s` since, at a body gap of at most `p.queue_standstill_gap` (a past `since`).

If no such road user exists, the rule is compliant, including when `s` is alone in the scene.

**Exceptions.** Both are `lifts_duty`, so when either holds the rule does not apply.
- **"necessary for safe operation"** (s7) is operationalized by three conditions:
  - a traffic member is held in `s`'s own path ahead at queue spacing; or
  - a traffic member ahead of `s` (by `rel.bearing`, longitudinal component) closes on it to a conflict; or
  - `s` is recorded disabled.

  The conflict is taken only from road users ahead. Without that restriction, the very vehicle `s` impedes from behind would excuse the stop.
- **"in compliance with law"** (s8) is the rule-set operator `required_by halt s`.

**Purpose.** The node declares `standing_or_parking`, because the words constrain where a vehicle may come to rest. It declares no cases.

**Reason.** "bring … to a complete stop" maps to `drv.motion.at_rest`, whose contract quotes "complete cessation from movement". "stop" has two definitions (DEF-NRS-484A-255 and DEF-NRS-484A-260), and the plan does not choose between them:
- Both describe the halt as cessation of movement.
- DEF-260's exceptions are contained in the law's own exceptions. Avoiding conflict with other traffic falls under "safe operation", and complying with an officer's or a device's directions falls under "in compliance with law".

So the verdict is the same under either definition. The stop is judged at every observation while the vehicle is at rest. This is disclosed as a reading on s3, so that a halt which starts blocking traffic after it began is judged when it blocks.

**Reversal signals.**
- The operator selects DEF-260 and wants its exceptions composed separately from s7 and s8.
- A labelled recording shows a vehicle held behind a halted `s` where the gap or bearing reading disagrees with the label.
- The operator reads "safe operation" more broadly than the contracts carry, for example to include an obstruction on the path ahead. Narrowing the exception is not permitted on an exception span, so that would need an added factor in the operationalization: `st.obstruction` with a region bound ahead.

## For the operator

- **Ambiguous "stop".** The table leaves "stop" unresolved (DEF-NRS-484A-255 vs DEF-NRS-484A-260). As explained above, the node's verdict does not depend on which applies. If the run resolves it, no remapping is needed.
- **Reading of "necessary for safe operation".** It is read through two things only: conflicts with traffic ahead, and the vehicle being unable to move under its own power (`ru.disabled`). Other hazards, such as an obstruction or a road-surface defect, do not excuse the stop under this plan.
- **"normal and reasonable movement".** This is read only through traffic that closes on, or is held behind, the halted vehicle in its own path. Traffic that passes in an adjacent lane without closing on it is not impeded.
- **The `required_by halt` exception.** It is decided only as completely as the library's `requires` cases. If the run declares the set incomplete, the node reports unknown wherever that exception could decide the verdict.
