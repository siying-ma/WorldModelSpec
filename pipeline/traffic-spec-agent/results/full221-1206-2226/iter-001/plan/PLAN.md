<!-- batch-01 -->
# Plan — batch 01 (iteration 1)

Eight laws, ten nodes, five concept records. Every record passes the validator. One node,
`LVMC_11_16_020`, has an `atom` gap, so it will not be coded until the gap is resolved. No law-local
aggregates (`aggregates.jsonl` is empty).

## Concepts proposed

- `drv.motion.at_rest` comes from DEF-NRS-484A-255 ("complete cessation from movement"). Speed is
  read against a resolution tolerance. The table lists "stop" in 11.12.070(A) as ambiguous between
  DEF-NRS-484A-255 and DEF-NRS-484A-260. Each of those definitions states its own scope ("when
  required" / "when prohibited"). The stop here is required, so 255 applies by its own words, and no
  choice between the two is made. Reversal: the operator's precedence names 260 for this law.
- `drv.position.enters_region` is the entry event: occupancy of a region that the caller passes as a
  formal rises at this observation.
- `drv.interaction.follows` means the road user is directly behind another in the same lane, with
  headings aligned and nobody between them. Nodes of 11.12.080(A) and 11.12.080(B) both use it.
- `drv.road.yield_controlled_carrier` means a stop sign, a yield sign or a flashing-red head governs
  the carrier.
- `drv.road.priority_way_at` (intersection x, highway h): no carrier of h that enters x is
  yield-controlled, and some carrier of another way that enters x is. This is how the devices show
  a through highway (DEF-NRS-484A-275: given the right-of-way, entrances yield "in obedience to
  either an authorized stop sign or a yield sign, or other official traffic-control device"). The
  through-highway reading is shared by 070-A, 070-B and 040. It is a concept with region formals,
  never a region the concept finds for itself. Reversal: the operator wants through-highway status
  carried as a map-record fact or an assumption instead of read from the devices.

## Nodes

**LVMC_11_12_070_A_o1 (stop at the entrance).** One of two obligations in (A). The text says "as
required by this Code" and names no rule, only the Code as a whole. So it is a `required_by halt`
rule-set on the subject: at an entrance to a through highway, wherever some rule requires the
subject to be at rest, it is at rest. The words fix the timing by reference to the Code, so this is
not the approach-search convention. The node reads a rule-set operator, so it declares no
`requires` case. Risk: `requiredBy` stays unknown until the library has a rule that declares a
`requires halt` case, for example a stop-sign rule. The forbid and permit witnesses depend on one.
Reversal: the gate reports the witnesses undecidable because no such case exists in the library.

**LVMC_11_12_070_A_o2 (yield on entering).** Judged at the subject's entry into x from a
yield-controlled carrier, with some highway h the priority way at x. Yielding means not entering
while either of these holds:
- (a) a vehicle that came from a carrier of h is still in x; or
- (b) a vehicle on a carrier of h that enters x is an immediate hazard.

"Immediate hazard" is operationalized by gap acceptance: distance to x ≤ speed × `p.yield_critical_gap`
(proposed). This is not a surrogate, because the standard qualifies a concrete duty. A conflict
after the subject has entered is disclosed as a narrowing that this node does not judge. Reversal:
a labelled entry where the conflict arises only after entry and the labeller calls it a failure to
yield.

**LVMC_11_12_070_B.** There is one obligation: through-highway traffic yields. "Said driver having
so yielded" refers to the yield in (A). It is composed as `compliance` with `LVMC_11_12_070_A_o2`
(subject ↦ v), read under `since` at v's entry together with `ruleApplies`. So v counts only while
it remains in x after entering from an entrance and having yielded. "about to enter or cross" is an
imminent movement, so it is read by the movement under way (observable_reading `intention`). "may
proceed" is a permission to the other driver and does not change this node's duty, so it is a
residue with `scope: none`. I did not add a separate permission node because no node of the batch
reads it. The node waits on `LVMC_11_12_070_A_o2`. Reversal: some node needs a `permits` case for
proceeding after yielding; that would require a permission node.

**LVMC_11_12_080_A.** This is a surrogate: "reasonable and prudent" is the whole duty. The
following gap must be at least:
- the subject's speed × a headway chosen by surface condition (ice > wet > dry), plus
- the closing speed × `p.following_closing_time`.

The speed of both vehicles enters by degree. "traffic upon the street" is a named factor that no
contract carries as a degree, so it is disclosed as a narrowing. The admitted `traffic` aggregate is
not claimed, because no road user of it is read. The empty supplementary "(C)" is covered as
boilerplate. Reversal: a reviewer requires the traffic factor to be read, for example as a density
term.

**LVMC_11_12_080_B.** The subject is either a truck (aggregate) or a `ru.vehicle_combination` that
is in the vehicle aggregate. The node applies while the subject is travelling on a roadway (not at
rest). "Whenever conditions permit" is operationalized as having followed the same road user for
`p.space_opening_time`. "Sufficient space … without danger" is a surrogate: gap ≥
`p.overtaking_vehicle_length` + speed × `p.overtaking_reentry_headway`. With no road user ahead,
the duty is met. Limitation: a drawing vehicle that the source tracks separately from its trailer
carries no "draws" relation, so it is judged only when it is a truck. Reversal: the operator adds a
drawing relation.

**LVMC_11_16_020 (gap).** This is one duty (≤ 15 mph) with three alternative conditions. "Such prima
facie limit also shall apply" only attaches the second sentence's conditions to the same limit, so
it is a residue with `scope: none`. The conditions:
- The school zone is read from the school zone sign (status).
- School hours on session days is `asm.school_in_session_hours`.
- School grounds and lots is `asm.on_school_grounds`, a premises class.
- The second sentence needs grounds that adjoin the zone, are not separated by a barrier, and are
  in use by children. No atom has a grounds region, a relation between it and a street, or a
  separation attribute. This is filed as an `atom` gap (`st.school_grounds`) on s9–s11.

The node is not coded until the gap is resolved.

**LVMC_11_16_030.** The 15 mph limit applies while the subject occupies a crossing x and its track
t, when the view was obstructed at some observation within 100 ft of x during an approach that
continued unbroken to x (`since`). Obstructed means either:
- sight distance shorter than the distance to x (view of the crossing), or
- `st.sight_along_way` to t below 400 ft (both directions; the atom takes the smaller).

The exceptions lift the duty when a railroad flagger, or a crossing device that is not indicating a
train, governs the region the subject occupies. "Clearly visible" is operationalized with
env.visibility and sight distance ≥ `p.crossing_signal_visibility_distance`. "such railway" is read
as the track the subject's footprint overlaps on x; no relation atom ties a track to a crossing.
"steam, electric or any other motor railway" is a residue with `scope: none`. Reversal: the
operator adds a crossing–track relation.

**LVMC_11_16_040.** This has the same structure as 030. The view along each other way that meets at
x must be ≥ 100 ft. The view along the subject's own way is the view of x. "or street or highway"
is a residue with `scope: none`, because the condition is stated only of "such intersection". There
are two exceptions:
- the subject arrived on the priority way (through street);
- x is traffic-controlled: a signal governs x or an approach to it, or an approach is
  yield-controlled.

**LVMC_11_16_060.** The 25 mph limit applies on any highway. It is lifted where a maximum,
structure-maximum or zone speed limit sign that is in effect governs the occupied region and states
a different value. "in effect" follows the beacon reading. "as set forth in this Title" is read as
the posting's legal status, evidenced by the sign (status). Reversal: the operator reads "this
Title" as a rule-set operator.

**Subject classes.** 020 and 060 have no subject word, so they use `ru.subject`. 030 and 040 read
"the driver" through DEF-NRS-484A-080 ("drives … a vehicle") and claim the vehicle aggregate. The
validator accepted this. Reversal: the selection role rejects the vehicle aggregate for those laws.

**"prima facie".** Every speed limit carries a reading narrowing: speed above the limit is read as
violated, and the rebuttal is not modelled.

## For the operator

- Gap `st.school_grounds` (LVMC_11_16_020 s9–s11): a school-grounds region with the streets it
  adjoins and a barrier-separation attribute. It blocks LVMC-11-16-020.
- New assumptions: `asm.school_in_session_hours`, `asm.on_school_grounds`. They are declared per
  trace, so a trace that runs in and out of school grounds cannot be stated precisely.
- New parameters to review: `p.halt_speed_tolerance`, `p.yield_critical_gap`,
  `p.following_heading_tolerance`, `p.following_time_headway_dry` / `_wet` / `_ice`,
  `p.following_closing_time`, `p.space_opening_time`, `p.overtaking_vehicle_length`,
  `p.overtaking_reentry_headway`, `p.crossing_signal_visibility_distance`.
- `LVMC_11_12_070_A_o1` depends on the library having a rule that declares `requires halt` cases.
  The obvious ones are stop-sign rules.
- The `(A)`/`(B)` paragraph labels of 080 are covered inside the subject span, and the empty
  supplementary `(C)` is covered with a leading space. The bare label also occurs inside the display
  mark, so a bare-label span is rejected.

<!-- batch-02 -->
# Plan — batch 02 (iteration 001)

Eight laws, thirteen nodes, two new concept records (`drv.motion.standing`, `drv.position.leaves_region`).
Reused concepts proposed earlier in this iteration: `drv.motion.at_rest`, `drv.position.enters_region`.
`aggregates.jsonl` is empty because no law here defines, adds or excludes members itself.
The validator accepts all nodes. `LVMC_11_16_090_A_o2` carries an atom gap, so it is not coded and its law stays blocked.

## Nodes

**LVMC_11_16_090_A_o1** (speed contest / exhibition; surrogate).
- **Decision.** "speed contest" and "exhibition of power or speed" are standards of judgement that make up the whole duty, so the node is a surrogate.
  - A contest is read as two motor vehicles side by side, travelling the same way, both accelerating at or above `p.hard_acceleration`.
  - An exhibition is the subject's acceleration at or above `p.exhibition_acceleration`.
- **Narrowing.** "speed" is read through the rapid gain of speed, not an absolute speed. No posted-limit comparison is made, which would also bring in the beacon reading.
- **Other choices.** "motor vehicle" is read as qualifying both the contest and the exhibition. `p.following_heading_tolerance` is reused with its convention unchanged.
- **Reversal signal:** a labelled recording of a high steady-speed exhibition with no launch, or the operator asking for a limit-relative speed bound.

**LVMC_11_16_090_A_o2** (aid or abet; gap).
- **Decision.** "shall aid or abet" names no conduct that any atom records. A start signal or holding the way for a race is neither `dev.human_direction` (which has a closed list of roles) nor `sig.hand_signal` (the signaller announcing their own manoeuvre).
- **Gap.** Atom gap `rel.assists_contest`. The node is kept so the gap is filed, not weakened into "presence near a contest".
- **Referring span.** "motor vehicle speed contest or exhibition" refers to the act defined in o1's span. It is carried with o1's surrogate operationalization rather than composed with o1, because the words need the act to happen, not compliance with o1.
- **Reversal signal:** the operator admitting the atom, or a declared-fact family for assistance.

**LVMC_11_18_020** (School-Xing crosswalk).
- **Authorization sentences.** The first two sentences only authorize the City Traffic Engineer. They are `definitional` spans carried as residues, since no road-user duty is in them.
- **Duty.** The vehicle must not enter the crosswalk `w` while some non-vehicle road user (a "person") occupies `w` over a travel region whose direction agrees with the subject's carrier `c`.
  - `w` is tied to the sign only through relation atoms: the sign (`dev.zone_sign` kind `school_crossing`) governs `c` (`dev.governs`), and `w` marks `c`'s entrance (`st.entrance_of`).
  - "the side of the roadway on which said vehicle is coming" is carried by those atoms, so no narrowing is recorded on it. The validator refuses narrowings on condition spans.
  - "attempting to cross" is an `observable_reading` (intention): presence in the crosswalk.
- **Reversal signal:**
  - a source that records School-Xing signs governing a crosswalk directly rather than its approach carrier; or
  - a labelled case of a cyclist or other human-powered rider the operator does not count as a "person".

**LVMC_11_20_040** (stop sign).
- **Decision.** This is a duty of rule 4c under the ontology's approach convention, with one obligation span holding the three ordered places.
- **Event.** Entry into the intersection `x` through a stop-sign-governed carrier `c`.
- **Places, in order.**
  1. Short of the crosswalk that marks `c`'s entrance, its footprint off the crosswalk.
  2. Otherwise at a pavement-marked stop line ("clearly marked" is a `status` reading).
  3. Otherwise short of `x`.
- **Search bound.** The search runs back to the approach start or to the subject's previous entry, with the stop-point tolerance `p.stop_point_tolerance` (proposed).
- **History boundary.** The `history_boundary` witness expects `violated`. The recording shows the entry with no halt, and missing earlier history never makes the verdict unknown.
- **Requires case.** None is declared, because the stop is required somewhere within the approach, not at a given observation. This matches `LVMC_11_12_070_A_o1`.
- **Reversal signal:** gate evidence that `history_boundary` must be `unknown`, or that a requires-halt case is expected for approach stops.

**LVMC_11_20_060_o1 / _o2 / _o3** (emerging from an alley, driveway or building).
- **Split.** Three obligations: stop (o1), yield to pedestrians (o2, the participle "yielding" is its own duty), and yield to roadway vehicles (o3).
- **District.** "within a business or residence district" is a legal region class, carried by the new assumption `asm.in_business_or_residence_district`.
- **Entrance.**
  - Alley is kind `alley`; building is kind `property`.
  - "driveway" follows DEF-NRS-484A-190 (private ownership) through the `private` attribute, never through the kind.
  - Emerging or entering is read as the footprint overlapping the entrance at the moment the sidewalk or roadway is entered.
- **o1.** "immediately prior" sets the act's own timing. It is a `.path` window of `p.stop_point_tolerance` behind the sidewalk entry, so this is not a rule-4c search and has no `history_boundary`.
- **o2.** "as may be necessary to avoid collision" is operationalized as:
  - a body gap below `p.pedestrian_yield_clearance`; or
  - a constant-velocity closest approach within `p.pedestrian_yield_horizon` to below that clearance.
- **o3.** The "danger of a crash" in the right-of-way definition is operationalized on the obligation span:
  - the approaching vehicle on the same roadway closes on the subject; and
  - its gap is below its speed times the reused `p.yield_critical_gap`.
  - The duty runs from the roadway entry for as long as the subject straddles the entrance and the roadway.
- **Reversal signal:**
  - entrance regions that do not overlap the vehicle at the moment it enters the sidewalk or roadway (o1/o3 would then never apply); or
  - labels judging pedestrian conflicts on paths other than constant velocity.

**LVMC_11_22_010** (full time and attention; surrogate).
- **Decision.** Attention is a state of mind, so only a surrogate is possible.
- **Operationalization.** A conflict left unanswered: closest approach within `p.conflict_horizon` to below `p.conflict_clearance`, while the subject is not decelerating at `p.conflict_response_deceleration`.
- **"operating".** Read as the vehicle being in motion (agency).
- **Reversal signal:** operator review of the surrogate policy.

**LVMC_11_22_020** (careless or imprudent; surrogate).
- **Decision.** The surrogate is a contact (`rel.contact`) or a serious conflict, with the same conflict parameters as 010 and no allowance for the response.
- **"in the City".** Carried by the new assumption `asm.within_city_limits`, following the definition of "City" (any incorporated city).
- **Reversal signal:** operator review of the surrogate policy, or an operator decision that "the City" means this city specifically.

**LVMC_11_22_040_o1** (driving within a sidewalk area).
- **Decision.** The duty is that the vehicle is at rest whenever its footprint is on a sidewalk away from a private driveway. The exception is `lifts_duty`, and "permanent or temporary" covers every driveway.
- **Requires-halt case.** Because moving there violates the duty, the node declares the case `within_sidewalk_area` with its halt, drive and creep witnesses, as the declaration rule requires. Its effect on other rules is flagged to the operator below.
- **Reversal signal:** the operator ruling that "drive within" means only entering, which would remove the case.

**LVMC_11_22_040_o2** (standing on a sidewalk).
- **Decision.** "permit such vehicle to stand thereon" reads "stand" through the new definition-born concept `drv.motion.standing` (DEF-NRS-484A-250).
  - The concept is at rest with no door open.
  - The passenger exception is carried whole through `sig.door_open`, with a residue on purpose: a door open for goods is not told apart.
- **Driveway exception.** It is read as qualifying the driving alternative only, so it is `sibling` here.
- **Purpose.** Declares `standing_or_parking`, with its paired witnesses.
- **Reversal signal:** an operator reading that the driveway exception also covers standing.

**LVMC_11_22_050** (controlled-access roadway).
- **Decision.** "onto" is `drv.position.enters_region` and "from" is the new `drv.position.leaves_region`, both on `st.controlled_access`.
- **Exception (`meets_duty`).**
  - At entry, the footprint is on a `st.ramp_lane` lying on that highway (`st.on_way`).
  - At exit, it is on such a ramp lane or on a lane the ramp lane leads into (`st.lane_connectivity`).
  - "established by public authority" is a `status` reading.
- **Reversal signal:** sources whose controlled-access polygon excludes the ramps. Entry would then happen at the ramp's far end, which the connectivity branch also covers for exits only.

## Mapping reuse
- "The driver of a vehicle" reuses the index's `ru.aggregate=DEF-NRS-484A-320::vehicle`.
- "on a highway" and "on any highway" reuse `st.highway` + `rel.occupies`.
- "shall yield the right-of-way" maps differently from the earlier batch (`drv.position.enters_region` there). Here the entry event sits on "upon entering the roadway" (o3), so the yield span carries the right-of-way operationalization over `drv.motion.at_rest`.

## Concept defects
None.

## For the operator
- **Gap filed:** `rel.assists_contest` on LVMC-11-16-090-A ("shall aid or abet"). The whole law stays blocked until it is decided.
- **New assumptions:**
  - `asm.in_business_or_residence_district` (LVMC-11-20-060);
  - `asm.within_city_limits` (LVMC-11-22-020; "City" read per DEF-NRS-484A-045 as any incorporated city).
- **New parameters (provisional values, awaiting review):**
  - `p.stop_point_tolerance` 5 m;
  - `p.hard_acceleration` 3.0 m/s^2;
  - `p.exhibition_acceleration` 4.5 m/s^2;
  - `p.pedestrian_yield_horizon` 3 s;
  - `p.pedestrian_yield_clearance` 1.5 m;
  - `p.conflict_horizon` 3 s;
  - `p.conflict_clearance` 2.5 m;
  - `p.conflict_response_deceleration` 1.5 m/s^2.
- **Re-proposed unchanged:** `p.halt_speed_tolerance`, `p.yield_critical_gap`, `p.following_heading_tolerance`.
- **Surrogate nodes, needing policy review:** `LVMC_11_16_090_A_o1`, `LVMC_11_22_010`, `LVMC_11_22_020`.
- **Requires-halt case to review:** `LVMC_11_22_040_o1` declares `within_sidewalk_area`. Through `required_by(halt)`, it would excuse a halt on a sidewalk under any rule that excepts halts "in compliance with law". Confirm this mechanical consequence is intended.

<!-- batch-03 -->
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

<!-- batch-04 -->
# Plan — batch 04 (LVMC 11.30.020–11.30.100, pedestrian rules)

There are nine nodes and five new concept records. No law-local aggregates (`aggregates.jsonl` is empty) and no gaps. The validator accepts every node and every concept.

## New concepts

- **`drv.control.stop_go_signal_operating(r)`** comes from DEF-NRS-484A-290: a signal "by which traffic is alternately directed to stop or proceed". It holds when a head is associated with region r and is showing a stop-and-go indication. A head counts as associated when it governs r, governs a carrier that enters r, governs a carrier whose entrance r marks, or directs crossing on r. A head showing only flashing_red, flashing_yellow or dark, or one that is covered or inoperative, is not operating. Three nodes use it: 020_o1, 020_o2 and 070_A.
  - *Reversal:* if reviewers hold that a head in flashing mode is "in operation", move flashing_red and flashing_yellow into the operating set.
- **`drv.interaction.passes_from_behind(a, b)`** is an event. It fires when a draws wholly ahead of b along b's heading, having been wholly behind b earlier and never wholly behind since, with the two headings aligned. It is written as an event, not an `act`, because the pass is the moment of drawing ahead. The history before that moment only qualifies the event.
  - *Reversal:* if the concept review requires `act`, declare it with boundary `event`: onset is the last observation with a wholly behind, recognition is the draw-ahead.
- **`drv.motion.moves_along_carrier`, `moves_across_carrier` and `moves_against_carrier`** compare a road user's velocity with a carrier's designated direction:
  - along: aligned in either sense;
  - across: near perpendicular;
  - against: aligned and opposed.

  They are three separate concepts because each band is a different notion. They give one shared reading of "cross", "walk along" and "facing traffic" for 050, 070-A, 070-B, 090 and 100.

## Nodes

**LVMC_11_30_020_o1 (driver yields to a crossing pedestrian).**
- **Applicability:** the vehicle and a pedestrian share a roadway, and no stop-and-go signal operates at the crosswalks or intersections the pedestrian occupies. "Signals in place" is read at the crossing, not on the vehicle's lane, so a mid-block crossing on a signalised corridor still falls under the duty.
- **Obligation:** when there is a conflict, the vehicle must be at rest or decelerating by at least `p.conflict_response_deceleration`. A conflict is a centre approach within `p.pedestrian_crossing_conflict_horizon` to below `p.pedestrian_crossing_conflict_clearance`. These are the same bounds LVMC_11_30_060_A uses in the opposite direction.
- **Opposite-half alternative:** carried as a residue of scope none. It describes a pedestrian already on the roadway, so the "crossing" alternative already covers it.
- **Reference to 11.30.060:** composed as two `exception` compositions with `reads: rule`, mapping s↦p. Wherever 060-A or 060-B applies to a pedestrian, that pedestrian owes the right-of-way to vehicles. This is the same right in the opposite direction, so the whole applicability of each node is the situation in which it provides otherwise.
  - The validator notes that both targets declare `conflict_with_vehicle_on_roadway`. I kept `rule` because that case covers only the conflict instant. Reading only the case would leave the driver owing a yield before the conflict to a pedestrian whom the words make yield to vehicles.
  - *Reversal:* if the gate holds that "in a crosswalk" limits the modification to crosswalk crossings (060-A is about crossings outside one), switch 060-A to a `no_effect` entry with reason `disjoint`.

**LVMC_11_30_020_o2 (no darting).**
- **Event:** the pedestrian enters a roadway, or steps off a safety zone while on a roadway.
- **Violation:** all of the following hold for some vehicle on that roadway:
  - "suddenly": the pedestrian was not at rest at any observation within `p.pedestrian_sudden_departure_window`;
  - "path": a conflict-bounded closest approach;
  - "impossible to yield": the vehicle's stopping distance, speed × `p.perception_reaction_time` + speed²/(2·`p.emergency_braking_deceleration`), exceeds the surface gap.
- **Trigger:** the opening when-clause is read as conditioning this "but" clause too.
  - *Reversal:* if a labelled darting case under an operating signal is marked violated, drop the trigger from o2.

**LVMC_11_30_030 (do not pass a vehicle stopped at a crosswalk).**
- **Situation:** a vehicle w is at rest within `p.stop_point_tolerance` of a crosswalk that a pedestrian occupies.
- **Prohibition:** s must not trigger `passes_from_behind(s, w)`. The halt and the pedestrian are read at the observation of the pass.
- **Purpose:** the purpose ("to permit a pedestrian to cross") is read through a pedestrian on that crosswalk (`observable_reading` of category purpose). A pedestrian still waiting on the curb is not read.
  - *Reversal:* labels that count a waiting pedestrian.

**LVMC_11_30_040 (right half of crosswalks).**
- **Subject span:** "Pedestrians shall move", the same pattern as the run's "nor shall any person". It restricts the duty to a moving pedestrian.
- **Right half:** the pedestrian's position must lie to the right of the line through the crosswalk's reference point, parallel to the pedestrian's heading.
- **"Whenever practicable":** read through the room on the pedestrian's right. The right half is impracticable when another road user or an obstruction lies on the right within `p.pedestrian_passing_clearance`.
- *Reversal:* a source whose crosswalk reference point is not its centre. That would need a crosswalk-axis primitive (see below).

**LVMC_11_30_050 (route of crossing).**
- **Crossing:** on a roadway, outside every crosswalk, moving, and not moving along any lane occupied.
- **Duty:** for every lane occupied, motion across it within `p.crossing_route_angle_tolerance` of the perpendicular. "Right angles to the curb" and "shortest route to the opposite curb" are both read as that perpendicular.
- **"Except in a crosswalk":** `lifts_duty`.

**LVMC_11_30_070_A (crosswalk use between signalised adjacent intersections).**
- **Adjacency:** the ontology's convention for adjacent intersections, read on the lane the pedestrian occupies: offsets along that lane to two intersections on the same way, with none between.
- **Signals:** both intersections must satisfy `stop_go_signal_operating`.
- **Crossing:** the reading from 050, except that a pedestrian halted on the roadway also counts as crossing.
- **Duty:** occupy a crosswalk. "Except in a crosswalk" is `meets_duty`.

**LVMC_11_30_070_B (business district).**
- The same crossing reading and the same crosswalk duty as 070-A.
- "In any business district" is the new assumption `asm.in_business_district`. The catalogue's `asm.in_business_or_residence_district` has a wider meaning, so it was not reused.

**LVMC_11_30_090 (sidewalk use).**
- **"Sidewalks are provided":** a sidewalk on the same way as the pedestrian's roadway, within `p.sidewalk_reach` of the pedestrian. This is a reach from the road user, so it is not a region-to-region relation.
- **Prohibition:** moving along a lane the pedestrian occupies.

**LVMC_11_30_100 (walking along a roadway).**
- **Applicability:** inside city limits (reused `asm.within_city_limits`), no sidewalk within reach, and moving along a lane or shoulder.
- **Duty:** move against the designated direction of every lane and shoulder occupied, or walking on the left side is impracticable. It is impracticable when an impassable section lies on the pedestrian's left within `p.walkway_practicability_reach`.
- **Span shape:** "shall, when practicable" is the standard span, because the validator allows only one obligation span.
- **"Traffic which may approach":** this names potential traffic. It is read through the carriers' designated direction, so the admitted aggregate `DEF-NRS-484A-285::traffic` is not claimed.
  - *Reversal:* if the gate requires the aggregate claim, read it as an extra condition that no traffic member is oncoming. This would not replace the direction reading.

## For the operator

- **Parameter values:** the run has not yet reviewed any parameter value these nodes use. Reused names are proposed again with the earlier batches' values. The new parameters are:
  - `p.perception_reaction_time`
  - `p.emergency_braking_deceleration`
  - `p.pedestrian_sudden_departure_window`
  - `p.pedestrian_passing_clearance`
  - `p.pedestrian_along_way_tolerance`
  - `p.crossing_route_angle_tolerance`
  - `p.sidewalk_reach`
  - `p.walkway_practicability_reach`
- **Pedestrian standstill tolerance:** `p.halt_speed_tolerance`, defined for vehicles, also serves as the pedestrian's speed resolution. Give pedestrians a parameter of their own if the source's pedestrian speed noise is larger.
- **Crosswalk axis:** the right half of a crosswalk (040) assumes the crosswalk's reference point is its centre and uses the pedestrian's heading as the crossing axis. No atom gives a crosswalk's own axis. Consider a crosswalk-axis attribute if labels disagree.
- **"Walk" covers wheelchairs:** "walk" and "walk or run" (020_o2, 090, 100) are read as any pedestrian movement, including in a wheelchair or on a device, because no atom tells gaits apart.
- **Pending dependencies:** 020_o1 depends on LVMC_11_30_060_A and LVMC_11_30_060_B, which are not yet published. It waits for them.

## Concept defects

None.

<!-- batch-05 -->
# Plan — batch 05 (iteration 001)

Eight laws, eleven nodes, two new concept records, no law-local aggregates (`aggregates.jsonl` is empty).
Two gaps were filed. `LVMC_11_30_130_o3` and both `LVMC_11_40_080` nodes carry them and will not be coded until the gaps are decided.

## LVMC-11-30-130 — Due care of drivers

The line has three obligation spans in text order: "to avoid colliding with", "and shall give warning by sounding the horn" and "and shall exercise". That gives three nodes.

"Notwithstanding the foregoing provisions of this Chapter" is a residue of scope `none` in every node. It only says that no other provision relieves the duty, so each rule's verdict is the same either way. It is not a rule-set operator: it neither excepts nor allows conduct.

- **`LVMC_11_30_130_o1`** (surrogate). Due care is a state of mind, so it has only a surrogate. Colliding is `rel.contact` while the vehicle is not at rest. Care is bounded the way the traffic-conflict technique does it: during a time-to-collision conflict with a pedestrian on a roadway, the vehicle must be at rest or braking at the response deceleration. All parameters are the ones LVMC_11_30_060_A and LVMC_11_22_010 proposed, re-proposed with the same values.
  - *Reversal signal:* the operator prefers a speed-based care bound.
- **`LVMC_11_30_130_o2`**. Sounding the horn is a concrete duty, so the node is not a surrogate. "when necessary" is a catch-all, read only through a conflict with a pedestrian on a roadway (disclosed as a narrowing). The sentence gives the warning to the pedestrian it names, so "any pedestrian" and "upon any roadway" are conditions of this node, not siblings. A horn sounded within the conflict horizon behind the observation counts as the warning.
  - *Reversal signal:* labels that expect horn warnings for other hazards.
- **`LVMC_11_30_130_o3`** (surrogate, gap). "upon observing" is read through `rel.visible` (`observable_reading` of category perception). "any child" is `ru.child`. "or any confused or incapacitated person" has no atom: it is filed as gap `ru.confused_or_incapacitated_person`, with nearest atoms `ru.pedestrian` (reading it would cover every pedestrian) and `ru.pedestrian_with_white_cane_or_guide_animal` (blind only). Leaving the disjunct out would silently change who the precaution protects, so the node stays blocked.
  - *Reversal signal:* an ontology class for such persons, or an operator reading that limits the duty to children.

## LVMC-11-30-140(B) — Blind persons

There are two obligation spans, "come to a full stop" and "and take such precautions before proceeding", so two nodes: `LVMC_11_30_140_B_o1` and `_o2`.

The subject is disjunctive: a pedestrian who is not of the blind class, or a vehicle. Both admitted aggregates are claimed, and the applicability states the "or".

The marks (white cane, white tipped in red, "being assisted by a person") are all read together through `ru.pedestrian_with_white_cane_or_guide_animal`, as the ontology's reading of the marks of a blind pedestrian requires. "with wisdom" is a residue of scope `none`: under that reading a quality of the assistant restricts nothing.

"approaches" is treated as a standard. Read literally (any closing of the centres), it would oblige every vehicle to stop for a blind pedestrian anywhere ahead. It is bounded by a closest approach below the conflict clearance within the conflict horizon.

- **`LVMC_11_30_140_B_o1`**. "a full stop" is the stop "when required" (`DEF-NRS-484A-255`), so it is `drv.motion.at_rest`. "immediately" is a standard: rest must come within the new parameter `p.immediate_stop_window`, after the approach or contact first arises.
- **`LVMC_11_30_140_B_o2`** (surrogate). "such precautions … as may be necessary" is the whole duty. It is judged at the moment the subject leaves rest: no contact with the blind person, and no conflict with them.
  - *Reversal signal:* labels that judge the precaution over the whole halt rather than at moving off.

## LVMC-11-32-040 — Lane direction control

One node, `LVMC_11_32_040`. "may travel in any lane over which a green signal is shown" is a permission without "only". It is carried by an element and a `permits` case (`travel_green_lane`), never as a prohibition of travel anywhere else.

The duty covers:
- **Entering** a lane whose `dev.lane_control_signal` shows `red_x`: read through `drv.position.enters_region`.
- **Travelling in** such a lane: read as overlapping it while not at rest. A vehicle standing still in the lane does not travel in it (disclosed narrowing).

"street or highway" is read as `st.highway`, because a street is a highway inside a city. The node declares the purpose `device_instruction`.

**Why `DEF-NRS-484A-320::vehicle` is claimed for "vehicular traffic":**
- The table lists only "traffic" (`DEF-NRS-484A-285::traffic`) for this law.
- That definition's members are pedestrians, animals, vehicles and other conveyances. The adjective "vehicular" selects its vehicle members, which is the defined term "vehicle".
- Without the vehicle aggregate, the duty would bind pedestrians, ridden animals and bicycles.
- *Reversal signal:* the selection role declines the aggregate. In that case the node keeps the traffic aggregate only, and PLAN discloses the wider subject.

## LVMC-11-38-030 — Sidewalk riding

One node, `LVMC_11_38_030`.
- "No motorcycle" is the admitted motorcycle aggregate.
- "motor scooter" has no applicable definition. A motor-driven scooter is a moped under NRS 484A.125, so it is read as `ru.moped`; a larger scooter is already a motorcycle. The stand-up electric scooter is a term the code defines separately (LVMC 11.02.083) and regulates in 11.40, so it is not read in.
  - *Reversal signal:* the operator reads "motor scooter" to include `ru.electric_scooter`. That would add the class to this node and to `LVMC_11_38_050`.
- "ridden" is the machine's controlled motion (agency reading), so the duty requires the machine to be at rest wherever it overlaps a sidewalk. That gives the `requires` case `ridden_on_sidewalk` (conduct `halt`) with the halt, drive and creep witnesses.
- "of the City" reuses `asm.within_city_limits`.

## LVMC-11-38-050 — Passing between lanes

One node, `LVMC_11_38_050`. Passing is the new concept `drv.interaction.passes_alongside`: the subject is abreast of the other vehicle, the headings are aligned, and the subject is faster by more than the speed resolution. It is a state that is the same whatever law calls it, and it allows the vehicle passed to be stopped in a queue. It does not reuse `drv.interaction.passes_from_behind`, because that concept is an event at the moment of drawing wholly ahead, when the motorcycle may already have left the lane line.

"in between lanes of traffic traveling in the same direction" is read as the subject's footprint straddling two `st.lane_adjacency` neighbours, with the vehicle passed in one of them. A pass made wholly inside one lane is not read (disclosed narrowing). "authorized emergency vehicles excepted" is the admitted class aggregate on the subject, with kind `lifts_duty`.
- *Reversal signal:* labels that flag a lane change made abreast of a car as lane splitting, which would call for a persistence window on the straddle.

## LVMC-11-38-120(B) — Lights

One node, `LVMC_11_38_120_B`. `[DEF-LVMC-11-38-120-A]` is a `definition` reference. It borrows "at least one lighted headlamp … and one tail lamp …", which the obligation element carries as `sig.headlamp` (low_beam or high_beam) and `sig.position_lamp`, with the span in `source_spans`. The lamps' specification (colour, range, mounting) is omitted under the approved abstraction `equipment_specification_of_observed_use`, so the node is partial coverage.

The conditions:
- The period from one-half hour after sunset to one-half hour before sunrise is `env.darkness`, whose sunset/sunrise boundary is a reading parameter. The reading must set it at the half hour the words state.
- The discernibility clause is `env.visibility` below the literal five hundred feet.

"such vehicles" is read as `DEF-NRS-484A-320::vehicle`. The posted (A) text limits it to "vehicles covered under this Section, as provided in Section 11.38.080", and 11.38.080 is not in the corpus, so the rule may bind more vehicles than the section does.
- *Reversal signal:* 11.38.080 is posted. The subject would then be narrowed to the classes it names (probably motorcycles and motor scooters).

## LVMC-11-40-070 — Traffic-control devices

One node, `LVMC_11_40_070`. The subject is a bicycle, an electric bicycle or an electric scooter, each an admitted aggregate. The obligation span names the devices: the device atoms anchored by `dev.governs` and `rel.occupies`, with "official" read as a status. "applicable to vehicles" carries `lawful(as_class_purpose DEF-NRS-484A-320::vehicle device_instruction, s)`. The device rules for vehicles are read as binding the rider, because these three classes are outside the vehicle definition and would engage none of those rules on their own.

"unless otherwise directed by a Police Officer" is `dev.human_direction` (role police_officer) governing the rider's travel region, with kind `lifts_duty`. The node declares the purpose `device_instruction`. There is no self-loop, because its scope takes only rules whose subject is a vehicle.
- *Reversal signal:* the library holds no vehicle rule declaring `device_instruction`, in which case the scope is empty and the verdict unknown.

## LVMC-11-40-080 — Restricted turns (both nodes carry a gap)

- **`LVMC_11_40_080_o1`**: do not make the turn a no_right_turn, no_left_turn or no_u_turn sign prohibits.
  - The turn is recognised when the subject leaves the intersection its governed approach enters (or, for a no-U-turn sign, the governed travel region). It is decided by the new quantity concept `drv.motion.heading_change_since_entry`, compared with the new parameters `p.turn_heading_min` and `p.u_turn_heading_min`.
  - A halt does not end the concept, so a U-turn "whether accomplished by one continuous movement or not" (`DEF-NRS-484B-077`) is read.
  - It declares `device_instruction`.
- **`LVMC_11_40_080_o2`**: "such person shall then obey the regulations applicable to pedestrians" is carried by `lawful(as_class DEF-NRS-484A-165::pedestrian, s)`.

"dismounts" has no atom. `ru.rider_posture` cannot tell a rider standing on the pedals from a person on foot, and `ru.pedestrian` records no change of a tracked rider. So gap `ru.dismounted` is filed on the span. The span is the exception of o1 and the trigger of o2, so both nodes stay blocked.
- *Reversal signal:* an ontology atom for dismounting, or an operator reading through a source re-classing the track as `ru.pedestrian`.

## Concepts proposed

- `drv.interaction.passes_alongside` (formula; a, b tracks; heading_tolerance, speed_tolerance), used by `LVMC_11_38_050`.
- `drv.motion.heading_change_since_entry` (quantity; u track, r region; step in ms, which the caller fills with `p.heading_since_step_carla_scene_graph`), used by both `LVMC_11_40_080` nodes.

## For the operator

- **Gaps filed:**
  - `ru.confused_or_incapacitated_person` (LVMC-11-30-130, o3).
  - `ru.dismounted` (LVMC-11-40-080, o1 and o2).
- **New parameters proposed:** `p.immediate_stop_window` (s), `p.turn_heading_min` (deg) and `p.u_turn_heading_min` (deg).
- **Re-proposed with unchanged values:** `p.halt_speed_tolerance`, `p.pedestrian_crossing_conflict_horizon`, `p.pedestrian_crossing_conflict_clearance`, `p.conflict_response_deceleration` and `p.following_heading_tolerance`.
- **Aggregate dispute:** `LVMC_11_32_040` claims `DEF-NRS-484A-320::vehicle` for "vehicular traffic", which the definitions table does not list for that law.
- **Corpus gap:** LVMC 11.38.080, which fixes the vehicles that LVMC 11.38.120 covers, is not in the corpus. `LVMC_11_38_120_B` therefore reads every vehicle.
- **Reading to confirm:** the `env.darkness` boundary must be set at one-half hour after sunset and before sunrise for `LVMC_11_38_120_B` to match its words.
- **Reading to confirm:** "motor scooter" is read as moped (plus the motorcycle aggregate), not as the stand-up electric scooter. This affects `LVMC_11_38_030` and `LVMC_11_38_050`.

<!-- batch-06 -->
# Plan — batch 06 (LVMC 11.40.100 – 11.40.180)

Eight law lines, eleven nodes, two new concept records (`drv.interaction.abreast`,
`drv.interaction.wholly_behind`). No law-local aggregates, no gaps. The validator accepts every node
and concept.

Decisions that hold across the batch:

- **Subject spans are whole.** Each list "a bicycle, electric bicycle, or electric scooter" is one
  subject span. It claims the three admitted aggregates (`DEF-NRS-484A-025::bicycle`,
  `DEF-LVMC-11-02-082::electric_bicycle`, `DEF-LVMC-11-02-083::electric_scooter`), and the binder admits
  any of them.
- **"ride", "operate", "operator", "rider" are agency words.** Each is read through the device's
  controlled motion and disclosed as `observable_reading`/`agency`. Riding means the device is not at
  rest (`drv.motion.at_rest` negated, `p.halt_speed_tolerance`), the same reading the batch used for
  LVMC 11.38.030. *Reversal:* an operator ruling that walking a bicycle while moving is not riding. That
  ruling would bring in `ru.rider_posture`, and the `requires`/halt cases of 11.40.180(A)/(B) would be
  withdrawn.
- **Parameters already proposed by earlier batches are reused under the same name, value and
  convention:** `p.halt_speed_tolerance`, `p.following_heading_tolerance`, `p.stop_point_tolerance`,
  `p.pedestrian_yield_clearance`, `p.pedestrian_yield_horizon`. The bicycle parameters are new
  proposals.

## LVMC_11_40_100_o1 — keep to the right as practicable

- **Decision.** The obligation is the subject's lateral offset (`prim.region_lateral_offset`) from a
  road edge on its right (`st.road_edge`). That offset must be within `p.bicycle_right_edge_offset`
  while the subject rides on a roadway.
- **Standard.** "As practicable" bounds the distance. It is relieved while the subject passes alongside
  another road user (`drv.interaction.passes_alongside`), because the sentence itself expects passing.
  The catch-all is read only through these two (disclosed narrowing).
- **Not surrogate.** The standard qualifies a concrete position duty.
- **Reversal signal:** a labelled ride where an obstruction, or a lane too narrow to share, makes edge
  riding impracticable and the rule reports violated. That would add an obstruction-relief selector to
  the bound.

## LVMC_11_40_100_o2 — due care when passing (surrogate)

- **Decision.** "Due care" is the whole duty and a state-of-mind standard, so the node is a
  **surrogate**.
- **Reading.** Due care is read as the lateral surface gap of at least `p.bicycle_passing_clearance`
  while the subject passes alongside a vehicle.
- **Which vehicles.** The vehicle (`DEF-NRS-484A-320::vehicle`) is either standing or proceeding.
  "Standing" is the defined word (`DEF-NRS-484A-250`), carried whole by `drv.motion.standing`. So a car
  at rest with a door open (receiving passengers) is neither standing nor proceeding, and is out of
  scope (`branch_1`). Bicycles are not vehicles under NRS 484A.320, so passing another bicycle is out
  of scope. That is literal, not a reading.
- **Reversal signal:** the operator classifying the passed party more widely.

## LVMC_11_40_110 — not more than two abreast

- **New concept.** `drv.interaction.abreast(a,b)` is a state concept: overlap along a's heading,
  aligned headings, and a lateral body gap within `lateral_gap` (filled by `p.abreast_lateral_gap`).
  `drv.interaction.passes_alongside` cannot carry this because it requires a speed difference.
- **Rule.** The rule counts the moving riders of the three aggregates that are abreast of the subject.
  It is violated when one plus that count exceeds the literal `two`.
- **Exception.** "Paths or parts of roadways set aside for the exclusive use…" is
  `st.bicycle_lane_or_path` (`lifts_duty`).
- **Disclosed reading.** The rank is counted from the subject. In a three-wide rank whose outer riders
  are beyond the gap from each other, the middle rider is the one violated.
- **Reversal signal:** a labelled three-wide rank whose edge riders are expected violated. That would
  replace the count with a chain over the rank.

## LVMC_11_40_120 — use the available path

- **"Adjacent to a roadway".** This relates two regions. Per rule 0b it is read through a relation
  atom: the path and the roadway lie on the same highway (`st.on_way`). This is how the words are
  carried, not a narrowing.
- **"Usable" is the standard.** It reads as follows:
  - the path is within `p.bicycle_path_reach` of the rider's body (`st.region_geometry`);
  - it is not closed by a temporary traffic control device or a closing or riding-prohibition sign
    whose conditions hold;
  - the rider would not ride it against its designated direction (`drv.motion.moves_against_carrier`).
- **Obligation.** While the rider moves on the roadway outside an intersection, its footprint must
  overlap such a path. A bicycle lane in the roadway counts as "such path".
- **Reversal signal:** the operator ruling that a path outside the highway's boundary lines is
  "adjacent". That has no relation atom and would become an `atom` gap.

## LVMC_11_40_130 — reasonable and prudent speed (surrogate)

- **Surrogate.** The standard is the duty.
- **Factors.** Each factor is read by degree:
  - stopping distance: `p.bicycle_perception_reaction_time` plus braking at a surface-selected
    deceleration (`env.ice_or_snow`, otherwise `env.wet_road`, otherwise dry);
  - this is compared with the smaller of `st.sight_distance` and `env.visibility`;
  - lateral acceleration in a bend: speed² × `st.curvature` against
    `p.bicycle_lateral_acceleration_max`.
- **Place.** It is read at the roadway the subject occupies, which is the anchor the validator asked
  for.
- **Scope.** Only "a bicycle" is named, so electric bicycles and scooters are out of scope.
- **Reversal signal:** labels that turn on traffic density or pedestrians. Those factors are disclosed
  as unread.

## LVMC_11_40_140_o1 / _o2 — sidewalk crossing at an alley, driveway or building

These mirror LVMC_11_20_060_o1/_o2 (same mapping index entries, same assumption
`asm.in_business_or_residence_district`, same parameters).

- **"Such vehicle".** It refers back to the bicycle, electric bicycle or scooter. The NRS 484A.320
  vehicle aggregate excludes all three, so it is **not claimed**: claiming it would empty the rule.
  *Reversal:* the selection role insisting that the word claims the aggregate. The node would then never
  apply, and that would be reported to the operator.
- **"Stop" (ambiguous in the table).** The duty requires a stop, so it is `DEF-NRS-484A-255`, carried
  by `drv.motion.at_rest`.
- **o1 timing.** "Immediately prior" is the words' own timing. It is written as a `.path` window of
  `p.stop_point_tolerance` before the footprint enters the sidewalk, and that window claims
  `kin.path_length`.
- **o2 standard.** "As may be necessary to avoid collision" is operationalized by closest approach
  within `p.pedestrian_yield_horizon` to below `p.pedestrian_yield_clearance`. Yielding is read as being
  at rest during such a conflict (disclosed).
- **No `requires` case on o2.** The conflict depends on the subject's own velocity, so the case could
  not hold alike for a halt, a drive and a creep.

## LVMC_11_40_180_A — Fremont Street sidewalks

- **The place.** "On Fremont Street between Main Street and Seventh Street" is a map record of the
  sidewalk region. It is a new declared fact, `fact.lies_on_named_street_segment` (`map_record`,
  `region`). The id names the kind of fact, not the place; the meaning names the segment.
- **The posting sentence.** It directs the City, and the riders' prohibition stands whether or not the
  area is posted. It is a residue of scope `none`.
- **Case.** `riding_on_listed_sidewalk` requires a halt. Its halt, drive and creep witnesses are
  planned.

## LVMC_11_40_180_B — signed sidewalks and roadways

- **Which signs.** "Signs prohibiting the riding of bicycles, electric bicycles, or electric scooters"
  are `dev.regulatory_sign` of code `bicycle_ebike_escooter_prohibited`, which binds all three classes.
  Code `bicycles_prohibited` binds a bicycle subject only (`branch_1`, `branch_2`).
- **Which regions.** A sign is tied to the subject's sidewalk by `dev.governs_sidewalk`, and to a
  roadway or lane by `dev.governs`. In both cases its conditions must hold (`prim.conditions_hold`).
- **Readings.** The Director's authority and determination are the sign's legal status, read through
  its presence (`observable_reading`/`status`). "In the City" reuses `asm.within_city_limits`.
- **Pedestrians and traffic named in the determination.** "Pedestrian or vehicular traffic" names the
  grounds of the determination, not road users the rider's duty reads, so those aggregates are not
  claimed.
- **"Any other sidewalk".** It is carried as written by the sign's governance. A sign posted under (A)
  carries the same prohibition, so the two duties are cumulative.
- **Purpose and case.** Purpose is `device_instruction`, with its on/off pair. Case `on_signed_region`
  requires a halt, with its halt, drive and creep witnesses.
- **Reversal signal:** the operator ruling that "other" excludes the Fremont segment. That would add
  the negated map-record fact to the applicability.

## LVMC_11_40_180_C_o1 — yield to pedestrians on the sidewalk

- **Standard.** The standard span is "the right-of-way" itself. Its definition (`DEF-NRS-484A-210`)
  carries the danger-of-crash standard ("direction, speed and proximity"), operationalized by closest
  approach with the pedestrian yield parameters.
- **Obligation.** Being at rest during such a conflict.
- **Scope.** A scene with no pedestrian is compliant (`branch_1`).

## LVMC_11_40_180_C_o2 — audible signal before overtaking a pedestrian

- **Rule 4c duty.** Event: `drv.interaction.passes_from_behind(s,p)`. Act: `sig.horn` or `sig.siren`;
  a bell is within sig.siren's "siren, whistle or bell".
- **History bound.** The stretch the subject spent wholly behind p, ending at the latest such run, uses
  the new state concept `drv.interaction.wholly_behind`. That concept is the same notion the
  `passes_from_behind` contract uses, exposed so it is called and not copied. A signal once alongside
  is too late (`branch_1`).
- **`history_boundary`.** It expects `violated` when the approach began before the recording and no
  signal is recorded.
- **Disclosed narrowing.** A spoken warning is not carried, because no atom observes voice.
- **Reversal signal:** labelled passes with a spoken warning expected compliant. That would make
  "audible signal" an `atom` gap, proposing a `sig.voice_warning` row.

## For the operator

- **New parameters to review:**
  - `p.bicycle_right_edge_offset`
  - `p.bicycle_passing_clearance`
  - `p.abreast_lateral_gap`
  - `p.bicycle_path_reach`
  - `p.bicycle_perception_reaction_time`
  - `p.bicycle_braking_deceleration_dry`, `_wet` and `_ice`
  - `p.bicycle_lateral_acceleration_max`
- **New declared fact:** `fact.lies_on_named_street_segment` (map record for the Fremont Street
  segment of 11.40.180(A)). A map adapter must supply it for sidewalk regions. If it is not supplied,
  that node reports unknown on every sidewalk.
- **Surrogates:** LVMC_11_40_100_o2 (due care) and LVMC_11_40_130 (reasonable and prudent speed). Their
  verdicts are evidence, not legal conclusions.
- **Vehicle aggregate in 11.40.140.** "Such vehicle" refers back to devices that NRS 484A.320 excludes
  from "vehicle". The aggregate is not claimed on that word.
- **Voice warnings in 11.40.180(C).** A spoken warning cannot be observed, so the audible-signal duty
  counts only a horn or a bell as the signal. A rider who calls out instead is judged violated. An
  atom for voice warnings would close this.

<!-- batch-07 -->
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

<!-- batch-08 -->
# Plan — batch 08 (LVMC 11.52: parking, standing and stopping)

No law-local aggregates (`aggregates.jsonl` is empty). No new concepts: every node reuses the
concepts already proposed this iteration, `drv.motion.at_rest` and `drv.motion.standing`.

**Shared reading of "stand", "park" and "stop".** "Stand" (DEF-NRS-484A-250) is `drv.motion.standing`.
That concept treats an open door as receiving or discharging passengers. "Park" (DEF-NRS-484A-155) is
"the standing of a vehicle … otherwise than temporarily … loading or unloading of merchandise or
passengers". So every parked vehicle stands, and "stand or park" is standing. Where "park" stands
alone (030(B), 050), it is also read through `drv.motion.standing`: loading or unloading shows as an
open door (an `observable_reading`, category `purpose`), and "temporarily" is not bounded. "Stop" has
two definitions. In 130(A)(3) the word is prohibited, so DEF-NRS-484A-260 applies within its own
scope: any halt, `drv.motion.at_rest`. Its exceptions are the ones the text itself states.
- **Reversal signal:** a labelled case where a vehicle with an open door is judged parked.

**Defined term "traffic".** In 040(A), 050, 070 and 130(A)(3), "direction of lawful traffic
movement" and "free movement of (vehicular) traffic" name a lane direction or a width, not road
users. So the traffic aggregate is claimed only where road users are actually read (130(A)(3) s4).
- **Reversal signal:** a validator or reviewer requiring the aggregate on those words.

## LVMC_11_52_030_B
**Decision:** a duty node, not a permission node. The lead-in "The parking of vehicles is prohibited
or restricted in certain zones" is the obligation; the yellow curb zone (`st.curb_zone` colour
yellow, anchored by `rel.occupies`) is the trigger. The commercial-vehicle and taxicab uses are
`meets_duty` exceptions:
- **Commercial vehicle** loading or unloading freight is read through an open door (`sig.door_open`).
- **Taxicab** loading, unloading or waiting for passengers is read through its halt.
- **"In accordance with the conditions and times posted on an accompanying sign"** means every
  `parking_restricted` zone sign that governs a travel region the vehicle occupies has its
  conditions holding for it (`prim.conditions_hold`). This is vacuous where no such sign is present.

**Reason:** the words restrict the zone, so a permission-only reading would drop the restriction.

**Reversal signals:**
- A labelled yellow-zone case outside the posted hours where an ordinary vehicle is held compliant.
  That would move the sign's conditions from the exceptions into the applicability.
- A commercial vehicle with its doors closed whose driver is unloading out of view, labelled
  compliant.

## LVMC_11_52_040_A
**Decision:**
- **Obligation:** not standing in a roadway.
- **Exception (`meets_duty`):** "other than parallel … headed in the direction of lawful traffic
  movement". It is read as the normalised heading having a component along the designated direction
  of each lane or roadway occupied of at least `p.parallel_parking_heading_tolerance` (proposed).
- **"Except as otherwise provided in this Chapter"** is composed as an exception, `reads: rule`, on
  `LVMC_11_52_070`. Where angle parking is permitted, a standing vehicle cannot be parallel, so
  070's whole applicability provides otherwise.

The validator refuses `no_effect` entries on this span because it names no law by id. So the other
chapter nodes (030(A), 030(B), 050, 060, 110, 130(A)(3)) are recorded here as cumulative: none of them
permits a non-parallel alignment.

**Reversal signals:**
- The reference resolving to law ids. That would require the `no_effect` entries.
- Labels showing vehicles halted in traffic at an angle in a lane being excused.

## LVMC_11_52_040_B
**Decision:**
- **Trigger:** "shall stand or park" — a vehicle standing in a roadway.
- **Obligation:** "with the wheels … farther than eighteen inches from the curb or edge of the
  roadway". Violated where every road edge (`st.road_edge`) lies more than the literal 18 in from
  the body (`st.region_geometry`).
- **Exception:** `LVMC_11_52_070` composed as in 040(A).

No atom gives the position of the wheels, so the body outline is read in their place. This is a
narrowing on the obligation span: a body farther than 18 in means the wheels are farther still. It
misses only wheels set in from the body side by more than the remaining margin.

**Reversal signal:** labels where a vehicle's body is within 18 in of the curb but its wheels are
judged beyond it. That would call for a wheel-position atom gap.

## LVMC_11_52_050
**Decision:**
- **Trigger:** parking (standing) on a street or alley (`st.highway`, `st.alley`).
- **Obligation:** the width-left span, with the literal 10 ft. On each side of the vehicle, the
  available width is the distance from its body to the nearest road edge on that side (side from
  `prim.region_lateral_offset`). It is reduced to the lateral `rel.surface_gap` to any other road
  user at rest abreast of it on that side ("under such conditions"). One side free is compliant.

**Reversal signal:** labels counting moving traffic or non-road-user objects as narrowing the width.

## LVMC_11_52_060
**Decision:** the whole sentence is one obligation span, with the literal 15 ft. The projection from
a road edge is:
- the body's ground distance to that edge, plus
- the full length times |cross(d, h)|, plus
- the full width times |dot(d, h)|,

where d is the designated direction of the lane or roadway occupied (running with the curb) and h is
the heading. The rule is violated where the vehicle is at rest and the projection from every road
edge exceeds 15 ft. Three readings are disclosed:
- "project" is read for a vehicle at rest;
- the load counts only as far as the source's recorded extent includes it;
- the curb is the nearest road edge.

An attached trailer is a vehicle (DEF-LVMC-11-02-170 "a vehicle …"), so it is judged as its own
subject or as part of a combination body. The trailer aggregate is therefore not claimed separately.

**Reversal signal:** a vehicle halted in traffic far from the curb (for example at a red light) being
labelled not applicable. The rule now judges it violated. That would restrict the rule to a vehicle
at the curb.

## LVMC_11_52_070
**Decision:**
- **Trigger:** "Where angle parking is permitted" — the vehicle overlaps a parking space whose
  `angle_marking` is true or that an `angle_parking` regulatory sign governs
  (`dev.governs_parking_space`). The engineer's determination and signage clauses are conditions
  read through that sign or marking (status readings).
- **Obligation:** not standing.
- **Exception (`meets_duty`):** the front points toward lawful traffic. This holds where at least one
  lane lies within `p.angle_parking_lane_reach` (proposed) of the body, and the heading has a positive
  component along each such lane's direction.

**Reversal signal:** stalls opening onto a lane farther than the reach, or two-way lanes both within
reach.

## LVMC_11_52_110
**Decision:**
- **Obligation:** not standing unattended (`drv.motion.standing`, `ru.occupant_count` zero).
- **Exceptions (`meets_duty`):** the required acts — engine stopped (`kin.engine_running`), brake
  set (`kin.parking_brake`), and on a grade (`st.grade` beyond `p.grade_resolution`) the front wheels
  turned toward the nearest road edge's side (`kin.steer_angle` sign against
  `prim.region_lateral_offset`, beyond `p.steer_angle_resolution`).
- **"locking the ignition, removing the key"** has no atom. An exception span that cannot be carried
  is never dropped, so it is filed as **atom gap `kin.ignition_secured`**. The node is not coded, and
  the law is blocked until that atom exists.

The validator first refused this law with several obligation spans: exactly one is allowed, and an
obligation-side residue may not be that span. That is why the required acts are exceptions.

**Reversal signal:** the operator adding the atom, or approving key removal as an abstraction.

## LVMC_11_52_130_A3
**Decision:**
- **Obligation:** "shall stop, stand or park", read against what the posting restricts. A
  `no_stopping` sign or a red `no_stopping`/`restricted_parking` curb zone forbids any halt. A
  `no_standing`/`no_parking` sign forbids standing.
- **Place (conditions):**
  - vehicle on a highway;
  - a regulatory sign governing a region it occupies, with conditions holding (`prim.conditions_hold`);
  - or a red curb zone. For a `restricted_parking` red zone ("EMERGENCY VEHICLES ONLY" / "ARMORED
    CARS ONLY") the duty binds vehicles that are neither `ru.emergency_vehicle` nor an
    `ru.official_vehicle` of kind `armored_car`, because the zone kind does not tell the two legends
    apart.
- **Exceptions (`meets_duty`):**
  - the conflict exception, read through `prim.closest_approach_*` against other traffic
    (`p.conflict_horizon`, `p.conflict_clearance`);
  - "in compliance with law" as `required_by halt`;
  - officer or device directions: officer showing stop, a red or flashing-red signal head governing
    the occupied region, or a stop sign whose stop line marks the occupied carrier, within
    `p.stop_point_tolerance`.

**Reversal signal:** an armored car labelled violated at an emergency-only red zone. That would need a
zone-legend attribute (an atom gap).

## For the operator
- **Atom gap `kin.ignition_secured` (LVMC-11-52-110, span "locking the ignition, removing the
  key"):** the law is blocked until this atom is added, or key removal is approved as an omitted
  qualification.
- **`kin.steer_angle` has no stated sign convention.** 110 reads it left-positive, as `kin.yaw_rate`
  is. Please confirm, or add the convention to the contract.
- **"Except as otherwise provided in this Chapter" (040(A), 040(B)) names no law by id.** Only 070,
  which provides otherwise, is composed. The other chapter nodes are cumulative, and `no_effect`
  entries on them are refused by the validator.
- **`st.curb_zone` cannot tell an "EMERGENCY VEHICLES ONLY" red zone from an "ARMORED CARS ONLY"
  one.** A legend or class attribute would let 130(A)(3) bind each class exactly.
- **Proposed parameters (values await review):** `p.parallel_parking_heading_tolerance`,
  `p.angle_parking_lane_reach`, `p.grade_resolution`, `p.steer_angle_resolution`. Re-proposed with
  their catalogued values: `p.halt_speed_tolerance`, `p.conflict_clearance`, `p.conflict_horizon`,
  `p.stop_point_tolerance`.

<!-- batch-09 -->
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

<!-- batch-10 -->
# Plan — batch 10: LVMC 11.52.130(A)(2), (4)–(9); LVMC 11.52.136

Eight nodes; no gaps, no new concepts, no law-local aggregates (`aggregates.jsonl` is empty).
Every node is `accept` under the validator.

## The lead-in shared by the 11.52.130(A) paragraphs

The seven (A)-paragraph nodes segment the shared lead-in as the sibling nodes of this iteration
(A1, A3, A10–A16) do, and they map it to the same atoms:

- **`(A) No person` → `ru.subject`.** It is an `observable_reading` of category agency: the duty binds
  the vehicle's controlled motion.
- **`a vehicle` → `ru.aggregate=DEF-NRS-484A-320::vehicle`.**
- **`shall stop, stand or park` → `drv.motion.at_rest`, `drv.motion.standing`.** This is the index
  mapping. "Stop" has two definitions, each with its own scope. DEF-NRS-484A-260 states the "when
  prohibited" scope, so it applies to these prohibitions. Its exception is restated by the law's own
  words, which carry it in full. Because a stand and a park are both halts, the node is violated
  wherever the vehicle is at rest.
- **`except when necessary to avoid conflict with other traffic`** →
  `drv.interaction.in_path_ahead`, `rel.surface_gap ≤ p.queue_standstill_gap`, the traffic aggregate,
  and the definition's "using any highway" (`rel.occupies` of `st.highway`). This follows the
  A1/A10–A16 reading, not A3's closest-approach reading. Reason: the ontology reads this exception
  through the subject's path, and a halted subject's closest approach measures others approaching it,
  which is not why its halt is necessary.
  - Reversal signal: a labelled recording where a halt is forced by a road user crossing *towards* the
    subject's path but not yet in it.
- **`in compliance with law` → `required_by halt`.** Because a node that reads a rule-set operator may
  not declare one, there is no `requires` case.
- **`or the directions of a police officer or a traffic control device`** is read from the source of
  the direction and the place it requires:
  - an officer's stop indication on the subject's region;
  - a stop sign, or a signal head showing a red or flashing-red indication, on the subject's carrier,
    with the subject within the stop-point tolerance of that carrier's entrance mark;
  - an active railway signal or gate on the subject's carrier.

  A device that is present but shows no indication is no direction to halt. Other halts that law
  requires (a school crossing warning, for instance) are reached through `required_by`.
  - Reversal signal: the operator names further devices whose instruction is a halt.

All three exceptions are `lifts_duty`. Each node declares the `standing_or_parking` purpose, and the
`purpose_standing_or_parking_halt` / `_move` pair checks it.

## Nodes

**LVMC_11_52_130_A2.**
- The fire lane is `st.curb_zone` of kind `fire_lane`, entered by footprint overlap.
- "Designated and posted … pursuant to the City's Fire Code" is a status reading: the posted zone is
  the evidence of the designation. The Fire Code is outside the corpus and adds no observable condition.
- "Attended or unattended" and "public or private property" are residues of scope `none`.
- Reversal signal: a recording with a posted fire lane that the source cannot record as a curb zone
  (a fire lane painted across a private lot). That would need an atom for a fire lane that is not at
  a curb.

**LVMC_11_52_130_A4.**
- The distance is the ground distance from the vehicle's body to any `st.fire_hydrant`, compared with
  a bound selected by the vehicle's location:
  - twenty feet where angle parking is permitted. That means an `angle_parking` sign governing the
    occupied space, or a space whose `angle_marking` is true; it reuses the index mapping of
    LVMC_11_52_070.
  - twenty feet where no parking is permitted. That means a `no_parking` / `no_standing` /
    `no_stopping` sign whose conditions hold, or a `no_parking` / `no_stopping` / `fire_lane` / red
    curb zone.
  - fifteen feet everywhere else. This is the reading of "parallel parking is permitted": the code's
    ordinary curbside parking where neither of the other two holds.
- The selection is a `Term.cond`, so it is decided only where both bounds agree. An unobserved
  association therefore leaves only the band between fifteen and twenty feet unknown.
- The three "whether or not" spans are residues of scope `none`.
- Reversal signal: the operator holds that "parallel parking is permitted" needs a positive permission
  (a `parking_permitted` sign or a marked parallel space) rather than the absence of the others.

**LVMC_11_52_130_A5.**
- `st.obstruction` of kind `sidewalk_elevator_or_chute`.
- "In front of" and "within a space of five feet on each side" are read together:
  - along the carrier the subject occupies, `prim.region_gap_along` is at most five feet (zero means
    in front);
  - across the carrier, a bound of the rule's own: the ground distance is at most a new parameter,
    `p.curbside_frontage_reach` (one curb-lane width).
- Reversal signal: labels that count a vehicle in a second lane as "in front of" the chute.

**LVMC_11_52_130_A6.** "On or blocking a sidewalk" means footprint overlap with `st.sidewalk`, as in
the index mapping for "upon any sidewalk". A vehicle blocks a sidewalk only by standing on part of it.
- Reversal signal: a labelled blocking that has no overlap.

**LVMC_11_52_130_A7.**
- **The place.** The driveway is `st.driveway_or_alley_entrance` of kind `driveway`, `private_road`
  or `property`. Alley is excluded: an alley is no driveway.
  - The law's "public or private" overrides the ownership clause of DEF-NRS-484A-190.
  - "In front of or within five feet" is the A5 reading plus a plain five-foot ground distance.
- **The owner exception (`lifts_duty`).** It holds for the same entrance the place selects, when the
  source records that entrance as `private`, and with the new declared fact
  `fact.private_way_owner_or_invitee` (kind `permit`, subjects `user_region`).
  - "The parking of a vehicle" is read as any halt of that vehicle there. Reading it literally would
    let the controller park but forbid its briefer halt to load.
  - Reversal signal: the operator rules that a halt which is not parking stays forbidden to the
    controller.
- **The USPS exception from (B).** It is `ru.official_vehicle` of kind `postal` (index mapping from A1)
  with `fact.on_official_business` (reused).
  - "Paragraphs (1) and (7)" stays inside this exception span. It names this node's own paragraph,
    and A1 carries the same words.
- Branches 2 and 3 differ only in the fact; branch 4 shows that a public entrance is outside the
  exception.

**LVMC_11_52_130_A8.** `st.railway_track` of kind `railroad`. DEF-NRS-484A-200 leaves out streetcars.
The ground distance to the track outline (its outermost rails) is the distance to the nearest rail,
at most fifty feet. A halt that an active crossing device directs is excepted through span a6, as
branch_1 shows. Without that, every lawful halt before a crossing would violate this paragraph.

**LVMC_11_52_130_A9.**
- The entrance is `st.fire_station_entrance`, either within twenty feet, or on the opposite side of
  the way within seventy-five feet.
- "Public street or thoroughfare" covers any public way (`st.highway`), so the city-limit clause of
  the street definition does not restrict it.
- **"Opposite side" is read without a new atom.** The road edge on the same way nearest the subject
  must lie on the other side of the subject, across its heading, from the entrance
  (`prim.region_lateral_offset` of opposite sign). This works on one-way and two-way streets alike.
- **"Such station" is read as its entrance**, which is the station's place on the street the opposite
  side faces.
- Reversal signal: the operator holds that the station's whole frontage is meant. That would need an
  atom gap for a fire-station region; it would be filed as `st.fire_station`.

**LVMC_11_52_136.**
- "Shall park" → `drv.motion.standing` (index mapping of LVMC_11_52_050). DEF-NRS-484A-155 has a
  merchandise-loading exception, and it is read through the same open door (a purpose reading).
- The access aisle is `st.parking_space` of designation `access_aisle`. The conditions of
  DEF-LVMC-11-02-030 are read from that designation and marking (a status reading).
- Reversal signal: labelled loading through a rear cargo door, which `sig.door_open` does not observe.

## For the operator

- **New parameter:** `p.curbside_frontage_reach`, 3.5 m, one curb-lane width (A5, A7). It sets how far
  across the carrier a vehicle may stand and still be "in front of" a feature at the roadway's side.
- **New declared fact:** `fact.private_way_owner_or_invitee` (permit, user_region).
- **Readings to confirm:**
  - A4: parallel parking is permitted by default where no angle-parking or no-parking indication
    governs.
  - A7: the owner exception covers any halt, not only parking.
  - A9: "such station" is measured to its entrance.
  - A7 and A9 override the private-ownership clause of DEF-NRS-484A-190 by their own words ("public or
    private driveway"; "any fire station").
- **No gaps filed.** The cheapest change if a reading is refused is an atom gap, `st.fire_station`
  (A9).

<!-- batch-11 -->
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

<!-- batch-12 -->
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

<!-- batch-13 -->
# Plan — batch 13 (iteration 1)

Eight law lines, nine nodes, two new concepts (`drv.interaction.passes_oncoming`,
`drv.position.lateral_intrusion`). No law-local aggregate (`aggregates.jsonl` is empty), no gap,
no composition. Each node's binder is the subject alone. Other road users (the vehicle followed, the
oncoming vehicle, moving traffic) are quantified inside the formulas, so a subject that is alone
is still judged. Every "driver" / "person" span carries an `observable_reading` of category
`agency`. The validator accepts every node and concept.

## NRS_484B_113_3 — yield while backing
**Decision.** The duty applies while the vehicle is backing (`drv.motion.reversing`). While it
backs, it may have no danger-of-crash conflict with two kinds of road user:
- **Moving traffic:** the traffic aggregate, on a highway, not at rest. Conflict uses
  `p.conflict_horizon` / `p.conflict_clearance`.
- **Pedestrians:** any pedestrian, moving or not. Conflict uses `p.pedestrian_yield_horizon` /
  `p.pedestrian_yield_clearance`.

"The right-of-way" is the `standard` span. It is operationalized from DEF-NRS-484A-210
("direction, speed and proximity as to give rise to the danger of a crash") through the
constant-velocity closest-approach primitives.

**Reason.** The line's words carry no "back". Subsection 3 belongs to NRS 484B.113, "Limitations
on backing", so "in every case" is read as every case of backing. This is disclosed as a reading
on the obligation span. Read without it, every driver would owe a universal yield at all times.

**Reversal signal:** the operator rules that subsection 3 binds forward driving too. The
applicability then drops `drv.motion.reversing`.

## NRS_484B_117_1 — no driving on a sidewalk
**Decision.** This node uses the same mapping as the index's "shall not drive within any sidewalk
area" (LVMC_11_22_040_o1):
- The duty applies where the footprint overlaps a sidewalk.
- It is lifted (`lifts_duty`) where the footprint overlaps a driveway or alley entrance that is
  of kind `alley` or recorded `private`.
- The vehicle must be at rest. This is declared as the `requires halt` case
  `within_sidewalk_area`, with its halt / drive / creep witnesses.

**Reason for the entrance test.** "Driveway" is read with DEF-NRS-484A-190 (a private way), so
for driveway-like entrances the `private` attribute decides, not the kind. A private alley is
itself a private way, so kind `alley` admits an alley entrance either way. "Permanent or
temporary" leaves no entrance out. The penalty sentence is boilerplate: it states a sanction and
no conduct.

**Reversal signal:** the operator reads "driveway" by the entrance kind alone. A public lot or
garage entrance (kind `property`, private false) would then also except the duty.

## NRS_484B_127_1 — following too closely (surrogate)
**Decision.** The rule reuses `drv.interaction.follows` and the LVMC_11_12_080_A headway
convention. The longitudinal body gap must be at least the surface-selected headway × the
follower's speed, plus `p.following_closing_time` × the positive closing speed.

**Reason.** "Reasonable and prudent" is the whole duty, so the node is a surrogate. The
"traffic upon the highway" factor is read only through the leader's speed. Grade, curvature and
visibility are not read as "condition of the highway". Both limits are disclosed as a narrowing.

**Reversal signal:** a reviewed convention that scales headway with traffic density or
visibility.

## NRS_484B_127_2 — 500 feet between wide trucks
**Decision.** Subject and followed road user are each a truck or a combination of vehicles
(admitted aggregates) whose full width is at least the literal 80 inches. The qualifier is read
on the whole phrase "truck or combination of vehicles", for both vehicles.

"Whenever conditions permit" is operationalized: the truck has followed the same vehicle
throughout `p.space_opening_time` and is moving. The obligation is a longitudinal body gap of at
least the literal 500 feet. The purpose clause is read through that figure (disclosed narrowing).

Two exceptions lift the duty:
1. **Overtaking.** The truck draws alongside some vehicle or combination within the window ahead
   `p.overtaking_approach_time`. This is a new parameter, because closing in to pass happens
   while still in the lane behind the vehicle.
2. **Multi-lane highway.** The truck is moving on a lane whose count of lanes in its direction is
   at least the literal two.

**Reversal signals:**
- The 80-inch qualifier is held to bind "combination of vehicles" only.
- Labelled overtaking traces show the closing phase is longer than the proposed window.

## NRS_484B_127_3 — caravan / motorcade spacing
**Decision.** Subject: a motor vehicle, or a combination of vehicles ("whether or not towing"
extends it). It must be on a highway and moving, and the trace must declare that it is not in a
business district (`asm.in_business_district` reused, negated).

Caravan membership is a new declared fact, `fact.same_procession_members` (kind `membership`,
`user_pair`), bound to the subject and the member it follows.

"Sufficient space … to enter and occupy such space without danger" is two standard spans:
- **Space:** `p.overtaking_vehicle_length`.
- **Without danger:** `p.overtaking_reentry_headway` × the subject's speed.

Together they reuse the LVMC_11_12_080_B convention for the same notion.

**Reversal signal:** the operator prefers caravan membership as a per-road-user fact. In that
case, pairing by `drv.interaction.follows` alone would carry "each such vehicle".

## NRS_484B_153_2 — opening a traffic-side door
**Decision.** The duty applies while the traffic-side door is open. No moving vehicular traffic
member on a highway may come within `p.door_opening_clearance` in `p.door_opening_horizon`.
These are the LVMC_11_22_090_o1 parameters.

**Reason.** "Board or alight from the side" is read through the open door on that side (a
disclosed reading). The person is not tracked: the conduct is the vehicle's (agency reading).

**Reversal signal:** a source that tracks boarding persons as pedestrians. Boarding could then be
read directly.

## NRS_484B_153_3 — leaving a traffic-side door open
**Decision.** The time since the traffic-side door last opened (`sinceRise`) must be at most the
new `p.door_open_loading_time`. One bound covers both passengers and cargo, because the source
cannot tell which is being loaded (a disclosed reading).

**Reason.** The new parameter was proposed instead of reusing `p.door_open_passenger_time`,
because the words also cover cargo.

**Reversal signal:** the operator prefers the passenger figure.

## NRS_484B_203_1_o1 — passing oncoming vehicles keeping to the right
**Decision.** The duty applies where the subject and another vehicle, both moving, pass each
other abreast with opposed headings. The new concept `drv.interaction.passes_oncoming` carries
that state. The other vehicle must lie on the subject's left (the lateral component of
`rel.bearing`). The o2 spans are `sibling` here.

**Reversal signal:** the gate finds `rel.bearing`'s lateral sign undefined. A lane-based reading
would then replace it.

## NRS_484B_203_1_o2 — half the road on a two-lane highway
**Decision.** The duty applies where the subject's lane, and the opposing lane it reads, each
count at most the literal one lane in their direction, and the subject meets an oncoming vehicle.

"The other's half" is read as each lane the oncoming vehicle occupies against whose direction the
subject moves. The subject's body may not reach across that lane's boundary by more than
`p.half_road_encroachment_tolerance`, which operationalizes "as nearly as possible". The reach
uses the new quantity concept `drv.position.lateral_intrusion`: half-width less the
`prim.region_lateral_offset` magnitude.

Disclosed narrowings:
- Paved shoulders and unmapped lanes are not read.
- Obstructions in the subject's own half are not read.

**Reversal signal:** a centre-line region with geometry in the sources. The half would then be
measured from the centre line instead of the opposing lane.

## For the operator
- **New parameters (provisional values, awaiting review):**
  - `p.overtaking_approach_time` (s)
  - `p.door_open_loading_time` (s)
  - `p.oncoming_heading_tolerance` (ratio)
  - `p.half_road_encroachment_tolerance` (m)
- **New declared fact:** `fact.same_procession_members`. A source must hold convoy or escort
  records for NRS_484B_127_3 to decide.
- **Backing reading:** NRS_484B_113_3 uses the section heading ("Limitations on backing") to fix
  the case of the duty. The line's own words do not say "backing".
- **Surrogate:** NRS_484B_127_1 is marked surrogate. Its verdicts are evidence, not legal
  conclusions.

<!-- batch-14 -->
# Plan — batch 14 (NRS 484B.208, 484B.210, 484B.213)

No law-local aggregates (`aggregates.jsonl` is empty). No new concept records: every manoeuvre
reuses a concept proposed earlier this iteration (`drv.interaction.follows`,
`drv.interaction.passes_alongside`, `drv.motion.at_rest`, `drv.motion.standing`,
`drv.motion.moves_against_carrier`). No gaps. The validator accepts all eight nodes.

## NRS_484B_208_1 — leaving the extreme left lane

**What the node checks.** A motor vehicle keeps to the leftmost lane (ordinal one by
`st.lane_adjacency`) of a controlled-access highway that has at least two painted-marked lanes in
its direction. It travels below the maximum on a speed limit sign governing that lane, using the
ontology's beacon reading. A faster motor vehicle follows it in the same lane
(`drv.interaction.follows(b, s)` plus a speed comparison).

**Timing.** "continue to operate" is read as these conditions holding throughout a window
`p.left_lane_continuation_time` behind the judged observation (`holdsFor .time`). Without the
window, the rule would be violated at the very moment the faster vehicle closes up.

**Knowledge.** "knows, or reasonably should know" is an `observable_reading` (perception) of the
same facts. It is not a surrogate: the knowledge only conditions a concrete duty.

**Exceptions.** All nine exception spans `lifts_duty`:
- (a)(1) is read through `passes_alongside`, so only the abreast phase counts.
- (a)(2) is a new declared intention `int.left_turn` at an intersection on the same highway.
- (a)(4) is a new declared fact `fact.highway_works_on_region`. It is broader than the
  catalogued maintenance and paving facts because it includes construction.
- (b) is operationalized as lane-change gap acceptance (`p.lane_change_critical_gap`): a road
  user in the right neighbour lane, or an obstruction to the right, nearer than the subject's
  speed times the gap. "inclement weather" is disclosed as carried only through what it leaves
  in that lane.
- (c) is read from the instruction atoms that close the right neighbour lane.
- (d) is the emergency-vehicle aggregate plus the reused `fact.on_official_business`.
- (e) is a new assumption `asm.within_city_or_town_limits`. The catalogued city assumption
  leaves out towns.

**The HOV exception, (a)(3).** The referring span is "if the driver complies with the
requirements to travel in such a lane". The defining words are in NRS 484A.460, cited by
`[DEF-NRS-484A-460-2, NRS-484B-323-1]`. The validator reports that `NRS_484B_323_1` is neither
accepted nor planned in this run, so it cannot be composed. The requirements are instead carried
through the definition reference, which is quoted: the Department "Determine[s] the conditions
for use of the lane" (occupants, hours). The node reads those conditions as a
`high_occupancy_lane` zone sign governing the lane whose `prim.conditions_hold` holds for the
subject.

**What would reverse these choices.**
- If `NRS_484B_323_1` becomes available, compose it `as: compliance` on `s17r` in place of the
  zone-sign reading.
- If labelled traces show drivers judged violating within a few seconds of being caught up, drop
  or shorten the continuation window.

## NRS_484B_210_1 — when passing on the right is allowed

**What the node checks.** "may … only under the following conditions" confines a permission, so
the node is a prohibition with the conditions as `meets_duty` exceptions. The act is read as
`passes_alongside(s, v)` with v to the subject's left (`rel.bearing`) and v travelling. The
approach phase is not read, and this is disclosed.

**Conditions.**
- (a) is read through v's left signal (indicator or hand signal), or v yawing left inside an
  intersection. This is an intention reading.
- (b) and (d) read width as recorded lane counts: two or more in each direction, or on a one-way
  roadway.
- "unobstructed" and "not occupied by parked vehicles" are read as no standing vehicle in the
  subject's lane or region, and no obstruction within `p.pavement_obstruction_reach`. No
  relation atom links an obstruction region to a lane, so the reach to the subject is used.
- (c) defines the unmarked pavement P(s) as a paved shoulder, or roadway outside any lane.
  - (c)(1) is `distanceWhile s P(s)` against the literal 200 feet.
  - (c)(2) is `not (P since (P and overlap of an intersection or a private entrance))`. Private
    entrances are those of kind driveway, private_road or property with private true.
- Subsection 4 lifts the 200-foot limit for its six classes on a paved shoulder governed by a
  `shoulder_use_permitted` sign whose conditions hold. Its final qualifying clause is read as
  applying to all six classes.
  - "public transit motor bus" is the bus aggregate with `ru.transit_bus` beside it.
  - The permit vehicle of (b) is a new `permit` fact, `fact.emergency_vehicle_permit`.

**"traffic".** It appears only in "traffic lane" and "traffic is restricted to one direction",
which describe the road and name no road users the duty turns on. It is not claimed as an
aggregate.

**What would reverse these choices.** A labelled pass on the right in the approach phase judged
violating would call for an approach-phase concept.

## NRS_484B_210_2 — passing on the right in safety

**What the node checks.** The act is read as in 210(1). "in safety" is a standard that
qualifies a concrete manoeuvre, so the node is not a surrogate. It is operationalized by the
traffic-conflict technique: no road user may approach within `p.conflict_horizon` to below
`p.conflict_clearance`. Reading safety only as freedom from near collisions is disclosed.

**What would reverse this.** Labels that treat sight or surface as part of safety.

## NRS_484B_210_3 — not leaving the pavement to pass on the right

**What the node checks.** The whole sentence is the obligation span. While passing on the right
(read as in 210(1)), the subject's footprint must not overlap a shoulder recorded unpaved, nor a
highway area that is neither roadway nor paved shoulder. "requires" is read through the movement
actually made.

**What would reverse this.** A source that maps unpaved verges as regions of another kind.

## NRS_484B_213_1 — passing on the left of the center

**When it applies.** The subject occupies and moves against a lane of the opposite direction
(`moves_against_carrier`), which reads the center through DEF-NRS-484A-040's "portion …
allocated to traffic proceeding in the two opposite directions". The lane counts of the two
directions on one highway sum to two, the subject is on no one-way roadway, and it is passing
alongside a vehicle.

**What it requires.** The "unless" standard is the obligation:
- The sight distance and the visibility distance must each be at least the subject's speed times
  `p.passing_sight_time` (MUTCD minimum passing sight distance per unit of speed).
- No oncoming road user, and no vehicle, may come within `p.conflict_clearance` within
  `p.passing_completion_time`.

**Aggregates.** The validator does not accept an aggregate id inside an operationalization. So
"oncoming traffic" is read as any oncoming road user, and the vehicle aggregate is the one the
node already claims on its subject and passing spans.

**What would reverse this.** A labelled pull-out (before abreast) judged violating would need an
approach-phase concept.

## NRS_484B_213_2a, _2b, _2c — no left side in restricted zones

**Shared structure.** Each node has the same obligation: no lane occupied while moving against
its direction. The zone of each paragraph is the applicability, so a subject in its own lane is
compliant and a subject outside the zone is not applicable. Subsection 3 (one-way roadway) is a
`lifts_duty` exception.

**Approach.** "approaching" is read carrier-free: s's velocity points toward the region's
reference point, combined with ground distance. This avoids reading an offset along an opposing
lane.

**Each zone.**
- (a): approaching a crest within the hazard distance, or a curvature above
  `p.curvature_resolution` (a curve named without a size is read as its presence). The hazard
  standard is the sight distance falling below speed times `p.passing_sight_time`, the same
  MUTCD no-passing warrant used in 213(1).
- (b): an intersection or a railroad crossing, traversed or approached within the literal 100
  feet. Streetcar crossings are excluded by DEF-NRS-484A-200.
- (c): a bridge, viaduct or tunnel within 100 feet, with the same sight-distance bound for "the
  view is obstructed".

**What would reverse these choices.** Sources whose intersections carry lanes through them would
let (b) be read inside the intersection as well. That needs no change to the record.

## For the operator

- `NRS-484B-323-1` is named by 484B.208(2)(a)(3) but is neither accepted nor planned in this run.
  The HOV compliance condition is read from the posted lane conditions (`prim.conditions_hold`).
  Once that law is available, replace this with a compliance composition.
- New parameters awaiting review:
  - `p.left_lane_continuation_time` (8 s)
  - `p.lane_change_critical_gap` (2 s)
  - `p.pavement_obstruction_reach` (3.5 m)
  - `p.passing_sight_time` (11 s)
  - `p.passing_completion_time` (10 s)
  - `p.curvature_resolution` (0.001 1/m)
- New declared ids:
  - `int.left_turn`
  - `fact.highway_works_on_region`
  - `fact.emergency_vehicle_permit`
  - `asm.within_city_or_town_limits`
- The validator rejects `ru.aggregate=<id>` in an operationalization's concepts and also rejects a
  bare `ru.aggregate`. As a result, aggregate words inside a standard span cannot be claimed
  there: "traffic conditions" in 208(2)(b) and "oncoming traffic" in 213(1). Both are read over
  all road users instead.
- The `[(4) appended below]` bracket in 484B.210(1)(c)(1) was kept inside a boilerplate span; it
  is not one of the declared display marks.

<!-- batch-15 -->
# Plan — batch 15 (NRS 484B.413(2), 484B.217(2), 484B.220(1)(2), 484B.223(1)(b), (3)(a)(b)(c))

No law-local aggregates (`aggregates.jsonl` is empty). Two new concepts are proposed:

- `drv.lane.enters_neighbour_lane(u, origin, target, side)`: the lane change, read as the event at which the body first reaches the left or right neighbour of the same direction. It is built on `drv.position.enters_region`, `st.lane_adjacency`, exclusion of intersections, and heading along the origin lane, as the `st.lane_adjacency` contract requires. Used by NRS_484B_413_2 and NRS_484B_223_1b. **Reversal signal:** a catalogued lane-change concept, or a source whose lane changes are recognized before the body reaches the next lane.
- `drv.motion.heading_change_since_entry_into_kind(u, kind)`: `headingSince` measured from the moment the footprint first overlaps *any* region of a kind. The proposed `drv.motion.heading_change_since_entry` is per region, so it would restart at every segment boundary of a centre turn lane. That restart would turn a single stay into false "no turn" or "short travel" verdicts. Used by the three NRS 484B.223(3) nodes. **Reversal signal:** maps that always record a centre turn lane as one region.

## NRS_484B_413_2
The obligation is the signal of the side of the change, shown continuously (`sig.turn_indicator` or `sig.hand_signal` at every observation of a `.path` window, which claims `kin.path_length`). The window is 300 ft, or 100 ft where `asm.in_business_or_residence_district` holds (the existing id; "residential" and "residence" district mean the same). It is written as `holdsFor 300ft ∨ (asm ∧ holdsFor 100ft)`, so the verdict is decided at either extreme whether or not the assumption is declared.

The trigger "prior to changing the course" is read as one of two changes:
- **A turn at an intersection.** The heading change since entry, rising past `p.turn_heading_min`, judged at the latest entry through `since`.
- **A lane change.** `drv.lane.enters_neighbour_lane`, judged at that observation.

"Regardless of the weather" is a `none` residue. Both readings are disclosed:
- **Narrowed coverage.** Turns into driveways, departures from the curb or shoulder, and moves onto a shoulder are not read; no concept recognizes them.
- **Late beginning.** The course change is taken to begin at intersection entry, or when the body first reaches the next lane.

**Reversal signal:** a concept that recognizes a turn off the roadway away from an intersection, or the onset of lateral motion. Either would widen the trigger.

## NRS_484B_217_2
- **Subject.** "A driver" is read through the vehicle it drives. The driver definition quotes "in actual physical control of a vehicle", so the subject claims `DEF-NRS-484A-320::vehicle`, with an agency reading. The validator accepted the claim, although "vehicle" is not listed in the definitions table for this law.
- **Prohibited conduct.** Driving on the left side of the highway is read as occupying a lane whose designated direction the vehicle moves against. This reuses the mapping index's reading of NRS_484B_213_2a. Driving "across or on the left side of" the striping is the same occupancy.
- **"Such zone".** The words of 484B.217(1) are not in this line. The zone is read as a lane `m` on the same highway, abreast of the subject, travelled in its own direction. That lane is either governed by a no_passing zone sign that is not an end sign, or striped yellow solid / double_solid / solid_broken on its left (status reading).
- **Subsections 3 and 4.** These are supplementary text inside this line, not corpus nodes. They are carried as `meets_duty` exceptions; both require the striping.
  - Subsection 3: an intersection reached within `p.left_turn_completion_time`, a left signal at entry into the opposing lane, and no oncoming or following traffic within `p.yield_critical_gap` / `p.conflict_clearance`.
  - Subsection 4: a left turn within that time, the left signal, compliance with NRS_484B_413_2 (composition), safety (`p.conflict_horizon`) and no impediment.
- **Lead-in words.** "Except as otherwise provided in subsections 3 and 4" is boilerplate, because the exceptions it introduces are segmented and carried in the same line. "Except where otherwise provided" is a `none` residue.
- **Weak composition.** The NRS_484B_413_2 composition reads 413(2)'s verdict at the observation. It is not engaged unless the subject is turning at an intersection or changing lanes, and then it counts as complied with. The signal itself is carried separately by b3 / c4.

**Reversal signal:** a sign-only zone, where a court applies the subsection 3/4 permissions without striping; that would drop the striping requirement from the exceptions.

## NRS_484B_220_1
On a one-way roadway governed by a one_way sign ("designated and signposted", status reading), the vehicle must not move against the roadway's direction (`drv.motion.moves_against_carrier`). "one-way traffic" names the roadway's restriction, as the `st.one_way_roadway` contract does, so the traffic aggregate is not read. The reading is disclosed: motion across the roadway at a larger angle is not judged. **Reversal signal:** sources that record a one-way direction only on lanes, not on the roadway.

## NRS_484B_220_2
On a roundabout (`st.roundabout`), the vehicle must not circulate clockwise about the roundabout's reference point (`drv.motion.circulates_clockwise_about`). This reuses LVMC_11_43_010_A's mapping, with the island on the left meaning counter-clockwise travel. Disclosed: the reference point stands for the island's centre. **Reversal signal:** roundabouts whose recorded reference point is off the island.

## NRS_484B_223_1b
The trigger is a lane change between lanes whose shared marking is painted ("clearly marked" convention). At the observation the body reaches the target lane, the signal of that side must be shown. Safety is operationalized as:
- every road user in the target lane at a gap of at least the larger speed × `p.lane_change_critical_gap`;
- no closest approach below `p.conflict_clearance` within `p.conflict_horizon`.

"Ascertained" is a perception reading, judged by that outcome. "the driver" is an agency reading. "Traffic" in "lanes for traffic" names the lanes' use and is not read. **Reversal signal:** a requirement that the signal precede the move for a set distance or time. Here it is only required at the observation of entry.

## NRS_484B_223_3a
"may be driven … only for the purpose of" confines the conduct, so it is a duty. The stay is judged when the footprint leaves every centre turn lane. The heading change since first coming onto the centre turn lanes must reach `p.turn_heading_min` to the left. It may do so during the stay (a turn onto the highway) or within `p.left_turn_completion_time` after leaving (a turn from the highway, a new parameter at 6 s). Purpose and agency readings are declared. Two disclosed imperfections:
- A left turn elsewhere within the window after an improper stay counts as the purpose.
- Straight crossing of the lane counts as driving in it.

**Reversal signal:** labelled crossings flagged as violations.

## NRS_484B_223_3b
A left turn from the highway is recognized when the heading change rises past the threshold within `p.left_turn_completion_time` of the last observation in the lane. The subject must have come onto the lane while moving along a non-centre lane (`drv.motion.moves_along_carrier`). The distance continuously travelled on the centre turn lanes at that last observation (`distanceWhile`, `kin.path_length`) must not exceed 200 ft. **Reversal signal:** turns from the highway that begin with an angled entry being misread as turns onto it.

## NRS_484B_223_3c
The rule applies while the subject is on the centre turn lane, has turned past the threshold since coming onto it, and came onto it across the highway rather than along a lane. The distance travelled under those conditions, before any through lane is overlapped (the merge), must not exceed 50 ft. "merging with traffic" is read as the move into the through lane, and the traffic aggregate is not read. **Reversal signal:** onto-highway turns that complete less than `p.turn_heading_min` inside the centre turn lane. Those would escape the rule and would call for a smaller dedicated threshold.

## For the operator
- **New parameter** `p.left_turn_completion_time` (6 s, convention from AASHTO left-turn time gaps), used by NRS_484B_217_2 and 223(3)(a)(b).
- **NRS_484B_413_2 coverage.** The node is partial in substance: turns off the roadway away from intersections, curb departures and shoulder moves are not recognized. A concept for a turn into a driveway or property entrance would close this.
- **NRS_484B_217_2 vehicle claim.** It claims `DEF-NRS-484A-320::vehicle` through the driver definition. The validator accepted it; the selection role may wish to list "vehicle" for this law.

<!-- batch-16 -->
# Batch 16: plan

This batch has 12 nodes for 8 laws. There are no law-local aggregates (`aggregates.jsonl` is empty) and no new concept records. Every node uses only concepts that are already catalogued or were proposed earlier in this iteration. The validator accepts all 12 nodes.

## Nodes

**NRS_484B_223_4a.** Applies when the vehicle's footprint is on a lane of kind `st.turn_lane` (side right) and neither side neighbour of the same direction (`st.lane_adjacency`) is also a right turn lane. That second check is how "single" is read. The obligation span is "must: (a) Be driven" and the place is "in the right turn lane". The words "only for the purpose of making a right turn" describe the subject's own plan to turn, so they are carried by a new declared intention, `int.right_turn`, on the turn lane. It sits on a `meets_duty` exception: the node is compliant where the intention is declared true, violated where it is declared false, and unknown where it is absent.
- *Why not conduct:* reading the purpose from conduct (a later right turn) would need a look-ahead. The ontology sends a subject's turning intention to a declared intention.
- *Reversal signal:* if the operator rules that "purpose" here must be read from conduct, the exception becomes a turn concept read on leaving the lane.

**NRS_484B_223_4b.** The obligation span is the whole of "must: (b) While being driven in the right turn lane, not travel through an intersection". It can't be split, because "must" sits before the condition. The node is judged when the vehicle leaves an intersection x (`drv.position.leaves_region`), where it entered x from the single right turn lane l and l enters x (`st.lane_enters`). The vehicle travelled through x if the magnitude of its heading change since entry (`drv.motion.heading_change_since_entry`) is below `p.turn_heading_min`.
- *Reversal signal:* a labelled recording where a left turn from the right turn lane is judged a violation of (b) rather than (a). That would make "through" mean "not a right turn".

**NRS_484B_227_1_o1 and NRS_484B_227_1_o2.** The line has two obligations: "must be driven only upon the right-hand roadway", and "must not be driven over, across or within any dividing space … or make any left turn, semicircular turn or U-turn".
- *Divided highway:* read from its definition (DEF-NRS-484A-070) as a highway with a `st.median_or_divider` and two distinct roadways on it (`st.on_way`).
- *o1 (right-hand roadway):* read as never moving against the designated direction of a lane or roadway of that highway that the vehicle occupies (`drv.motion.moves_against_carrier`). On a divided highway, the right-hand roadway is the one whose direction is the vehicle's.
- *o2 (dividing section and turns):* read as either the footprint on the median, or, while moving, a heading turned left of the carrier's direction beyond `p.following_heading_tolerance` or opposed to it.
  - The turn is measured against the road's own direction, not as a heading change over a window, so a bend of the highway is not a turn. No turn concept was proposed for this, because the comparison is a one-observation state.
- *Exception:* "except through an opening … or at a crossover or intersection" (`meets_duty`) is carried in both nodes. A vehicle at an opening or intersection crosses or joins the other roadway there.
- *Reversal signals:*
  - A reviewer ruling that the exception qualifies only the "must not" clause would drop it from o1.
  - A manoeuvre concept for turns, if one gets accepted, would replace the heading comparison.

**NRS_484B_250_4_o1.** The stop at an inoperative signal. Applies when the vehicle enters x through a carrier c, and every traffic signal head governing x or c is `dev.inoperative` (at least one exists), read at the entry.
- *Search and place:* the duty is a rule-4c approach search, following the ontology's approach convention. The place is the stop line, else the crosswalk, else the entrance end of c. The search runs back from the entry and ends at the approach start or at the previous entry; the recording's start does not end it. The obligation spells out what makes the duty owed through every carrier, and when missing evidence makes it unknown.
- *Point with a view:* "the point nearest the intersection where the driver has a view of approaching traffic on the through highway" is read as the entrance end of c. An inoperative signal designates no through highway, so the words fix the place only.
- *History boundary:* the scenario expects violated, because the recording shows the entry without a halt. The validator refuses an unknown witness that masks no atom.
- *Reversal signal:* if the gate rules a recording that starts inside the stopping zone is unknown, it would need a masked atom, which no such trace has.

**NRS_484B_250_4_o2.** The yield after the stop. Same trigger and condition as o1, plus "After making such a stop". That is carried in full as the act the words require: a halt (`drv.motion.at_rest`) on the approach carrier before the entry. It is not reduced to compliance with o1, and it is not dropped.
- *Obligation and standard:* the obligation is the entry ("the driver shall proceed"). The standard span "cautiously, yielding to vehicles which have previously completed a stop or are within the intersection" is operationalized two ways:
  - vehicles within x, by the closest-approach conflict test;
  - vehicles that "previously completed a stop", by all-way-stop first-come-first-served order: a vehicle at rest at another entrance, within `p.stop_point_tolerance` of x, whose current halt began before the subject's (comparing `Term.sinceRise` of `drv.motion.at_rest`).
- *Reversal signal:* an operator convention that the yield owed after a stop is to any conflicting vehicle, regardless of halt order.

**NRS_484B_250_1 and NRS_484B_250_2.** Both are judged at the subject's entry into an intersection. Both split "shall yield" (obligation) from "the right-of-way" (standard). This differs from the earlier batch's whole-phrase mapping to `drv.position.enters_region` (rule 7): DEF-NRS-484A-210 puts a standard ("the danger of a crash") into the word, and that standard needs its own operationalization (`prim.closest_approach_within` and `_distance`, with the conflict parameters).
- *250-1:* the vehicle owed precedence is one already in x whose entry carrier lies on no highway the subject's carrier lies on.
- *250-2:* "at approximately the same time" is a standard, bounded by the new `p.simultaneous_arrival_window`. "on the right" is read by `rel.bearing`.
- *Subsection 5:* gives two exceptions (`lifts_duty`):
  - "controlled by official traffic-control devices": a signal head (whatever it displays), stop sign or yield sign governing x or a carrier entering it. The words "controlled by" limit the devices read.
  - Opposite directions with a left turn: directions read through the approach carriers. The subject's intention is `int.left_turn`. The other vehicle's intention is read from its signal, and its turn under way from `drv.motion.heading_change_since_entry`.
- *Cross-reference:* "Except as otherwise provided in subsection 4 [NRS-484B-250-4]" is settled node by node, as `no_effect` with reason `disjoint` for both NRS_484B_250_4 nodes. Subsection 4 applies only at an intersection with an installed signal, which these nodes' own exception excludes. The cross-reference keeps subsection 4's own duties there; it does not carry subsections 1 and 2 to dark-signal intersections.
- *Reversal signal:* an operator reading that subsections 1 and 2 also apply at dark-signal intersections. That would turn the entries into `unless` compositions reading `rule`.

**NRS_484B_253_o1.** The left-turn yield. Applies when the vehicle is within x, `int.left_turn` is declared at x, and the vehicle is moving. It is violated where an opposite-direction vehicle that is within x, or is an "immediate hazard" (time to arrival within `p.yield_critical_gap`), conflicts with it by the closest-approach test.
- The permission "but such driver, having so yielded and having given a signal when and as required, may make such left turn" is not another node's obligation, so it cannot be marked `sibling`. It is carried as `meets_duty` exceptions with a `permits` case, `left_turn_after_yielding`.
- "when and as required" is a compliance composition with NRS_484B_413_2.
- *Reversal signal:* a gate check showing that the permits case is wider than the duty.

**NRS_484B_253_o2.** The opposing traffic's yield to the turning vehicle, judged at the subject's entry. The turning vehicle v is quantified, not a binder, and must meet all of these:
- it was already within x before the subject entered (this is how "having so yielded" is read);
- it showed a left signal;
- it complies with NRS_484B_413_2 (map `s ↦ v`);
- it is moving and turning left (`kin.yaw_rate` above `p.yaw_rate_resolution`).

o1 is not composed: o1 reads its subject's declared intention, and Core refuses an intention read through a composition that maps the subject elsewhere.
- *Reversal signal:* a review ruling that "having so yielded" must be the o1 yield test applied to v.

**NRS_484B_257_1_o1 and NRS_484B_257_1_o2.** The exception "Except when traffic is being controlled by a police officer or a traffic-control signal" (`lifts_duty`) is in both nodes. It is read as `dev.human_direction` with role `police_officer` governing x or the approach carrier, or `drv.control.stop_go_signal_operating` for x. The "traffic" aggregate is claimed there.
- *o1:* the approach search of rule 4c.
  - At a stop sign, the halt is due.
  - At a yield sign, the halt is due only where a vehicle on the through highway (`drv.road.priority_way_at`) conflicts with the subject at its entry. This follows NRS_484A_450_3's reading.
  - The node declares the `device_instruction` purpose and plans its on/off witnesses.
- *o2:* the yield while the subject is moving within x.
  - The condition "After having stopped or, in the event of a yield sign, slowed or stopped" is carried in full. Slowing is a deceleration clear of zero, using the new `p.deceleration_resolution`.
  - It yields to vehicles that entered x from the through highway, or are an immediate hazard on it (`p.yield_critical_gap`), using the right-of-way conflict test.
- *Reversal signal:* a labelled yield-sign case where slowing without halting is judged a violation despite no conflict.

## For the operator

- **New parameters** (proposed with values, awaiting review):
  - `p.simultaneous_arrival_window`: 2.0 s, follow-up headway, used by NRS_484B_250_2.
  - `p.deceleration_resolution`: 0.3 m/s², acceleration noise floor, used by NRS_484B_257_1_o2.
  - All other parameters are re-proposals of this iteration's earlier values, unchanged.
- **New declared intention:** `int.right_turn` (NRS_484B_223_4a), the mirror of `int.left_turn`.
- **The two readings that most decide verdicts:**
  1. NRS-484B-250(5)'s "Except as otherwise provided in subsection 4" is read as keeping subsection 4's own duties, so `no_effect` / `disjoint` for subsections 1 and 2.
  2. "Intersections controlled by official traffic-control devices" covers installed signal heads whatever they display, plus stop and yield signs.
- **History-boundary witnesses** for NRS_484B_250_4_o1 and NRS_484B_257_1_o1 expect `violated`. The validator admits an unknown witness only when it masks an atom. If Core's approach search instead reports unknown when the recording begins inside the stopping zone, these two witnesses need the convention stated.
- **"the point nearest the intersection where the driver has a view of approaching traffic"** (in NRS-484B-250-4 and NRS-484B-257-1) is read as the intersection edge of the approach carrier. The view itself is not checked against `st.sight_distance`.

<!-- batch-17 -->
# Plan — batch 17 (iteration 001)

Eleven nodes for eight laws. I proposed no new concepts: every manoeuvre or state these nodes read is a concept that this iteration already proposed (`drv.motion.at_rest`, `drv.position.enters_region`, `drv.road.yield_controlled_carrier`, `drv.road.priority_way_at`, `drv.control.stop_go_signal_operating`, `drv.interaction.wholly_behind`, `drv.interaction.in_path_ahead`). No law-local aggregates (`aggregates.jsonl` is empty), no gaps.

## NRS_484B_257_2_o1: stop or yield before entering a signed intersection that is not part of a through highway
- **What it requires.** The duty is searched for in the past, under the ontology's approach convention. The event is the entry into intersection x through a carrier governed by a stop sign or a yield sign.
  - **Place:** the stop line marking that carrier, else its crosswalk, else its entrance end.
  - **Act:** a halt where a stop sign governs. Where only a yield sign governs, a halt is owed only if a vehicle not obligated to stop or yield is in conflict at the entry.
  - **Search bound:** the search ends at the approach start or at the previous entry.
- **"Although not a part of a through highway":** read as no highway at x being `drv.road.priority_way_at`.
- **"In compliance with the manner prescribed in subsection 1":**
  - The validator refused to treat it as a `definition` reference, so it is now a `compliance` composition with `NRS_484B_257_1_o1`.
  - `NRS_484B_257_1_o2` is marked `no_effect` (disjoint), because subsection 1 engages only at through highways and this node only where there is none.
  - That compliance is therefore vacuous on this node's own approaches. So the node carries the halt place itself, in subsection 1's order.
- **History boundary.** The scenario expects `violated`, which is what the recording alone decides. The validator admits `unknown` only for a masked atom.
- **Reversal signal:**
  - If the operator reads "although not a part of a through highway" as descriptive rather than limiting, drop condition g.
  - If the coder cannot write a compliance composition with a rule that is never engaged here, replace it with the `definition` reference this plan first used.

## NRS_484B_257_2_o2: proceed cautiously, yielding to non-obligated vehicles
- **Shape.** The single obligation span is "and shall proceed". "yielding to vehicles not so obligated" is a condition naming the road users the duty concerns.
- **"Not so obligated":** the vehicle's approach carrier is not a `drv.road.yield_controlled_carrier`. For a vehicle already within x, this is the carrier it held just before its latest entry.
- **"Immediate hazard":** a closest approach within `p.yield_critical_gap` and under `p.conflict_clearance`.
- **"Cautiously":** I operationalized it as no serious conflict (`p.conflict_horizon`) with any road user while moving within x. It is not marked surrogate: I read caution as a manner of motion, not a state of mind.
- **Reversal signal:** a reviewer classing "cautiously" as a state-of-mind standard. The node then becomes surrogate.

## NRS_484B_260: entering a highway from a private way
- **Trigger.** "About to enter or cross" is read through the movement itself (`observable_reading` intention): the entry onto a roadway of highway h, with the motion after it, coming from a driveway or alley entrance whose **private** attribute is true. The private attribute carries DEF-NRS-484A-190; the entrance's kind does not.
- **Yield.** It is not proceeding while a vehicle on h approaches within `p.yield_critical_gap` under `p.conflict_clearance`. This mirrors `LVMC_11_20_060_o3`.
- **Reversal signal:** labels that judge the yield only at the first overlap of the roadway.

## NRS_484B_263_o1 and NRS_484B_263_o2: entering or exiting a controlled-access highway
- **Two nodes.** There are two "shall" spans: "shall yield" and "shall continue to yield".
- **Entering or exiting:** the move between a ramp lane and a through lane of a road user that occupies an `st.controlled_access` region. "Exit" is therefore read as moving from the through lanes into the exit lane. A trigger narrowing that said so was refused by the validator, so the reading lives in the element.
- **o1** judges the entry observation against "immediate hazard" (`p.yield_critical_gap`).
- **o2** judges every observation while the subject straddles the two lanes and is moving. "Until the driver may proceed with reasonable safety" is operationalized with `p.conflict_horizon`. "That traffic" claims the traffic aggregate beside the vehicle aggregate.
- **Reversal signal:** a reading of "exit" as leaving at the ramp terminal. That needs a new place for the yield.

## NRS_484B_267_1a, 1b_o1, 1b_o2 and 1c: on the immediate approach of an emergency or regulatory vehicle
- **Shared lead-in:**
  - The approaching vehicle is the authorized-emergency-vehicle aggregate, or `ru.official_vehicle` of kind `regulatory_agency`.
  - Its lit lamp must be red, flashing and front-facing. This is borrowed from DEF-NRS-484A-480-3 by a `definition` reference.
  - The equipment standards are omitted under `equipment_specification_of_observed_use`.
  - "Immediate approach" is operationalized with `p.siren_warning_horizon` and `p.siren_warning_clearance`, reused from this iteration.
  - The law-enforcement officer is `dev.human_direction` with role `police_officer`. Each node reads "otherwise directed" as an indication other than its own act.
- **1a.** Yielding means not proceeding while in conflict with the emergency vehicle (`p.conflict_horizon`). **Reversal signal:** pull-over manoeuvres labelled compliant but judged violated by 1a.
- **1b_o1: the position.** This node carries no `no_effect` entry: the validator refused one, because "this paragraph" names no law. The position is required once the approach has lasted `p.pull_over_time` (new parameter). It is:
  - parallel, using `p.curb_parallel_heading_tolerance`;
  - at the right edge: on the shoulder beyond the right road edge, or on the roadway within `p.pull_over_edge_offset` (new parameter) of it;
  - clear of any intersection.

  "Except as otherwise provided in this paragraph" is a scope-none residue. The position is met at the roadway edge as well, so the second sentence never relieves this duty.
- **1b_o2: not on a signed paved shoulder.**
  - "Stop" is the prohibited stop of DEF-NRS-484A-260, so its exceptions are carried: conflict with other traffic, and directions of an officer or a device.
  - The signage is a `shoulder_use_permitted` regulatory sign.
  - The class list of NRS 484B.210(4) and its reference are residues: no atom reads which classes a sign's legend names.
- **1c.** It requires being at rest from the end of the pull-over time until the subject lies wholly behind the vehicle. "In such position" is a `compliance` composition with `NRS_484B_267_1b_o1`. It declares the `requires` halt case `emergency_vehicle_not_yet_passed` with its halt, drive and creep witnesses.
- **Reversal signal:** labels showing that drivers must stop before `p.pull_over_time`. Shorten that parameter rather than restructure.

## NRS_484B_600_1a: basic speed rule (surrogate)
- **Why surrogate.** The standard is the whole duty.
- **The bound** reads each named factor by degree:
  - stopping distance against sight, visibility and headlamp reach in darkness, with the deceleration chosen by ice, wet or dry;
  - stopping distance against the gap to any road user in the path ahead;
  - lateral acceleration in a bend;
  - lane-keeping margin against lane width.
- **Narrowings.** "Other highway conditions" is read only through curvature, sight distance and darkness; grade is not read. The traffic aggregate could not be named in an operationalization's concepts: the validator rejected both the qualified and the bare form. So "the traffic" is read as any road user in the path ahead, which the definition's breadth supports.
- **New parameters:** `p.stopping_deceleration_dry`, `p.stopping_deceleration_wet`, `p.stopping_deceleration_ice`, `p.curve_lateral_acceleration`, `p.lane_keeping_deviation_per_speed`, `p.headlamp_sight_distance`.

## NRS_484B_267_2a: slowing on approaching a moving or preparing emergency vehicle
- **Trigger.** The subject is approaching the vehicle, which is moving or "preparing to move". The latter uses the section's own definition: visible from the subject (`rel.visible`), and showing a movement, a hand signal, or a turn indicator (my reading of the open list).
- **Obligation.** Comply with `NRS_484B_600_1a` (`compliance` composition), or be decelerating beyond `p.deceleration_resolution`.
- **Residue.** "arriving at or leaving the scene" is a scope-none residue: it gives examples of moving.
- **Note.** This node composes a surrogate, so its verdicts carry the surrogate's evidential status.
- **Reversal signal:** the operator excluding surrogate rules from compliance composition. The "reasonable and proper" span would then need its own operationalization.

## For the operator
- **New parameters awaiting review:** `p.pull_over_time`, `p.pull_over_edge_offset`, and the six speed-rule parameters listed under 600(1)(a). The values are provisional, from the conventions stated.
- **History boundary in 257-2 o1.** The ontology's search convention gives `unknown` when the search reaches the recording start inside the stopping zone. The validator admits only decided verdicts for `history_boundary`, so the scenario expects `violated`. Please reconcile the two.
- **No way to name an aggregate in an operationalization.** An operationalization's concepts cannot name `ru.aggregate=…` in either form. A standard whose factor is an admitted aggregate, such as "the traffic" in 600(1)(a), cannot claim it.
- **No atom for a sign's class list.** A sign's legend class list (which vehicles a `shoulder_use_permitted` sign allows) has no atom independent of a road user meeting it. NRS 484B.267(1)(b)'s reference to NRS 484B.210(4) stays a residue.

<!-- batch-18 -->
# Plan — batch 18 (NRS 484B.267(2)(b)–(f), NRS 484B.270(1), (2)(a), (2)(b))

There are 12 nodes in `blueprint.jsonl`. `aggregates.jsonl` is empty: these laws need no aggregate of their own, and every road-user class they use is already admitted. In the last validator run, 11 nodes are accepted and 1 is returned (`NRS_484B_267_2f_o2`, explained below). `NRS_484B_267_2e` is accepted as a gap record.

## Nodes

**NRS_484B_267_2b — "Proceed with caution".** Decision: split into an obligation span "(b) Proceed" and a standard span "with caution". "Proceed" is read as not `drv.motion.at_rest`. "With caution" is a surrogate: no closest approach to the emergency or regulatory vehicle within `p.conflict_horizon` below `p.conflict_clearance`. The shared 267 trigger has these parts:
- "Approaching" means a closest approach within `p.siren_warning_horizon` below `p.siren_warning_clearance`, whichever party moves.
- "Preparing to move" uses the definition in subsection 4.
- The flashing lights come from DEF-NRS-484A-480-3: a red flashing lamp visible from the front.
- The "including, without limitation" list is a residue with scope none.
- The law-enforcement direction is a `lifts_duty` exception.

Reason: the text gives no measure of caution, and conflict avoidance toward the protected vehicle is the closest observable stand-in. Reversal signal: an accepted library definition of "caution", or a sibling 267 node that reads caution through speed instead of clearance.

**NRS_484B_267_2c — "Be prepared to stop".** Decision: the obligation span is "to stop", with stop meaning complete cessation of movement (DEF-NRS-484A-255), as `drv.motion.at_rest`. "Be prepared" is a surrogate: s can stop short of the protected vehicle in its path ahead. That means the gap is at least the distance covered at `kin.speed` over `p.perception_reaction_time`, plus the braking distance at `p.stopping_deceleration_dry`. Reason: "prepared" is a capability, and the stopping-distance envelope is its standard observable form. Reversal signal: a definition of "stop" in the run that means slowing rather than coming to rest, or a reviewer reading "prepared" as a speed cap.

**NRS_484B_267_2d — not drive abreast of or overtake.** Decision: this applies only when the protected vehicle is moving (not at rest) in the same direction (`rel.same_direction`, `p.following_heading_tolerance`). It is violated by longitudinal overlap ("abreast") or by `drv.interaction.passes_from_behind` ("overtake"). Reason: both verbs have direct observable readings in the library. Reversal signal: a reading of "abreast" that requires lateral adjacency in a neighbouring lane, rather than any longitudinal overlap.

**NRS_484B_267_2e — drive in a lane not adjacent to the lane of the protected vehicle.** Decision: this is a gap record. "Adjacent" needs a relation between two lanes that lie side by side and share a boundary. `st.lane_adjacency` only counts lanes in a direction, `st.centre_line` covers only the centre marking, and `st.region_geometry` has no adjacency predicate. The proposed atom is `st.lane_beside` (distinction: place). "If possible" is read through `p.pull_over_time`. The "unless ... unsafe or impossible" clause is read as no gap of at least `p.lane_change_critical_gap` in the target lane, or visibility, ice or snow conditions. Reason: without a lane-to-lane adjacency atom, the duty cannot be coded without making one up. Reversal signal: `st.lane_beside`, or an equivalent, is admitted. The node can then be coded unchanged apart from the atom.

**NRS_484B_267_2f_o1 — on approach: proceed as required by subsection 1.** Decision: "(1) Approaches the driver's vehicle" is the condition, and the obligation is compliance with NRS_484B_267_1a, 1b_o1, 1b_o2 and 1c (all accepted). The reference words are their own span, as the validator requires. Reason: the paragraph adds no duty of its own beyond pointing back to subsection 1. Reversal signal: subsection 1 nodes are re-split, so the composed ids would need updating.

**NRS_484B_267_2f_o2 — on stop: proceed as required by NRS 484B.607.** Decision: this is the same shape as f_o1, with condition "(2) Stops", and it composes NRS_484B_607_1a–1d. The validator returns it because those nodes are neither accepted nor in this plan. Reason: any other way of coding it would restate 484B.607 inside 267 and give two sources of truth. Reversal signal: NRS 484B.607 nodes are accepted under these ids, and this node then validates as written.

**NRS_484B_270_1 — not intentionally interfere with a lawful rider.** Decision:
- Subject: a motor vehicle. Protected user: the bicycle, electric bicycle and electric scooter aggregates.
- "Lawfully": a `lawful` rule set (scope every, who r).
- "Interfere": a close approach to the rider, read through the closest-approach primitives.
- "Shall not intentionally" is a surrogate: the interference is counted only where s keeps its course without braking (`kin.accel_longitudinal` above minus `p.conflict_response_deceleration`) and is not at rest. Intention is recorded as an observable_reading narrowing.

Reason: intent cannot be observed, and keeping course into a conflict without any response is the standard trace evidence for it. Reversal signal: an accepted intention model in the library, or a reviewer reading "interfere" as forcing the rider to brake rather than closing on the rider.

**NRS_484B_270_2a_o1 / NRS_484B_270_2a_o2 — due care, and moving to the immediate-left lane where there is more than one lane.** Decision:
- o1 reads "exercise due care" as a surrogate: no contact, and the rider is not forced into evasive braking.
- o2 reads "move the vehicle to the lane to the immediate left" under condition (a): the count of lanes in the rider's direction is more than the literal one. The requirement holds only where that lane is available and the move is reasonably safe.
- The due-care lead-in is read under each item's lane condition. One line uses (a) "more than one lane" and the other uses (b) "only one lane", so together they cover every lane count without overlap.
- "Traffic" in "lanes for traffic" is not claimed as an aggregate: it names the lanes' use, not road users.

Reason: the lead-in duty attaches to the overtaking itself. Splitting it by item keeps each node with a single applicability. Reversal signal: a reviewer reading the lead-in as a separate unconditioned duty. That would merge the two due-care obligations into one node with no lane condition.

**NRS_484B_270_2b_o1 — due care where there is only one lane.** Decision: this uses the same surrogate as 2a_o1 (no contact, and no rider braking at or below minus `p.conflict_response_deceleration`). The condition is a lane count of one in the rider's direction. Reason and reversal signal: as for 2a_o1.

**NRS_484B_270_2b_o2 — pass to the left, at a safe distance of at least 3 feet.** Decision: the rider lies on s's right (`rel.bearing`) while s passes alongside. `rel.surface_gap` (the distance "between any portion of the vehicle and the bicycle") must be at least the larger of the literal 3 ft and `kin.speed s` × `p.bicycle_passing_clearance_per_speed`.

The final sentence becomes:
- a `permits` case, carried on the permission span, for passing left of the centre or in a no-passing zone;
- "if it is safe", read as no other road user's closest approach below `p.conflict_clearance` within `p.passing_completion_time`;
- compliance compositions with NRS_484B_213_1, 213_2a, 213_2b, 213_2c and 217_2 for "Except as otherwise provided".

Reason: "safe distance" is a standard with a floor and is not just the floor. The speed-graded part keeps it from collapsing into the 3-foot literal. Reversal signal: a reviewer holding that 3 feet is the whole standard. Setting `p.bicycle_passing_clearance_per_speed` to 0 then gives that reading without any structural change.

**NRS_484B_270_2b_o3 — not move back to the right until safely clear.** Decision: the node applies after s has overtaken the rider (`passes_from_behind`, with the rider wholly behind s since then). "Move again to the right side" means entering the lane the rider occupies, or entering the rider's path ahead (`drv.interaction.in_path_ahead b s`); the second covers a pass made within a wide lane. "Safely clear" means `rel.surface_gap` is at least `kin.speed b` × `p.overtaking_reentry_headway`. Reason: the right side of the highway matters here only as the place where the rider rides. Reversal signal: a library atom for "right half of the roadway". That would allow a literal reading of "right side of the highway" that does not depend on the rider's lane.

## For the operator

- **NRS_484B_267_2f_o2 stays returned** until nodes NRS_484B_607_1a, 1b, 1c and 1d are accepted. The node is complete otherwise: once those ids exist, it validates with no changes. If 484B.607 is split under other ids, only the four `compositions` entries need renaming.
- **NRS_484B_267_2e is a gap record.** It proposes the atom `st.lane_beside`: two lanes of one roadway lying side by side and sharing a lane line (distinction: place). Its nearest existing atoms are `st.lane_adjacency`, `st.centre_line` and `st.region_geometry`. None of them states adjacency between two specific lanes.
- **New parameter proposal `p.bicycle_passing_clearance_per_speed`** (0.05 s; lateral clearance per unit of the passing vehicle's speed, so about 0.75 m at 15 m/s). It is used in 270_2b_o2 for both "safe distance" spans, alongside the 3 ft literal. New in this batch and not yet in the catalogue: `p.overtaking_reentry_headway` (2.0 s) and `p.passing_completion_time` (10.0 s). All other parameters reuse catalogue names and values.
- **Readings a reviewer may want to override:**
  - "Stop" in 267_2c means complete cessation (DEF-NRS-484A-255).
  - "Approaching" in 267 means a closest approach, whichever party moves.
  - The 270(2) due-care lead-in is split by each item's lane condition, (a) or (b).
  - "Traffic" in "lane for traffic" is not claimed as an aggregate; the validator also rejects `ru.aggregate=…` in operationalization concepts.
  - In 270_2b, the authorization to pass left of the centre or in a no-passing zone is a `permits` case on o2. It lifts no duty in this node; it is for the rules that forbid those manoeuvres (213, 217 and the no-passing-zone rules) to read.

<!-- batch-19 -->
# Plan — batch 19 (iteration 1)

Ten nodes over eight law lines. No law-local aggregates, no new concepts, no gaps. Every concept used is one an earlier batch of this iteration proposed (`drv.motion.at_rest`, `drv.position.enters_region`, `drv.position.leaves_region`, `drv.interaction.passes_from_behind`, `drv.interaction.wholly_behind`). The harness validator accepts every node.

## NRS_484B_297_6_o1 — keep to the sidewalk side while detouring (subsection 6(a))
- **What the line holds.** Two duties, (a) and (d), so it gets two nodes. It also holds three permissions: to proceed with due care, (b) and (c).
- **The trigger.** "A pedestrian walking … on a sidewalk who encounters an obstruction … may proceed … on the immediately adjacent highway to move around such an obstruction" is read through conduct:
  - The pedestrian left a sidewalk lying on highway h (`drv.position.leaves_region`).
  - At that moment its body was within `p.obstruction_reach` of an `st.impassable_section` lying on h.
  - It has overlapped no sidewalk since (`since`).
  - It now occupies a travel region on h.
  - The purpose "to move around" is disclosed as an `observable_reading` of category purpose.
- **Obstruction.** "Obstruction to his or her mobility" maps to `st.impassable_section`, whose contract ("cannot traverse on foot (missing, broken, closed or too narrow)") is the law's own example. An object that impedes only one person but is traversable on foot is not read; this is disclosed as a narrowing.
- **Duty (a).** The pedestrian's body must stay within `p.detour_side_offset` (proposed) of a sidewalk or impassable section on h. That bound operationalizes "as possible".
- **Permission (c).** This is the `meets_duty` exception: the pedestrian is in a bicycle lane, and an impassable section on h lies across its heading between it and a sidewalk. The lateral offsets from the pedestrian have one sign, and the section's offset is no larger. It is declared as the `permits` case `travel_in_bicycle_lane`, which NRS_484B_270_3_o1 reads.
- **Residues.** "with due care" and (b) are `scope: none` residues. They qualify only the permission to proceed, or the direction of travel, so the duty is the same either way.
- **Reversal signal.** A witness where the map's sidewalk polygon is cut at the impassable section and distance to the section misreads the side position. Another would be an operator ruling that "between the lane and the sidewalk" needs a region-to-region relation atom; that would turn (c) into an atom gap and block NRS_484B_270_3_o1 with it.

## NRS_484B_297_6_o2 — return to the sidewalk (subsection 6(d))
- **Applicability.** The same detour applicability as o1.
- **"As soon as practicable."** It is violated where, for the whole window `p.sidewalk_return_time` (proposed):
  - the pedestrian stayed off the sidewalk;
  - a sidewalk of h was within `p.sidewalk_reach` (re-proposed with the earlier batch's value and convention);
  - no impassable section was within `p.obstruction_reach`.
- **Residues.** (b) and (c) do not change this duty; both are `scope: none` residues.
- **Reversal signal.** A labelled recording where a pedestrian is stopped from returning by something other than the impassable section, such as a parked car at the curb. That is the disclosed narrowing.

## NRS_484B_270_3_o1 — yield to riders and detouring pedestrians in the lane
- **Who is protected.** A road user of the bicycle, electric bicycle or electric scooter aggregate on a bicycle lane or path. Also a pedestrian for which the case `travel_in_bicycle_lane` of NRS_484B_297_6_o1 holds. That pedestrian is named by "a pedestrian as provided in subsection 6 of NRS 484B.297", which is composed `as: condition`, `reads: case`.
- **NRS_484B_297_6_o2.** It is disposed of as `no_effect` `cumulative`. Its return duty binds the pedestrian and relieves the driver of nothing. Its map is empty because the pedestrian is not a binder of this node.
- **"The right-of-way".** This is the standard. Following DEF-NRS-484A-210's "danger of a crash", it is operationalized by closest approach with `p.conflict_horizon` and `p.conflict_clearance`. "Yield" is the vehicle being at rest while the conflict holds.
- **Which lane.** "The pathway or lane" is read as the bicycle lane or path the next sentence names.
- **No `requires` case declared.** This follows the earlier yield nodes, such as LVMC_11_40_180_C_o1, because a stopped car's own conflict prediction changes with its motion.
- **Reversal signal.** Gate evidence that a `requires` halt case is expected for every yield node.

## NRS_484B_270_3_o2 — stay out of the bicycle lane
- **Obligation.** "enter, stop, stand, park or drive within" is read as any presence of the footprint in a bicycle lane or path, moving or halted (disclosed reading).
- **Which "stop" definition.** "Stop" is used here as a prohibition, so DEF-NRS-484A-260 governs, not -255 ("when required"). Its built-in exception is carried whole:
  - Conflict with other traffic is handled as exception (c).
  - A police officer's direction is handled as exception (e).
  - A device halt is the vehicle at rest while a stop sign, or a signal head showing circular_red, red_arrow or flashing_red, governs a travel region the vehicle occupies.
- **`requires` halt case.** That device halt creates the case `halted_for_device_in_bicycle_lane`, with stop_* witnesses.
- **The six exceptions (a)–(f).** Each is `meets_duty` with its own `permits` case, so that NRS_484B_270_4 can read them:
  - (a) An alley or private-driveway entrance is occupied within `p.driveway_access_time` (proposed) ahead or behind.
  - (b) `ru.disabled`.
  - (c) A traffic conflict at the observation or within `p.conflict_avoidance_time` (proposed) behind it.
  - (d) The catalogued fact `fact.on_official_business` is reused. Its meaning, operation on the official business of the operating service, is the words' meaning.
  - (e) A police officer's indication is complied with.
  - (f) The catalogued fact `fact.emergency_at_hand` is reused.
- **No purpose declared.** The standingOrParking purpose is not declared: moving in the lane is violated too, so the purpose witness pair (halt violated, move not violated) cannot exist.
- **Reversal signal.** An operator ruling that the device-halt exception should be read through `required_by halt` rather than device atoms.

## NRS_484B_270_4 — no entering or crossing an intersection from the bicycle lane
- **Duty.** While the footprint overlaps a bicycle lane or path:
  - entering an intersection (`drv.position.enters_region`) is violated;
  - moving while in one is violated.
- **`requires` halt case.** This yields the case `within_intersection_in_bicycle_lane`.
- **"Except as otherwise provided in subsection 3".** Decided node by node:
  - The six `permits` cases of NRS_484B_270_3_o2 are composed `as: exception`, `reads: case`.
  - NRS_484B_270_3_o1 (the yield duty) is `no_effect` `cumulative`, because it permits no driving within the lane.
- **Reversal signal.** A rejection of several case compositions of one rule on one reference span.

## NRS_484B_270_5a, NRS_484B_280_1a — due care to avoid collisions (surrogates)
- **Reading.** "Exercise due care" is the whole duty and a state-of-mind standard, so the node is a **surrogate**. It holds when there is no contact (`rel.contact`). Where a conflict is predicted, the vehicle must also be at rest or braking at `p.conflict_response_deceleration`.
- **Parameters.** Riders use the vehicle conflict parameters. Pedestrians use the pedestrian crossing-conflict parameters.
- **Reversal signal.** The operator separates the evaluation of surrogates differently.

## NRS_484B_280_1c — proper caution on observing a pedestrian (surrogate)
- **"Upon observing".** Read as `rel.visible` (perception reading).
- **Places.** Each place is a reach `p.pedestrian_vicinity_reach` (proposed) to one of:
  - a highway ("highway, street or road" together cover every highway);
  - a transit stop;
  - a travel region governed by a school or school_crossing zone sign (status reading);
  - a crosswalk.
- **Boarding.** "In the act of boarding" is the pedestrian within `p.boarding_reach` (proposed) of a bus, or of a vehicle-aggregate transit bus, that shows an open door. Rail vehicles are left out because DEF-NRS-484A-320 excludes devices used on stationary rails.
- **Residue.** "marked in accordance with NRS 484B.363" is a residue, since that law is outside the corpus.
- **Caution.** Operationalized like due care.

## NRS_484B_270_7a — intentional interference (surrogate)
- **Reading.** Intent is read through the rider moving into a predicted conflict that makes the motor vehicle brake at `p.conflict_response_deceleration`. The node is a surrogate because intent is a state of mind.

## NRS_484B_270_7b — overtaking a motor vehicle only safely
- **The act.** Overtaking and passing is `drv.interaction.passes_from_behind`, which is an event concept with no `act` record, so no `occasion` is declared.
- **"Safely".** The standard is read over the pass: since the latest observation at which the rider lay wholly behind the vehicle (`drv.interaction.wholly_behind`), there must be:
  - no contact;
  - wherever the two are abreast, a lateral surface gap of at least `p.bicycle_passing_clearance` (door-zone convention).
- **Narrowing.** Danger to the rider from other road users is not read; this is disclosed.
- **Reversal signal.** An occasion-style evaluation is required for event concepts after all.

## For the operator
- **Parameters proposed in this batch** (values await review): `p.obstruction_reach`, `p.detour_side_offset`, `p.sidewalk_return_time`, `p.driveway_access_time`, `p.conflict_avoidance_time`, `p.pedestrian_vicinity_reach`, `p.boarding_reach`. Every other parameter is re-proposed exactly as the earlier batch proposed it.
- **The permissions in NRS 484B.297(6).**
  - The permission to proceed on the highway and permission (b) (any direction, regardless of traffic) are not declared as cases.
  - LVMC_11_30_090 and LVMC_11_30_100 (walking on the roadway, facing traffic) may need them as exceptions. If so, re-plan 297-6 with `permits` cases on those spans in a node whose duty they do not contradict.
- **"Area between the lane and the sidewalk".** It is read from the pedestrian's lateral offsets to both regions, not from a region-to-region relation. If that is ruled out, (c) becomes an atom gap ("region lies between two regions") and blocks NRS_484B_270_3_o1.
- **Definition of "stop" for NRS-484B-270-3.** The table marks it ambiguous between DEF-NRS-484A-255 and -260. It was resolved by each definition's stated scope: the word is used as a prohibition here, so -260 applies.

<!-- batch-20 -->
# Plan — batch 20 (NRS 484B.290, 484B.287(1)(a)–(e), 484B.350(1)(a)–(b))

No new concept, aggregate, assumption, intention, fact or gap. Every concept called was proposed
earlier in this iteration and is reused by its id: `drv.motion.at_rest`,
`drv.motion.moves_along_carrier`, `drv.motion.moves_across_carrier`,
`drv.position.enters_region`, `drv.interaction.in_path_ahead`,
`drv.control.stop_go_signal_operating` and `drv.road.yield_controlled_carrier`. One new parameter
is proposed, `p.pedestrian_encounter_reach`. Every other parameter is proposed again exactly as
the earlier batches proposed it. `aggregates.jsonl` is empty.

## NRS-484B-290 — three nodes

**Decision.** The second sentence sets three obligations joined by "and": "shall yield the
right-of-way", "come to a full stop, if necessary" and "take precautions before proceeding".
They become `NRS_484B_290_o1`, `_o2` and `_o3`, and each segments the whole line. The first
sentence gives the blind person the right-of-way and has no duty of its own. Its words are carried
as conditions on the protected party:
- "A person who is blind … white tipped with red" maps to
  `ru.pedestrian_with_white_cane_or_guide_animal`, under the ontology's reading of the marks of a
  blind pedestrian.
- "has the right-of-way when entering or when on a highway, street or road" maps to
  `rel.occupies` + `st.highway`. Street and road are both highways by definition.
- "of this State" is a residue of scope `none`.

**Two binders.** The protected person is a binder `p` next to the vehicle `s`. The duty is owed
to that person and does not exist without them. A second binder is also needed so that
NRS 484B.287 can tie its exception to the same pedestrian (see below). This departs from the
precedent `LVMC_11_30_140_B`, which quantifies over the blind person.

**Shared applicability.** All three nodes read "approaches or encounters" the same way:
- **Approaches:** `prim.closest_approach_within` with `p.pedestrian_crossing_conflict_horizon`.
- **Encounters:** the gap between the bodies (`rel.surface_gap`) is below
  `p.pedestrian_encounter_reach`. This keeps the duty engaged when both road users stand still.

**What each node requires.**
- **o1:** the vehicle is at rest, or its approach does not bring the two centres within
  `p.pedestrian_crossing_conflict_clearance`. This is the danger of a crash in the right-of-way
  definition, read the same way as the index entry "(a) Yield the right-of-way."
- **o2:** a full stop is owed when "necessary". This standard is operationalized as the person
  lying in the vehicle's path ahead (`drv.interaction.in_path_ahead`) within the encounter reach.
  That is a halt-requiring case, `blind_pedestrian_in_path_ahead`. It depends only on positions,
  so its halt, drive and creep witnesses share one situation.
- **o3:** this node is a **surrogate**, because "precautions" is itself the duty. It requires no
  contact with the person. It also requires that, at the moment the vehicle moves off from rest,
  the person is not in its path within the reach and there is no predicted conflict.

**Reversal signal.**
- If labels treat a vehicle passing close beside a blind pedestrian (not in its path) as failing
  to stop "if necessary", widen o2's necessity to the conflict test of o1.
- If the reviewer rejects `p` as a binder, move it into a quantifier. The 287 exceptions would
  then need a named case instead.

## NRS-484B-287-1a and 1b — pedestrian yields to vehicles

**Elements.**
- "crossing a highway": the pedestrian is on a roadway that lies on the highway, and is moving
  along none of the lanes it overlaps. This reuses the index mapping of LVMC_11_30_070_B and adds
  `st.highway`/`st.on_way` for the word "highway". It is not the bare "occupies roadway" of
  LVMC_11_30_060_A, because a pedestrian walking along the roadway is not crossing it.
- 1a's crosswalk condition reuses `rel.occupies` + `st.crosswalk`.
- 1b's tunnel or overpass condition reuses `rel.occupies` + `st.pedestrian_grade_separation`.
  "has been provided" is read as a `status` observable reading.
- "shall yield" maps to `drv.motion.at_rest`, as in the index.
- "the right-of-way" is a standard. It is operationalized through the closest-approach primitives
  with the pedestrian conflict horizon and clearance.

**Case.** Each node declares the halt-requiring case `conflict_with_vehicle_on_highway`.

**Reversal signal.** If labels count a pedestrian walking along the lane as "crossing", drop the
moves-along condition.

## NRS-484B-287-1c — no crossing between controlled intersections

**Elements.**
- "Between adjacent intersections" uses the ontology's adjacency reading, the same mapping as
  LVMC_11_30_070_A. It adds one thing: a pedestrian on an *unmarked* crosswalk is at an
  intersection, not between two. Without this, the marked-only exception would make
  intersection crossings unlawful.
- "Official traffic-control devices in operation" is read as the devices that control the
  intersection:
  - a signal in its stop-and-go cycle (`drv.control.stop_go_signal_operating`);
  - a stop sign, a yield sign or a flashing-red signal on an entering carrier
    (`drv.road.yield_controlled_carrier`);
  - a flashing-yellow signal head.

  The NRS words say "devices" where the LVMC says "signals", so this list is wider than
  LVMC_11_30_070_A's.
- The obligation "shall not cross at any place" reuses the index mapping.
- "except in a marked crosswalk" is a `meets_duty` exception, read on the crosswalk's `marked`
  attribute.

**Reversal signal.** If labels count an intersection with only warning or regulatory signs as
controlled, widen the device list.

## NRS-484B-287-1d and 1e — diagonal crossing

**"Diagonally".** A pedestrian moves through an intersection on a course that, for every lane
entering it, is neither along that lane nor at right angles to it. This is written with
`moves_along_carrier` and `moves_across_carrier` and the two existing pedestrian angle
tolerances. No new concept is introduced.

**Authorization by devices.** This is read as the pedestrian being inside a marked crosswalk,
since the marking is the device that lays out a diagonal crossing. It is a `status` observable
reading, and in 1d it is a `meets_duty` exception.

**1e obligation.** "In accordance with the devices pertaining to such crossing movements" is read
at the moment the pedestrian enters the diagonal crosswalk (`drv.position.enters_region`). At that
moment, every pedestrian head directing that crosswalk (`dev.governs_crossing`) must show walk, and
every traffic head directing it must show circular_green. This reading is disclosed as a narrowing.

1e re-maps the authorization words with the same atoms instead of composing a case from 1d, so
1e does not have to wait on 1d. Each line's trigger reads its own words.

**Reversal signal.** If labels expect `lawful` compliance with all pedestrian device rules,
replace the 1e obligation with a rule-set operator once those rules are in the library.

## The exception "Except as provided in NRS 484B.290" (all five 287 nodes)

Each node of NRS-484B-290 is handled separately on the reference span:
- **`NRS_484B_290_o1`** is composed `as: exception`, `reads: rule`, with map `{p: s, s: v}`.
  Its whole applicability is the situation where the blind pedestrian holds the right-of-way over
  an approaching driver. There it gives the same right the other way, and the pedestrian's duty to
  yield, or to keep to crossing places, is lifted.
- **`_o2` and `_o3`** are `no_effect`, `disjoint`. Their applicability is o1's word for word, and
  wherever o1 applies this node does not.

**Known limitation.** A blind pedestrian alone, with no vehicle approaching or near, does not
engage o1, so 1c–1e still judge them. Their verdicts in an empty scene are therefore stricter than
the statute's exception.

**Reversal signal.** If this is labelled as wrong, the operator could approve a permission node
for the first sentence of 290. 287 would then read that node's `permits` case instead.

## NRS-484B-350-1a — stop for the school crossing guard

**Elements.**
- "direction or traffic-control signal of a school crossing guard" maps to `dev.human_direction`
  with role `school_crossing_guard` and indication `stop`, governing a travel region the vehicle
  occupies. The guard's hand-held sign is the manually operated signal that DEF-NRS-484A-290
  includes.
- The supplementary definition is carried by the same role value.
- "stop" is the required stop of DEF-NRS-484A-255, which `drv.motion.at_rest` carries.

**Timing.** The words give no place or time for the stop. The duty therefore engages only once
the stop direction has lasted through `p.immediate_stop_window`, and this is disclosed as a
reading.

**Case and purpose.** The node declares the halt case `guard_directs_stop` and the purpose
`device_instruction`.

**Reversal signal.** If labels want the halt before the guard's crosswalk rather than wherever
the direction governs the vehicle, re-plan this as an approach duty (rule 4c), which would require
a recorded entrance mark.

## NRS-484B-350-1b — do not proceed until the highway is clear

**Referent.** Item (b) does not repeat the stop of (a), but "proceed" and "the school crossing
guard" refer to it. The node carries that referent in full: the vehicle halted while a guard's
stop direction governed its region, and it has stayed in guard-governed regions since (`since`).
It is not composed from `NRS_484B_350_1a`, because the words require that the halt happened, not
compliance with (a).

**Obligation.** The vehicle stays at rest while any pedestrian overlaps the highway that region
lies on. This includes the guard, where the source tracks the guard as a pedestrian.
- "the highway" keeps its defined whole width, sidewalks included, as rule 0c requires.
- "all persons" is read as persons on foot.

**Case.** The node declares the halt case `persons_on_highway_after_guard_stop`.

**Reversal signal.** If labels let the vehicle go while persons remain on the sidewalk, the
operator may approve narrowing "the highway" to its roadway.

## For the operator

- **Sidewalks in 350(1)(b).** Under rule 0c, "the highway" in NRS 484B.350(1)(b) includes
  sidewalks, so a pedestrian on the sidewalk keeps the vehicle at rest. Decide whether a roadway
  reading is approved for this word in this law.
- **Blind pedestrian with no vehicle near.** The exception in NRS 484B.287(1) is carried through
  the driver's duty in NRS_484B_290_o1, so a blind pedestrian with no vehicle near is still judged
  by 287(1)(c)–(e). A corpus convention would close this: either a permission node for a line
  that also sets duties, or reading a right-of-way grant as a `permits` case.
- **New parameter `p.pedestrian_encounter_reach`.** It is proposed to bound both "encounters" and
  the "if necessary" of the full stop in NRS 484B.290.

<!-- batch-21 -->
# Plan — batch 21 (NRS 484B.283 pedestrian right-of-way and signals; NRS 484B.293)

Ten nodes, all accepted by the validator. No law-local aggregates are needed, so `aggregates.jsonl` is empty. Every line except NRS 484B.293 opens with the same exception reference to NRS 484B.287, 484B.290 and 484B.350. Each node handles every one of the ten target nodes on that span. NRS_484B_283_1a and 1d1 handle NRS_484B_287_1b by composition; every other pair is a witnessed `no_effect` entry.

**NRS_484B_283_1a — driver yields to a pedestrian in a crosswalk on its half of the highway.** Decision: the subject is the vehicle s and the protected party is pedestrian p. The node applies only where no stop-and-go signal is operating on crosswalk c. "Half of the highway" is read as p being on a lane whose direction aligns, within p.following_heading_tolerance, with s's lane or with a lane s's lane leads into, or as both being on the same one-way roadway. "Approaching so closely … in danger" is read as closest-approach conflict. "Slowing down or stopping if need be" is read through at_rest, longitudinal deceleration against p.conflict_response_deceleration, and conflict. NRS_484B_287_1b enters as an exception that reads its conflict case. 287_1a and 287_1e are disjoint, and the other eight targets are cumulative. Reason: this is the only reading that gives the defined half-of-the-highway a test in lane geometry. It also matches "in operation" to the stop-and-go signal concept already proposed. Reversal signal: a reviewer reads "traffic-control signals not in place or not in operation" as covering any device, not only stop-and-go signals. In that case the condition needs a broader device concept.

**NRS_484B_283_1b — pedestrian may not suddenly leave a curb or safety zone into the path of a vehicle.** Decision: the subject is the pedestrian s. "Suddenly" means s was at rest at no observation within p.pedestrian_sudden_departure_window before entering the roadway or leaving the safety zone. "Impossible for the driver to yield" means the vehicle's stopping distance is greater than its surface gap to s. The stopping distance is reaction distance at p.perception_reaction_time plus braking distance at p.emergency_braking_deceleration. All ten reference targets are cumulative. Reason: an impossibility standard needs a physical bound, and the emergency stopping distance is the standard one. Reversal signal: traces where a pedestrian who paused briefly is still judged sudden by reviewers. That would mean the window is too short, or the "sudden" reading should not depend on a halt.

**NRS_484B_283_1c — driver may not overtake a vehicle stopped at a crosswalk.** Decision: the act is passes_from_behind. The trigger is that the other vehicle was at rest within p.stop_point_tolerance of crosswalk c at some observation since s was last wholly behind it. The meets_duty exception is that no pedestrian is on c during the overtaking. Narrowings on s7 record that this exception is read from perception and purpose. All ten reference targets are cumulative. Reason: the statute's evident aim is to protect a pedestrian hidden by the stopped vehicle. Reading "stopped to permit a pedestrian to cross" as an intention is not observable, so the trigger is the observable stop at the crosswalk. Reversal signal: overtaking a vehicle stopped at a crosswalk for some other reason, such as a queue, is judged lawful by reviewers. The trigger would then need a pedestrian-present condition rather than leaving that to the exception.

**NRS_484B_283_1d1 — under "Walk", drivers give the right-of-way to pedestrians proceeding in the direction of the signal.** Decision: the subject is every vehicle s. The duty runs to pedestrians on a crosswalk whose pedestrian head shows walk. It uses the same closest-approach conflict reading and parameters as 1a. The composition and no_effect pattern also follows 1a, except that 287_1e is cumulative. 1d1 declares no device_instruction purpose, because the duty sits on drivers, not on whoever is facing the head. Reason: this gives one conflict reading across the right-of-way nodes. Reversal signal: the operator decides device_instruction covers drivers whose duty a pedestrian head triggers. In that case 1d1 gets the same purpose and witness pair as the other signal nodes.

**NRS_484B_283_1d2 — under flashing don't-walk with a countdown, the pedestrian must finish crossing before zero.** Decision: the countdown reaching zero is read as the observation at which the head passes from flashing with the countdown to steady don't-walk. The displayed number is not read. The node applies to a pedestrian who was on the crosswalk during that countdown interval. It is violated if s still overlaps any roadway at that observation. Reason: the countdown on a countdown pedestrian signal ends as the flashing interval ends, and the head state is recorded while the digits usually are not. Reversal signal: data that carries the countdown value and shows zero arriving before steady. The trigger should then move to the zero reading.

**NRS_484B_283_1d3_o1 — under flashing don't-walk without a countdown, a pedestrian may not start to cross.** Decision: the forbidden act is entering, with enters_region, a crosswalk whose head shows flashing without a countdown. The permission to continue for those who entered under walk is a meets_duty exception with residue scope none, because continuing involves no entry. Reason: an event reading of "proceed to cross" separates starting from continuing without needing a second binder. Reversal signal: a pedestrian who steps back onto the crosswalk after retreating is judged to be continuing rather than starting. The entry would then need to look back to the latest entry under walk.

**NRS_484B_283_1d3_o2 — a pedestrian who entered under walk must reach a place of safety before steady don't-walk.** Decision: the subject class borrows the lawful-entry qualifier from 1d1 through a definition reference, so the latest entry onto c must have been under walk. Entries before the recording are not counted. The node is judged at the onset of steady after a no-countdown flash. It is violated where s overlaps a roadway and no safety zone. Reason: "curb, sidewalk, safety zone or other place of safety" has one observable form: off the roadway, or inside a safety zone. Reversal signal: a median refuge that is not recorded as a safety zone is judged a place of safety. The reading would then need a refuge-island atom.

**NRS_484B_283_1d4_o1 — under steady don't-walk, a pedestrian may not start to cross.** Decision: this mirrors 1d3_o1, with the head state dont_walk_steady. Continuing after a lawful entry under (1) or (2) is a meets_duty exception with residue none. Reason: it is the same act and the same separation of entry from continuation. Reversal signal: the same as 1d3_o1.

**NRS_484B_283_1d4_o2 — a pedestrian who entered lawfully must proceed to a place of safety as soon as possible.** Decision: the subject class borrows the lawful-entry qualifiers from both 1d1 (walk) and 1d2 (flashing with countdown). "As soon as possible" is a standard: while s is on the crosswalk and roadway, outside any safety zone, under steady don't-walk, it has not been at rest throughout the last p.pedestrian_crossing_pause_time (2.0 s). The direction of travel and walking speed are not read. Reason: the observable failure is standing still on the roadway after the signal changes, while a short halt to let a turning vehicle by is ordinary. Reversal signal: reviewers fault slow walkers who never stop, or fault pedestrians who turn back. The standard would then need a progress or speed bound toward the nearer kerb.

**NRS_484B_293 — pedestrians keep to the right half of crosswalks whenever practicable.** Decision: the subject is a pedestrian moving on a crosswalk (not at rest). The obligation is that its position lies on the right half of the crosswalk relative to its heading. "Whenever practicable" is a standard: an obstruction or an oncoming body within p.pedestrian_passing_clearance on the right half excuses the left half. The blind witness masks the crosswalk's geometry. Masking heading also left derived bearing and gap relations unknown, so it was replaced. Reason: practicability on a crosswalk comes down to whether the right half is clear enough to pass. Reversal signal: crowded-crossing traces where keeping right is judged impracticable without any single obstruction. A density measure would then be needed.

## For the operator

- **Purpose.** Pedestrian-signal nodes 1d2, 1d3_o1, 1d3_o2, 1d4_o1 and 1d4_o2 declare the `device_instruction` purpose on the "Whenever signals … are in place" span, each with an on/off witness pair. 1d1 does not, because its duty binds drivers. Confirm this split is the one you want.
- **"In operation" reading.** In 1a and 1d1, "traffic-control signals in operation" is read through `drv.control.stop_go_signal_operating`, so only stop-and-go signals count. Flashing beacons and pedestrian heads alone do not lift the 1a duty.
- **Countdown zero.** In 1d2, the countdown reaching zero is read as the onset of steady don't-walk directly after a flashing interval with a countdown. The digit value is never read.
- **"Traffic" not claimed.** "Traffic" in the half-of-the-highway definition is not claimed as an aggregate. The half is tested on lane direction and connectivity alone.
- **New parameter.** `p.pedestrian_crossing_pause_time` is new: 2.0 s, the longest halt on the roadway still counted as proceeding without delay. Its source is pedestrian crossing behaviour observations. Every other parameter is re-proposed with its existing value and convention.
- **Cases and occasion.** No node declares cases or an occasion.

<!-- batch-22 -->
# Plan — batch 22 (NRS 484B.297(1)–(2), NRS 484B.307(2)(a), (2)(b), (3)(a), (4)(a), (12)(a), (12)(b))

There are nine nodes and no new concepts. Every concept called is a record that an earlier batch of this iteration proposed: `drv.motion.moves_along_carrier`, `drv.motion.moves_against_carrier`, `drv.motion.at_rest`, `drv.position.enters_region`, `drv.position.leaves_region` and `drv.motion.heading_change_since_entry`. No law-local aggregate is used, so `aggregates.jsonl` is empty. There are no gaps. Every parameter except the catalogued `p.heading_since_step_carla_scene_graph` is proposed again, with the name, value, unit and convention the earlier batch gave it.

## NRS_484B_297_1 — walking along a highway where sidewalks are provided

- **Decision.** One prohibition node. Its subject is the admitted pedestrian aggregate.
- **Condition.** "Where sidewalks are provided" is a sidewalk lying on a highway (`st.on_way`) within `p.sidewalk_reach` of the pedestrian's body (`st.region_geometry`). This reuses the mapping of LVMC_11_30_090.
- **Obligation.** "Walk along and upon an adjacent highway" means the pedestrian moves along (`drv.motion.moves_along_carrier`) a lane, shoulder or bicycle lane or path lying on that same highway, with its footprint on that carrier and on no sidewalk.
  - This departs from the mapping index entry for LVMC_11_30_090 ("adjacent roadway" → lane, roadway). The words here say "highway", which by DEF-NRS-484A-095 and the `st.highway` contract includes shoulders. So shoulders and bicycle lanes are added.
  - Unlaned roadways are left out because they carry no axis to walk along. This is disclosed as a narrowing.
- **Reference.** "Except as otherwise provided in subsection 6" is disposed of by composing NRS_484B_297_6_o1 and NRS_484B_297_6_o2 as exceptions with `reads: "rule"`.
  - Both nodes apply in the same situation: a pedestrian who left an obstructed sidewalk to detour on the adjacent highway. In that whole situation subsection 6 gives leave to be on the highway, which is exactly what subsection 1 forbids.
  - The validator notes that _o1 declares a case, `travel_in_bicycle_lane`. That case covers only clause (c), the bicycle lane. Reading it instead of the rule would leave a pedestrian detouring in an ordinary lane condemned by subsection 1, so the rule is read whole.
- **Reversal signal.** A gate or label finding that subsection 6's detour applies to only part of 297_6_o1's applicability. In that case 297_6_o1 should declare a permits case for the lead-in leave ("may proceed … on the immediately adjacent highway"), and this node should read that case.

## NRS_484B_297_2 — walking where sidewalks are not provided

- **Decision.** One node. "Pedestrians walking along highways" is a pedestrian moving along a lane, shoulder or bicycle lane or path of a highway, with its footprint on it. "Where sidewalks are not provided" is no sidewalk of that highway within `p.sidewalk_reach`.
- **Obligation.** On each such carrier, the pedestrian moves against the carrier's designated direction (`drv.motion.moves_against_carrier`).
  - I read "on the left side … facing the approaching traffic" through `st.lane_direction`: the direction designated for the carrier's traffic. Under right-hand traffic, carriers whose direction opposes the walker lie on the walker's left.
  - The term "traffic" is admitted as an aggregate for this law, but it is **not** claimed. The duty concerns traffic that may approach, whether or not any road user is present. Claiming the aggregate would make the duty turn on the presence and class of other road users, which the words do not require. The reading is disclosed as a narrowing on the obligation.
- **Reference.** Subsection 6 is composed in the same way as in 297_1. In the detour situation, clause (b) expressly lets the pedestrian walk "regardless of the direction of traffic", which is exactly what subsection 2 forbids.
- **Reversal signal.** The selection role, or a gate, requires the admitted `DEF-NRS-484A-285::traffic` aggregate to be claimed on the obligation span. It would then be added as a condition on oncoming members of the aggregate on the carrier.

## NRS_484B_307_12a — green down-arrow lane signal (permission)

- **Decision.** "May drive in any lane over which the green signal is shown" contains no "only", so this is a permission node. It declares the permits case `drive_in_green_arrow_lane`.
- **Reading of "facing the signal".** The head governs the vehicle's lane (`dev.governs`) and lies ahead of the vehicle along its heading (`dev.position`, `kin.position`, `kin.heading`). This separates the two heads of a reversible lane. The reading is stated in the element's justification. The validator does not allow narrowings on condition spans.
- **Purpose.** None is declared: a permission cannot meet the violated/not-violated pair of purpose witnesses.
- **Reversal signal.** A source that records which way a head faces, which would replace the "head lies ahead" test.

## NRS_484B_307_12b — red X lane signal

- **Decision.** One node, purpose `device_instruction`. "Must not enter or drive in" is read as: wherever the vehicle's footprint overlaps a lane governed by a red-X head that lies ahead of it, the vehicle is at rest.
  - An entry is motion at which the footprint comes to overlap the lane. Driving in it is motion while the footprint overlaps it.
  - So the duty requires a halt, and the node declares the requires case `in_red_x_lane`, with the halt, drive and creep witnesses.
- **Consequence.** A vehicle caught in a red-X lane is held to rest until its footprint clears the lane. This is the literal reading and is disclosed as a narrowing.
- **Reversal signal.** A labelled recording in which a vehicle leaving a red-X lane by a lane change is judged compliant. "Drive in" would then be read as moving along the lane (`drv.motion.moves_along_carrier`), and the requires case would be withdrawn.

## NRS_484B_307_2a — circular green: vehicular traffic must yield

- **Decision.** One obligation node: "must yield the right-of-way".
- **Leave to proceed.** "May proceed straight through or turn right or left" and the clause about turn-prohibiting devices are residues of scope `none`. The yield duty binds such traffic whichever movement it makes, and whether or not a device prohibits the turn.
  - I did not plan a permits case for the leave. The gate holds a permits case to "act shown ⇒ not violated", which this node's own yield duty contradicts.
- **Facing the signal.** The head governs the carrier through which the vehicle approaches the intersection (`st.lane_enters`). This holds while the vehicle is on that carrier, or within the intersection and continuously so since it was on it (`since`).
- **Who is protected.** Other vehicles and pedestrians within that intersection, or in a crosswalk that marks the entrance of a carrier entering it (`st.entrance_of`). A crosswalk on a leg that has no approach carrier is therefore not read.
- **"Lawfully".** This names no rule, so it is the rule-set operator `lawful` on the quantified road user, with scope `purpose` / `device_instruction`. Being lawfully within an intersection is a continuing state ruled by device instructions.
- **"At the time the signal is exhibited".** Read as the judged observation, at which the circular green is shown. This protects oncoming traffic that entered on the same green.
- **Right-of-way.** The standard, from DEF-NRS-484A-210 ("danger of a crash"), is operationalized by the closest-approach primitives:
  - `p.conflict_*` for vehicles;
  - `p.pedestrian_crossing_conflict_*` for pedestrians.
- **What counts as yielding.** At rest, or slowing at `p.conflict_response_deceleration` or more.
- **Cases.** No requires case is declared, because the node reads a rule-set operator.
- **Reversal signal.** Labels that protect only road users already within the intersection when the green began. The condition would then be anchored by a `since` to the rise of the circular green.

## NRS_484B_307_2b — circular green: pedestrians may proceed (permission)

- **Decision.** A permission node with the permits case `proceed_across_in_crosswalk`. "Facing such a signal" is `dev.governs_crossing` from the traffic signal head showing the circular green alone.
- **Reference to NRS 484B.283** — each node of the law is disposed of:
  - **Exceptions, read as a whole:** 283_1d3_o1, 283_1d3_o2, 283_1d4_o1 and 283_1d4_o2. Under a flashing indication without a countdown, or a steady "Don't Walk", the pedestrian signal directs otherwise: do not start, or clear the highway. None of these nodes declares a case.
  - **`no_effect`, cumulative:** 283_1d1 ("Walk": same leave; its duty falls on drivers) and 283_1d2 (countdown: same leave, plus a completion duty that stands beside it).
- **Reversal signal.** 283_1d3_o2 or 283_1d4_o2 gaining a permits case for "may continue to cross". That case would then be read instead of the whole rule.

## NRS_484B_307_3a — circular green with a green turn arrow

- **Decision.** Built like 2a. Pedestrians in an adjacent crosswalk, and other traffic (the admitted traffic aggregate) using the intersection, are each read as `lawful` under scope `device_instruction`.
- **Residues of scope `none`.** The leave to move, and the closing sentence advising drivers that opposing traffic faces red, add no condition to the yield duty.
- **Duplicate words.** The two occurrences of "lawfully" are segmented as "lawfully" and "lawfully using", so each span text is unique.

## NRS_484B_307_4a_o1 and NRS_484B_307_4a_o2 — green turn arrow alone

"May proceed only in the direction indicated" contains "only", which confines the conduct and so states a duty. The line therefore has two obligations, numbered in text order.

- **4a_o1 (direction).** Judged at the observation where the vehicle leaves the intersection.
  - The head's display is read at the vehicle's latest entry (a `since` over `drv.position.enters_region`), which carries "so long as the arrow is illuminated".
  - The heading change since that entry (`drv.motion.heading_change_since_entry`, step `p.heading_since_step_carla_scene_graph`) must lie in the band of a displayed arrow: left ≥ `p.turn_heading_min`; right ≤ −`p.turn_heading_min`; U-turn ≥ `p.u_turn_heading_min`; straight, magnitude below `p.turn_heading_min`.
  - A left arrow admits a U-turn to the left (narrowing).
  - "Alone" is read as no circular indication on the head.
- **4a_o2 (yield).** Built like 3a, without the "at the time" clause.
- **Reversal signal.** Labels that treat a red ball shown with a green arrow as "a green turn arrow alone", or the reverse. That would change the reading of "alone" in both nodes.

## For the operator

- **Leave to proceed in 307(2)(a) and 307(3)(a).** In these two nodes it is carried as residue of scope `none`; no permits case is declared, because the gate's control check on a permits case would contradict the yield duty in the same node. If other laws need to read this leave (for example, as an exception to a red-signal duty), it needs a home: either a separate permission node for the "may proceed" sentence, or a convention that lets a permits case carry the conditions of the yield duty.
- **Subsection 6 cases.** NRS_484B_297_6_o1 declares only the bicycle-lane case. Its lead-in leave ("may proceed with due care on the immediately adjacent highway to move around such an obstruction") is read here through the whole rule. A permits case for that leave on 297_6_o1 would let 297_1 and 297_2 read it precisely.
- **The `lawful` operator.** It is used with scope `device_instruction` on quantified road users in 307(2)(a), (3)(a) and (4)(a). If the run declares that purpose scope incomplete, these yield duties will report unknown wherever a lawful protected road user is in conflict.
- **Purpose witnesses.** NRS_484B_307_12b, 2a, 3a, 4a_o1 and 4a_o2 declare the `device_instruction` purpose, with on/off witnesses. The two permission nodes (12a, 2b) declare no purpose.

<!-- batch-23 -->
# Plan — batch 23 (NRS 484B.307 subsections 4(b), 5(a), 6(a), 7(a), 8(a)–8(d))

Twelve nodes and one new concept, `drv.position.halted_short_of_entrance_mark`. The validator accepts all of them. `aggregates.jsonl` is empty because no law-local aggregate was needed.

**drv.position.halted_short_of_entrance_mark (concept).**
- **Decision:** A new formula concept. It says that the subject is at rest at the stopping place of its approach through carrier c into intersection x. The stopping place is either a stop line or crosswalk that the source records as marking c's entrance, or, where none is recorded, the edge of x. The place must lie ahead along c's designated direction, and the subject must be within `stop_point_tolerance` of it.
- **Reason:** Paragraphs (a), (c) and (d) of subsection 8 all need the same act, "stop before the crosswalk / sign or marking / intersection". Paragraphs (c) and (d) need the act itself, not "compliance with (a)". Paragraph (d)'s riders (bicycles, scooters) are not in (a)'s vehicle aggregate, so a compliance composition would be vacuously true for them.
- **Would reverse it:** an accepted library concept that already denotes a halt at an entrance mark through `st.entrance_of`.

**NRS_484B_307_4b and NRS_484B_307_8b (pedestrians facing a green turn arrow alone / a steady red alone).**
- **Decision:** The pedestrian must not newly enter a crosswalk that the facing head directs (`dev.governs_crossing`). The duty is lifted when a pedestrian signal head directing the same crosswalk shows walk, or flashing don't-walk with a countdown.
- **How the NRS 484B.283(1)(d) reference is handled:** The six nodes of that reference are disposed of by `no_effect` entries:
  - 1d1 and 1d2 are `disjoint`, because they apply only where this duty is lifted.
  - 1d3_o1/o2 and 1d4_o1/o2 are `cumulative`, because they forbid the same entry.
  - The permitting indications are carried in atoms on the exception span.
- **Reason:**
  - A `definition` reference was refused because the words require 283's rule to apply.
  - Composing 1d1 as an exception does not fit, because its binders pair a vehicle with the pedestrian.
  - "Enter the highway" is read as entering the crosswalk the head directs (a `reading` narrowing). The highway includes the sidewalk the pedestrian stands on, and only at a directed crossing does the pedestrian face a head.
- **Would reverse it:**
  - A 283 node with a pedestrian-only permission case. That would become an `exception` composition with `reads: "case"`.
  - Or a ruling that a mid-block roadway entry is also "entering the highway".

**NRS_484B_307_5a_o1 (green straight-through arrow alone: no turn).**
- **Decision:** Judged when the subject leaves x after entering from a carrier whose governing head showed the straight arrow alone at entry. Compliant only if the absolute heading change since entry stays below `p.turn_heading_min`.
- **Reason:** A turn can only be recognised once it is complete. Reading the signal at entry ties the duty to the arrow the vehicle actually faced.
- **Would reverse it:** a library concept for "movement made through an intersection" that classifies straight, left, right and U-turn directly.

**NRS_484B_307_5a_o2 (green straight arrow: yield to vehicles and pedestrians lawfully within).**
- **Decision:**
  - "Yield" is read through DEF-NRS-484A-210: a conflicting closest approach, with vehicle or pedestrian horizon and clearance.
  - Yielding is met when the subject is at rest or decelerating by at least `p.conflict_response_deceleration`.
  - "Lawfully" is `lawful`, with scope purpose `device_instruction`, on the quantified other road user.
- **Reason:** This follows the accepted reading of 2(a). Device instructions are the rules that make a road user's presence in the intersection lawful.
- **Would reverse it:** a rule in the library reading a declared intention under `device_instruction`, which would make `lawful` over another road user a defect.

**NRS_484B_307_6a (steady yellow alone: do not enter on the red that follows).**
- **Decision:** Applies when the governing head shows red, the red directly followed a yellow-alone display, and the subject was on c while that yellow showed. Violated when the subject enters x during the red.
- **Reason:** The warning clause fixes which red is meant. The warning itself requires no conduct.
- **Would reverse it:** a reading that 6(a) also governs entry during the yellow itself.

**NRS_484B_307_7a_o1 / o2 / o3 (flashing yellow turn arrow).**
- **o1, decision:** Two checks.
  - At leave: the movement matches the arrow's direction, or a movement allowed by another indication shown at the same entry.
  - At entry: "cautiously" means no conflicting closest approach (an operationalization under the traffic-conflict convention, not a surrogate).
- **o1, reason:** Each requirement is checked where it is observable.
- **o2 and o3, decision:** The two yield duties are split by their objects: pedestrians in the intersection or an adjacent crosswalk, and other traffic in the intersection. Each uses `lawful` as in 5a_o2.
- **o2 and o3, reason:** The objects, places and conflict parameters differ.
- **Would reverse it:** a ruling that caution also bounds entry speed.

**NRS_484B_307_8a_o1 (steady red alone: stop before the crosswalk, line or intersection).**
- **Decision:** An event-anchored search.
  - **Event:** each entry into a crosswalk marking c, or into x, made under red alone.
  - **Search window:** runs back to the approach start (the last observation on c outside the stopping zone upstream) or to the previous identical event. Nothing else ends it.
  - **Places:** tried in the order the words give them (a `reading` narrowing).
  - **Multiple carriers:** the duty is owed through every carrier the subject occupies.
  - **Recording starts mid-approach:** the search decides from what the recording holds.
- **Reason:** A stop at the stop line, followed by entering the crosswalk and then x, must count once. A rolling entry must not.
- **Would reverse it:** an accepted rule for the same act with a different history bound.

**NRS_484B_307_8a_o2 (remain stopped or standing until the green).**
- **Decision:** Applies after the halt on the current red, until a green is shown. The subject must be at rest.
- **Exceptions:** paragraphs (c) and (d) are composed as `exception` compositions reading the cases `turn_on_red_after_stop` (of 8c) and `proceed_on_unchanging_red` (of 8d).
- **Witnesses:** halt, drive and creep scenarios.
- **Reason:** The words "except as otherwise provided in paragraphs (c) and (d)" name exactly those permissions.
- **Would reverse it:** a ruling that "standing" also covers a parked vehicle that never made the paragraph (a) stop.

**NRS_484B_307_8c (turn on red after stopping; yield).**
- **Decision:** Applies to a subject on red alone that has halted at its stopping place since the red began, and then takes one of two alternatives:
  - **(A)** a right turn from the rightmost lane, where every other highway at x is two-directional (DEF-NRS-484B-073: undivided, with opposed carriers) or one-way to the right;
  - **(B)** a left turn from lane ordinal 1 of a one-way road, where every intersecting highway is one-way to the left.

  "For a right/left turn" is read through the turn made (an `observable_reading`, purpose). The subject yields to pedestrians and other traffic that are moving under a proceed indication of the signal at x. The node carries the permits case `turn_on_red_after_stop`.
- **Reason:**
  - A case may not read a rule-set operator, so "proceeding as directed by the signal" is read from device atoms, not from `lawful`.
  - No intention is declared anywhere in the batch.
- **Would reverse it:** an accepted library practice of carrying the turn purpose as a declared intention.

**NRS_484B_307_8d (motorcycles, mopeds, trimobiles, bicycles, e-bicycles and e-scooters may proceed on an unchanging red).**
- **Decision:** A permission node with the case `proceed_on_unchanging_red`. Its conditions are:
  - the subject halted at its stopping place;
  - the governing head stayed red-alone the whole time;
  - green onsets on the intersecting way's heads reached the literal count;
  - no `no_left_turn` / `no_right_turn` sign whose conditions hold forbids the turn made;
  - the subject yields as in 8c.

  The cause of the signal not changing (malfunction or failure to detect) is a `residue` with scope none. It is read through the outcome it explains, the unchanging red.
- **Reason:** The cause cannot be observed. The ontology reads such words through the indication held.
- **Would reverse it:** a source that records detector state.

## For the operator

- **8d, cycle counting:** A "complete cycle" is counted as one onset of a green indication on heads that govern carriers of the intersecting way. The validator refused that as a narrowing on a condition span, so it now sits in the element justification and the applicability. If your signal sources record phase or cycle boundaries, a direct cycle count would be more faithful.
- **8c, intersecting highways:** Where more than one highway other than the subject's meets at x, the node requires *every* one of them to meet the two-directional / one-way condition. The validator refused that as a narrowing, so it is carried in the applicability.
- **4b and 8b, NRS 484B.283(1)(d):** The six nodes are disposed of as `no_effect`. Mappings: 1d1 maps `p→s` (its other binder is a vehicle), and 1d2, 1d3_o1/o2 and 1d4_o1/o2 map `s→s`. The reasons are `disjoint` for 1d1 and 1d2 and `cumulative` for the rest. Please check the binder mappings against those nodes.
- **4b and 8b, scope of "enter the highway":** These nodes judge only crosswalk entries at a crossing that a traffic signal head directs, per the record of `dev.governs_crossing`. A scene whose source records no head-to-crosswalk direction gives `unknown` or `not_applicable`, never `violated`.
- **8d, trimobile class:** `ru.trimobile` is used because no posted definition applies. The other five classes are admitted aggregates.
- **Purpose-witness setup:** In every node, the `purpose_device_instruction_off` witness is built as "the head governs only the neighbouring lane (or directs no crosswalk)". It flips only the device relation and keeps the conduct the same.

<!-- batch-24 -->
# Plan — batch 24

**NRS_484B_307_8e.** Decision: one forbid node over vehicles of the traffic aggregate facing a steady red alone. It is violated when the vehicle, still under that red and not having entered the intersection, leaves every highway region (meaning it is on property) and then enters a region of the intersecting highway that no red governs. "Street" is the reused within-city-limits assumption. "To avoid the red signal" is read through the route that shows it (observable_reading, purpose). Reason: the ontology has no atom for property, but the highway's own extent (sidewalks and shoulders included) bounds it from outside, and the same red indication that was held throughout ties the detour to avoiding the red. Reversal signal: a catalogued property/parcel region or an off-way atom appears, or a source records driveways as highway regions so that cut-throughs never leave the way.

**NRS_484B_307_9a_o1.** Decision: the movement duty. A vehicle entering under red plus a green arrow must leave the intersection with the heading change of the arrow's direction. The 9b reference is composed as an exception that reads case proceed_on_unchanging_red_arrow. Reason: this is the same mapping as 7a_o1's "only to make the movement indicated", and (b) carves out exactly the straight-or-opposite movement for two-wheelers and similar vehicles. Reversal signal: the validator or the library shows that 9b's case cannot be read here, for example because of a binder or class mismatch.

**NRS_484B_307_9a_o2.** Decision: the yield duty under red plus a green arrow, owed to lawful pedestrians in an adjacent crosswalk and to lawful other traffic in the intersection. "Lawfully" uses the lawful rule-set operator with scope every, and right-of-way is operationalized by the traffic-conflict technique. The trailing advisory sentence is a residue with scope none. Reason: this follows the yield-duty pattern of 3a, 4a_o2 and 7a_o2/o3. Reversal signal: lawful scope every turns out to be too costly or circular for pedestrians.

**NRS_484B_307_9b.** Decision: a permission node declaring case proceed_on_unchanging_red_arrow. Its terms are: halted at the stopping place, waited through at least the literal two green onsets on the intersecting way while its own head stayed unchanged, straight or turning opposite the arrow, no prohibiting sign whose conditions hold, and yielding. The malfunction/non-detection cause is a residue, because it is read through its outcome. Because a case cannot read lawful, the case's yield condition is owed to every pedestrian or road user present. This is carried in the case text, not as a narrowing, because condition spans may not be narrowed. Reason: this mirrors 8d's proceed_on_unchanging_red. Reversal signal: cases become able to read rule-set operators, or the operator prefers the counted-cycle reading to be per-phase rather than per-onset.

**NRS_484B_307_9c.** Decision: a forbid on pedestrians entering a crosswalk directed by a red-plus-arrow head. It is met (meets_duty) where a pedestrian head directing that crosswalk shows walk, or flashing don't-walk with a countdown; the c5 exception span carries both indications through its own atoms. The reference to 283 is disposed of as follows: 283-1d2 (the countdown permission, binder s) is composed as an exception reading the rule; 283-1d1, whose library node is the driver's yield duty (binders p, s), is cumulative no_effect mapping p→s; and the four 283-1d3/1d4 duties are cumulative no_effect. Reason: the validator refuses a definition reference here, because the words require 283's rules to apply. Reversal signal: a library node for the walk permission of 283-1d1 appears, in which case it should be composed like 1d2.

**NRS_484B_300_1.** Decision: the general duty to obey devices. "To disobey" is the obligation span, and "the instructions of any official traffic-control device" is cut as a condition carrying lawful with scope purpose device_instruction for the subject (the validator requires exactly one carrier per obligation span). The 307 permissions that carry cases (8c, 8d, 9b) are composed as exceptions. Every other 307 node is no_effect: disjoint for pedestrian nodes, cumulative for the rest. A police officer's direction lifts the duty. Placement in accordance with the chapters is read from the device's presence (status). This node does not declare the purpose itself, so that it does not read itself. Reason: reading 307 permissions as exceptions is the only way the "except as otherwise provided" works on top of a lawful operator that already contains the 307 duties. Reversal signal: the validator rejects a reference target or witness, or the device_instruction purpose set turns out to omit some device rule.

**NRS_484B_310_1.** Decision: a stop-before-entering duty under a flashing red, using the rule 4c approach search with a history_boundary scenario. "Subject to the rules applicable after a required stop" is a residue, because those rules apply by their own force. Reason: this is the same structure as 8a_o1's stop duty. Reversal signal: the operator wants the after-stop yield duties composed here rather than left to their own nodes.

**NRS_484B_330_1.** Decision: comply with a flagger's indication in a work area marked by a temporary traffic control device or a TTC zone sign. Each indication is read once it has held for the immediate-stop window. The halt is a requires-case flagger_directs_stop, with halt/drive/creep witnesses. "Refuse" is read through failure to comply (intention). Reason: the indications of dev.human_direction map directly to at-rest, no-acceleration and yaw-sign conduct. Reversal signal: a flagger's slow indication should be read as an actual deceleration rather than as not gaining speed.

**NRS_484B_360_1.** Decision: a speed cap at the literal 55 mph for school buses, under a new duty fact, fact.transporting_pupils_to_or_from_school. Reason: carriage of pupils is not observable from motion, and only a route or trip record can decide it. Reversal signal: a catalogued occupancy or trip-purpose atom appears.

## For the operator

- In 300-1, the no_effect witness for NRS_484B_307_12a is cumulative against a permission. A permission is never violated, so the `_broken` witness shows another device rule being broken while 12a applies. If the harness requires the target itself to be broken, 12a should be marked disjoint or dropped.
- NRS-484B-307-11 is cited in 300-1's reference list, but there is no library node for it, so it is not composed.
- 300-1 reads lawful with scope device_instruction and deliberately declares no purpose itself.
- In 9b, the case yields to every pedestrian or road user present, because cases cannot read lawful. This makes the permission narrower than "lawfully" says.
- In 9c, the validator noted that 283-1d1's binder s is a vehicle. The p→s map onto the pedestrian is the intended reading, but please check it.
- In 9b, the cause of a non-change (malfunction or failure to detect) is left as residue, read through the unchanged indication.

<!-- batch-25 -->
# Plan — batch 25

**Concept `drv.motion.turns_to_opposite_direction` (proposed).** Decision: a new act concept carrying DEF-NRS-484B-077 ("U-turn"). It holds when the signed heading change over a window behind the observation falls in the reversal band; turns made in several movements count the same way. Reason: the definition counts "whether accomplished by one continuous movement or not", so a heading change counted since entry into a region would miss three-point turns and turns that straddle a region boundary. A window-bounded change reads both. The band's upper end leaves out full loops. Place and vehicle class are left to the caller (residues). Reversal signal: if the window is too short to hold real three-point turns, or curved roads give false positives in the trace corpus, the window or band needs revisiting, or an onset tied to a halt.

**NRS_484B_363_1.** Decision: speed of at most the literal 15 mph for a motor vehicle overlapping a region governed by a school zone sign, with exceptions (a)–(d) lifting the duty. (a) and (b) are read through new trace-wide assumptions. (c) is beacon present + pupils-in-class assumption + beacon not flashing. (d) is no beacon + the zone sign's conditions not holding. Reason: the designation is visible only as the sign (status reading). Session day, operating hours and class hours cannot be observed and belong to the trace, so they are assumptions. Each exception is read per zone pair. "shall not drive a motor vehicle at a speed in excess of 15 miles per hour" is a single obligation span that maps the motor-vehicle aggregate and kin.speed. A node carries one obligation span. Reversal signal: a reviewer who wants the "half hour" carried as a literal and not inside the assumption's meaning.

**NRS_484B_363_2.** Decision: the same structure as 363_1, with kind school_crossing and 25 mph. Reason: the text matches apart from the zone and the figure. Exception (d)'s "the sign designating the school zone" is carried as its words say: a zone sign of kind school governing the same region whose conditions do not hold. I first narrowed it to mean the crossing-zone sign itself, but the validator refuses narrowings on spans that decide applicability. Reversal signal: crossing zones with no school-zone sign beside them are common. There, exception (d) can never hold, so the rule applies outside the crossing sign's hours. If that matters, the fix is a gap or a source amendment, not a narrowing.

**NRS_484B_363_3.** Decision: a vehicle must not make a U-turn (the new concept, judged when it is recognized) while overlapping a school or school-crossing zone region at some under-way moment of the turn. Exception (a) holds when no ru.child is in the scene throughout the turn. (b)–(e) follow the speed subsections. Occasion spans: c1 some_moment; xa, xd3 and xe2 throughout; trace-wide assumptions and static devices at recognition. Reason: rule 4b needs the act's occasion. Children, beacon flashing and sign conditions can change during the turn; zone membership is satisfied by any overlap during it. Reversal signal: if "present" should be limited to the zone or its sidewalks rather than the whole recorded scene, xa needs a region binding.

**NRS_484B_363_4.** Decision: a vehicle in a zone region must not pass from behind (drv.interaction.passes_from_behind) another vehicle that is not at rest and is travelling in the same direction. Same exceptions as the speed subsections. Reason: "overtake and pass" maps to the existing concept, as in the mapping index precedent. A stopped vehicle is not "traveling". Reversal signal: if parked-vehicle passing is meant to be covered, or if the concept's alignment tolerance does not match "same direction" on curved roads.

**NRS_484B_400_1_o1.** Decision: the law has two obligation spans ("from the right turn lane" / "or … from the extreme right lane"), so it becomes two nodes, each marking the other's span `sibling`. This node applies where a right turn lane (via NRS 484B.223(4), two definition compositions with a `why`) enters x on the subject's own approach, aligned within p.following_heading_tolerance. It is judged at entry into x with a declared right-turn intention: the vehicle must overlap such a lane. Reason: at the entry observation the body is still on the approach carrier, so that is the lane the approach ends in and the turn is made from. The `cases` field only takes halt conduct, so a two-case single node was not possible. Reversal signal: a reviewer who wants the approach judged over a distance before the junction instead of at entry.

**NRS_484B_400_1_o2.** Decision: the other case. It applies where no right turn lane enters x on the subject's approach; the vehicle entering x must overlap the approach lane whose ordinal equals its lane count (the extreme right lane). Reason: "or" after the condition gives the alternative for highways without a right turn lane, and that is how the c1 element is justified. Reversal signal: a reading of "or" as a free alternative (either lane satisfies the duty even where a right turn lane exists). That would fold this node into `_o1` as a meets-duty alternative.

**NRS_484B_400_2a.** Decision: with a declared left-turn intention and both intersecting highways two-directional (no median or divider, no one-way roadway on them), the vehicle entering x overlaps the ordinal-1 lane of an approach lane entering x. Reason: on an undivided two-way highway, the lane nearest the centreline in the right half is the leftmost lane of the approach direction. Reversal signal: maps that leave out medians, or that record two-way flow other than through the absence of a one-way roadway.

**NRS_484B_400_2b.** Decision: at the observation the vehicle leaves x, after a stay during which a left-turn intention was declared and with a heading change since entry of at least p.turn_heading_min to the left, its footprint must not overlap any lane entering x. Reason: on the highway being entered, lanes running into x are the opposing half, left of the centreline for a vehicle leaving x. No centreline atom exists, so the lanes stand in for it. Reversal signal: maps where lanes leaving x are wrongly marked as entering it, or a reviewer who requires the centreline as an explicit marking.

**NRS_484B_403_2.** Decision: a no_u_turn regulatory sign whose conditions hold and that governs region r (or an intersection entered through r) forbids a U-turn whose under-way observations touch that governance. Purpose: device_instruction, with the on/off scenario pair (a no_u_turn sign versus a sign of another code). Reason: the device's direction is the prohibition named in the condition. Markings and red U-turn arrows are narrowed out (no atom exists for word markings; signal-arrow effects belong to the signal-indication rules). Reversal signal: if the ontology gains a no-U-turn pavement marking or signal arrow atom, c1 should be widened to cover it.

## For the operator

- New concept proposed: `drv.motion.turns_to_opposite_direction` (used by NRS_484B_363_3 and NRS_484B_403_2).
- New parameter proposed: `p.u_turn_window` (20.0 s, three-point-turn duration). The other proposals repeat earlier batches' values unchanged.
- New assumptions: `asm.school_session_day`, `asm.school_operation_half_hour_period`, `asm.pupils_in_class_hours`. Traces must declare them; otherwise school-zone exceptions (and the verdicts that depend on them) stay unknown.
- The school-zone designation is read only from `dev.zone_sign` presence. A zone recorded without a sign is invisible to 363_1–4.
- NRS 484B.400(1) is split into `NRS_484B_400_1_o1` and `NRS_484B_400_1_o2`, the ids the validator requires.
- 363_2 exception (d) reads a *school zone* sign literally. A crossing zone with no school-zone sign on its region never gets exception (d).
- 403_2 reads only signs. Pavement-marked or signal-arrow U-turn prohibitions are not judged.

<!-- batch-26 -->
# Plan — batch 26 (NRS 484B.403(3), .407, .410, .413(3), .440(1), .450(1)(a)–(c))

No law-local aggregate (`aggregates.jsonl` is empty). No new concept is proposed: every manoeuvre and state used is a concept already proposed this iteration (`drv.motion.turns_to_opposite_direction`, `drv.motion.at_rest`, `drv.motion.standing`, `drv.position.enters_region`, `drv.interaction.follows`, `drv.interaction.in_path_ahead`, `drv.position.halted_short_of_entrance_mark`). No gaps. The validator accepts all 11 nodes.

## Nodes

**NRS_484B_403_3** (no U-turn in a business district). The obligation is the U-turn concept built on DEF-NRS-484B-077. The definition's "upon a highway" is carried next to it as `rel.occupies`/`st.highway`. "in a business district" reuses `asm.in_business_district`. The exception "at an intersection" is read `throughout` the turn, which is the default for exceptions. "on a divided highway" is also `throughout`: the subject is on a highway that has a median lying on it. "where an appropriate opening or crossing place exists" is read `some_moment`: the turn is made through the median opening, and the vehicle crosses it during part of the turn. "appropriate" is a status reading of the opening the map records. The assumption is not an occasion span (the validator confirmed this). *Reversal signal:* a labelled U-turn at an intersection that starts on the approach lane and is judged violated. That would argue for `some_moment` on "at an intersection".

**NRS_484B_407** (no turn to the opposite direction on a curve or near a crest where the vehicle cannot be seen within 500 ft). The act is the same concept. "upon any curve" is the presence of curvature above the map resolution: no size is stated. "approach to or near the crest" is the ground distance to an `st.crest` region within `p.crest_vicinity_reach` (new). "cannot be seen ... within 500 feet" is `st.sight_distance` below the 500 ft literal, as a perception reading. All three are read `some_moment` and at the same moment, because the words join them. *Reversal signal:* a reviewer judging the crest reach as a bound the words do not state. The alternative is to drop the reach and let the sight-distance clause alone delimit "near".

**NRS_484B_410_o1 / _o2** (do not start a halted vehicle on a highway, nor enter a highway, until it is safe). The line has two prohibited acts, so there are two nodes, each marking the other's act `sibling`. "with safety" is operationalized by the traffic-conflict technique: no other road user, of any class, comes within `p.conflict_horizon` to below `p.conflict_clearance`. The word "traffic" is not in this law, so no traffic aggregate is claimed. In o1 safety is read at the start and at the observation before it. o1 declares the `requires`/halt case `unsafe_to_start`, with its halt/drive/creep witnesses. The exception "when stopping, standing or parking where no parking is permitted" is read at the observation before the start or entry. It is read through the features that prohibit parking at that place: `no_parking`/`no_standing`/`no_stopping` signs whose conditions hold, and `no_parking`/`no_stopping`/`fire_lane` curb zones. *Reversal signal:* a labelled start from a statutory no-parking place that has no sign or marking (a sidewalk, an intersection). Such a case would call for reading this exception through `lawful(purpose standing_or_parking)` at the prior observation instead.

**NRS_484B_413_3** (signal before stopping or suddenly slowing when a vehicle is immediately behind). "stop" is ambiguous between DEF-255 and DEF-260. I chose DEF-255, "complete cessation from movement": the section neither requires nor forbids the stop. It makes the stop the occasion for a signal, and 255 names the physical act the signal must come before. "suddenly decrease the speed" is a standard bounded by `p.sudden_deceleration` (new, a harsh-braking threshold). The signal is the lit brake lamps or a `stop_or_slow` hand signal. "first" means at the event, or at any earlier observation of the continuous slowing that leads to it. "immediately to the rear" is `drv.interaction.follows(t, s)`, quantified, so with no follower the rule does not apply. *Reversal signal:* the operator ruling that DEF-260 governs "stop" here. Its exceptions (conflict, officer, device) would then be carried on the stop branch as in 440/450.

**NRS_484B_440_1_o1 / _o2 / _o3** (outside districts: do not stop on the roadway where it is practicable to stop off it; in every case leave an unobstructed width; and keep a clear view from 200 ft). There are three obligation spans, so three nodes. "outside of a business or residence district" is the negation of `asm.in_business_or_residence_district`. "paved or main-traveled part" is the roadway; the shoulder is the place "off such part". o1's "practicable" is a shoulder of the same highway within `p.offroad_refuge_reach` (new). "stop" is prohibited here, so DEF-260 applies and its exception (conflict, police officer, device) is carried with the word. Referring words: o2's "a standing vehicle" and o3's "such stopped vehicles" refer to the stop/park/leave-standing of s4 on the paved part (s4, s7). s4 is `sibling` in o2 and o3, so the referent is carried in full in their own obligation elements: at rest or standing on the roadway, and not in a halt the definition excepts. Without that, two vehicles queued abreast at a red light would violate o2. o2's free passage is a clear lateral width of at least `p.free_passage_width` (new) on at least one side. It is measured to the roadway edge and to road users at rest abreast of s. o3 is `st.sight_distance` of at least the 200 ft literal. Subsection 2 (disabled vehicle) applies to all three. "impossible to avoid stopping" is `ru.disabled`. "temporarily" is a standard: the vehicle has not been at rest throughout `p.disabled_vehicle_removal_time` (new). "whether attended or unattended" is a scope-none residue. *Reversal signal:* a reviewer finding that a paved shoulder is part of the "paved" part. o1 would then need a non-paved refuge, and o2/o3 would cover vehicles on a paved shoulder.

**NRS_484B_450_1a / _1b / _1c** (no stop, stand or park on a sidewalk, in front of a driveway, or within an intersection). The obligation is any halt (DEF-260; stand and park are halts within it). Exceptions:
- **"necessary to avoid conflict with other traffic"**: some road user of `DEF-NRS-484A-285::traffic` either lies in s's path ahead within `p.queue_standstill_gap`, or approaches s within the conflict horizon and clearance. I added `drv.interaction.in_path_ahead` to the mapping-index reading (closest approach only, from LVMC_11_52_130_A3). Two road users at rest in a queue never approach each other, and the ontology forbids reading this exception only through a queue. Both readings are kept.
- **"in compliance with law"**: `required_by(halt, s)`.
- **"directions of a police officer"**: a `police_officer` stop direction governing a travel region s overlaps.
- **"official traffic-control device"**: a halt at the stopping place of a carrier governed by a stop sign or a red or flashing-red head, or an active railway signal or gate.

The place readings:
- **Sidewalk (1a)**: `st.sidewalk`.
- **Driveway (1b)**: entrance kinds `driveway`, `private_road` and `property`, whatever their private attribute ("public or private"). Alleys are excluded because an alley is a highway. "In front of" is read as abreast along the carrier and within `p.curbside_frontage_reach`, as in LVMC_11_52_130_A7.
- **Intersection (1c)**: `st.intersection`.

In 1a, "Except as otherwise provided in subsection 3" and subsection 3 itself are scope-none residues. Subsection 3 permits parking only bicycles, electric bicycles and electric scooters, and DEF-NRS-484A-320 excludes all three from "vehicle". *Reversal signal:* a reading change that admits any of those classes to the vehicle aggregate. Subsection 3 would then have to be carried as a meets-duty exception (not impeding pedestrians) with an operationalized "normal and reasonable movement".

## Reuse and differences from the mapping index

- "A person" / "no person" → `ru.subject`, "within an intersection" → `rel.occupies, st.intersection`, "shall stop, stand or park" → `drv.motion.at_rest, drv.motion.standing`, "shall not make a U-turn" → the U-turn concept, "or upon a curve" → `st.curvature`: all reused.
- "except when necessary to avoid conflict with other traffic" adds `drv.interaction.in_path_ahead` and `rel.surface_gap` to the indexed closest-approach mapping, for the queue reason given above.

## For the operator

- New parameters, proposed with provisional values for review:
  - `p.crest_vicinity_reach` (150 m)
  - `p.sudden_deceleration` (3.0 m/s²)
  - `p.offroad_refuge_reach` (3.5 m)
  - `p.free_passage_width` (3.0 m)
  - `p.disabled_vehicle_removal_time` (3600 s)
- The definitions table leaves "stop" ambiguous (255/260) for 413(3), 440(1) and 450(1). I resolved it per law by the scope each definition states:
  - **260** where the words prohibit the stop (440, 450).
  - **255** in 413(3), where the stop is the occasion of a signal duty.
- 410's exception "where no parking is permitted" reads only places where a sign or curb marking prohibits parking. Statutory no-parking places with no marking are not read as excepted, which widens the duty there.
- 440(1) o2 measures the free width only to the roadway edge and to road users at rest abreast of the vehicle. Fixed objects that are not road users (`st.obstruction`) do not narrow it.

<!-- batch-27 -->
# Plan — batch 27: NRS 484B.450(1)(d)–(k)

All eight lines share the lead-in of subsection 1. Each line has one obligation span, so each gives one node, with its id taken from the law id. Every node segments the lead-in the same way and maps it as the sibling nodes NRS_484B_450_1a/b/c do in the mapping index (rule 7). Only the place condition differs from node to node. No concept records are proposed: every notion is covered by a concept already proposed this iteration (`drv.motion.at_rest`, `drv.motion.standing`, `drv.interaction.in_path_ahead`, `drv.position.halted_short_of_entrance_mark`), reused by id. No gaps, no compositions, no law-local aggregates (`aggregates.jsonl` is empty).

## Shared lead-in (all nodes)

- **Subject.** "1. A person" → `ru.subject`. This is an `observable_reading` of category `agency`: the vehicle's controlled motion is what is checked. "a vehicle" → `ru.aggregate=DEF-NRS-484A-320::vehicle` (admitted). The binder is `s` alone. Other road users are quantified inside the exceptions, so a lone vehicle is still judged.
- **Obligation.** "shall not stop, stand or park" → `drv.motion.at_rest` or `drv.motion.standing`.
  - The definitions table marks "stop" ambiguous between DEF-NRS-484A-255 ("when required") and DEF-NRS-484A-260 ("when prohibited"). Each states its own scope, and this clause prohibits, so the words fall under 260 ("any halting, even momentarily").
  - Park (155) is a kind of standing (250), and standing is a kind of halting (260). The prohibition of all three is therefore a prohibition of any halt.
  - 260's own exception is the same as the lead-in's exception spans, so it is carried whole by them.
  - Declared purpose: `standing_or_parking`, with the paired `purpose_standing_or_parking_halt` and `_move` witnesses.
  - Reversal signal: a reviewer ruling that 255 governs a prohibition. That would not change the formula, since at rest is the same state either way.
- **Exceptions.** All four are `meets_duty` and joined by "or":
  - **Conflict with other traffic** is read both ways, as the ontology's convention requires:
    - a queue: `drv.interaction.in_path_ahead` with `rel.surface_gap` ≤ `p.queue_standstill_gap`;
    - a closest approach from any lane: `prim.closest_approach_*` with `p.conflict_horizon` and `p.conflict_clearance`.
    - Both read road users of `ru.aggregate=DEF-NRS-484A-285::traffic` other than `s`.
  - **"in compliance with law"** names no rule, so it is a rule-set operator: `required_by` with conduct `halt` and who `s`.
  - **Police officer** → `dev.human_direction`, role `police_officer`, indication `stop`, governing a travel region `s` occupies.
  - **Official traffic-control device** → a stop sign, or a traffic signal showing circular_red, red_arrow or flashing_red, read only where `s` is halted at the stopping place of the carrier that device governs (`drv.position.halted_short_of_entrance_mark`); or a railway signal or gate that is active and governs the region `s` is on. "official" is an `observable_reading` of category `status`.
  - Reversal signal: a gate finding that the `requiredBy` library already covers the device halt. In that case alternative (iv) could be dropped as redundant.

## NRS_484B_450_1d — fire hydrant

- **(A)** The ground distance from the body to a hydrant (`st.fire_hydrant`, `st.region_geometry`) is ≤ the literal 15 ft, and parallel parking is permitted at `s`'s place. That is read as:
  - no no_parking/no_standing/no_stopping sign whose conditions hold governs the travel region `s` is on;
  - no curb zone of kind no_parking, no_stopping or fire_lane;
  - the place is not an angle-parking place.
- **(B)** That distance is ≤ the literal 20 ft, angle parking is permitted, and the local ordinance holds.
  - Angle parking is permitted where `s` is in a parking space governed by an angle_parking sign whose conditions hold, or whose `angle_marking` is true.
  - "a local ordinance requires the greater distance" is a jurisdictional fact that the scene does not show. It is carried by the new assumption `asm.local_ordinance_greater_hydrant_distance`, read as a legal region class: the territory of a local authority with such an ordinance.
- The text is applied literally: where parking is prohibited altogether, or angle parking is permitted with no such ordinance, (d) does not apply.
- Reversal signals:
  - the operator classing the ordinance as a map-record fact rather than an assumption;
  - a ruling that "permitted" needs a positive parking_permitted sign.

## NRS_484B_450_1e — on a crosswalk

`rel.occupies` with `st.crosswalk`, marked or unmarked, which matches both limbs of DEF-NRS-484A-065. Reversal signal: none expected.

## NRS_484B_450_1f — within 20 ft of a crosswalk

`st.region_geometry` distance from the body to `st.crosswalk` ≤ the literal 20 ft; this is zero on the crosswalk itself. This mapping is the same as LVMC (12). Branch_3 shows that a halt at the stop line under a stop sign is excepted by alternative (iv).

## NRS_484B_450_1g — approach to a side-mounted signal

- "traffic-control signal" (DEF-NRS-484A-290) is `dev.traffic_signal`, in any state. "located at the side of a highway" is `mounting = roadside`.
- "Upon the approach" means:
  - `s` is on a travel region `c` the head governs, directly or through an intersection the head governs that `c` enters (`st.lane_enters`);
  - the head lies ahead of `s` along `c`'s designated direction.
- "Within 30 feet" is the component along `c` of the vector from `kin.position` to `dev.position`, minus half of `s`'s length (`kin.extent`). That is the distance from `s`'s front to the head, measured along the approach.
- Reversal signals:
  - a label set measuring straight-line distance to the head rather than distance along the approach;
  - a ruling that "side of a highway" means outside the highway's boundary rather than roadside mounting.

## NRS_484B_450_1h — safety zone

- "Safety zone" is `st.safety_zone` (DEF-NRS-484B-057), and "curb" is `st.road_edge`.
- "Between": the zone and the curb lie on opposite sides of `s` (`prim.region_lateral_offset` signs differ), and `s` is abreast of the zone along its carrier (`prim.region_gap_along` = 0).
- "the adjacent curb" is the road edge nearest `s` on its side, provided no edge beyond the zone on the zone's side is nearer the zone. This is computed from the offsets of each region relative to `s`; there is no region–region relation atom.
- "within 30 feet of points on the curb … opposite the ends": the gap along the carrier squared, plus the body's distance to the curb squared, is ≤ (literal 30 ft)².
- Reversal signal: a reviewer reading "between … and the adjacent curb" as satisfied by any curb across from the zone.

## NRS_484B_450_1i — railroad

`st.railway_track` of kind `railroad` (DEF-NRS-484A-200 excludes streetcars). The outline of the track runs along its outermost rails, so the `st.region_geometry` distance to that outline is the distance to the nearest rail, ≤ the literal 50 ft. This matches LVMC (8). Branch_2 shows a halt at an active gate is excepted.

## NRS_484B_450_1j — fire station entrance

- **(A)** The distance to `st.fire_station_entrance` is ≤ the literal 20 ft.
- **(B)** `s` is on the highway the entrance lies on (`st.on_way`) and on the side opposite it, and the distance to that same entrance is ≤ the literal 75 ft. "Opposite side" means some road edge on that highway is at a lateral offset from `s` of the opposite sign to the entrance's and of smaller magnitude.
- "that entrance" is one variable shared by spans p2 and p3.
- "Driveway" (DEF-NRS-484A-190) says "in private ownership". The law's words "any fire station" reach stations whatever their owner, and the atom records the station's own entrance, so the ownership words restrict nothing the scene records.
- Reversal signal: a reviewer requiring the ownership condition. That would be an atom gap, since ownership is not observed.

## NRS_484B_450_1k — excavation or obstruction

- **Place.** `st.obstruction` of any kind (an excavation included), lying on the highway `s` is on, with `s` abreast of it along its carrier (`prim.region_gap_along` = 0). This covers both alongside and opposite.
- **Standard (not a surrogate).** "would obstruct traffic" is operationalized with `p.free_passage_width`, re-proposed with the value and convention NRS_484B_440_1_o2 gave it. The halt would obstruct traffic where the clear ground between `s` and the obstruction, and between `s` and the nearest road edge on its other side, are both narrower than that width.
- A reading narrowing discloses two limits:
  - actual traffic behind `s` is not required;
  - the clear width is not split by direction of travel.
- Reversal signal: labels treating a one-lane remainder on a two-way street as obstructing. That would call for a per-direction width.

## Parameters

Every node re-proposes the parameters that earlier batches proposed and that are still uncatalogued, with the same name, value, unit and convention: `p.halt_speed_tolerance`, `p.queue_standstill_gap`, `p.conflict_horizon`, `p.conflict_clearance` and `p.stop_point_tolerance`. Node (k) also re-proposes `p.free_passage_width`. The statutory distances are literals in feet.

## For the operator

- **New assumption** `asm.local_ordinance_greater_hydrant_distance`, used by (d). A trace near a hydrant at an angle-parking place must declare it, or the (B) branch of (d) is unknown.
- **(d)** reads "parallel parking is permitted" as "no prohibition at the place, and no angle-parking sign or marking". Under this literal reading, (d) does not apply where all parking is prohibited; other rules govern those places.
- **(j)** reads DEF-NRS-484A-190's ownership words as narrowing nothing the scene records.
- **(g)** measures "within 30 feet" along the approach carrier, to the signal head's position.

<!-- batch-28 -->
# Batch 28 plan: NRS 484B.450(1)(l)–(o), 484B.457(1), 484B.460, 484B.473(2), 484B.477(1)(a)

All eight nodes validate `accept`. No law-local aggregates (`aggregates.jsonl` is empty) and no new concept records: every derived predicate reuses an accepted concept (`drv.motion.at_rest`, `drv.motion.standing`, `drv.interaction.in_path_ahead`, `drv.position.halted_short_of_entrance_mark`). Each node has one binder `s` of `ru.aggregate=DEF-NRS-484A-320::vehicle`. Every node that limits where a vehicle may halt declares purpose `standing_or_parking` and carries the `purpose_standing_or_parking_halt` / `_move` pair (the vehicle comes to rest vs. creeps at 1 m/s in the same situation).

**NRS_484B_450_1l (highway side of a vehicle at the curb).** *Decision:* the common NRS 484B.450(1) body (s1–s8) is reused as written for 450(1)(a). "Stop" means DEF-NRS-484A-260 "any halting", so the duty is "not at rest" unless an exception applies. The exceptions are: conflict with `DEF-NRS-484A-285::traffic` by closest approach, or a queue in the path ahead; a halt `required_by` law; a police officer directing stop; or a device's halt. The place is read as "abreast of a vehicle at rest within `p.curb_adjacency_reach` of a highway road edge, laterally within `p.double_parking_lateral_gap`, and farther from that edge than it". *Reason:* these are the same atoms as LVMC 11.52.130(A)(10) ("street side of"), so double parking is judged the same way across the corpus. *Reversal signal:* if a reviewer reads "highway side" as any position farther from the curb, the lateral-gap bound should be dropped. The blind scenario masks `rel.longitudinal_overlap` together with `kin.extent` and `rel.surface_gap`, because Core recomputes the overlap from those.

**NRS_484B_450_1m (bridge, elevated structure, tunnel).** *Decision:* the place is `rel.occupies` of `st.elevated_structure` ("bridge, viaduct or tunnel carrying the roadway"). One atom carries both "upon any bridge or other elevated structure" and "within a highway tunnel". *Reason:* the law prohibits halting on all three, so the atom's union is exactly the law's union. `st.region_geometry` (used by the LVMC A16 mapping) is deliberately not reused. "Upon" and "within" name occupancy, not proximity, so a distance reading would widen the place. *Reversal signal:* if `st.elevated_structure` gains a kind attribute that separates tunnels from other structures, or a corpus definition limits "elevated structure", split the spans to match.

**NRS_484B_450_1n (within 5 ft of a driveway, with the postal exception of 450(2)).** *Decision:* the place is `st.driveway_or_alley_entrance` of kind driveway, private_road or property (not alley, since DEF-NRS-484A-015 makes an alley a highway), within the literal 5 ft by `st.region_geometry`. "public or private" admits either ownership. Subsection 2 is lifts_duty: `ru.official_vehicle` of kind postal together with `fact.on_official_business`. The cross-reference "(n) Except as otherwise provided in subsection 2" is a residue of scope none, because its content is carried in full by s12–s13. *Reason:* the postal vehicle's official business cannot be observed and is declared by the source, which matches the earlier fact. *Reversal signal:* if the property kind turns out to cover entrances that are not used for vehicular travel, narrow the kinds to driveway and private_road.

**NRS_484B_450_1o (where devices prohibit stopping, standing or parking).** *Decision:* the prohibitions are read respectively against the device:
- no_stopping (sign or curb zone): not at rest;
- no_standing: not `drv.motion.standing`;
- no_parking: not parked, meaning standing, or at rest throughout `p.commercial_loading_dwell_time`.

A sign applies only where `prim.conditions_hold`. *Reason:* the DEF-155 parking definition excepts *temporary* loading. The dwell window is the observable bound on "temporarily", the same reading as the earlier loading nodes. *Reversal signal:* if a later batch defines parking duration differently (for example, per-sign time limits), replace the dwell window here too.

**NRS_484B_457_1 (right-hand wheels within 18 in of the right curb, with 457(2) and (3)).** *Decision:*
- *Trigger:* "stopped or parked" is at rest with none of DEF-260's exceptions, so a queued or signal-held vehicle is not covered (branch_3 not_applicable).
- *Curbs:* `st.lane_marking` type curb on a lane of the highway.
- *Duty:* heading aligned with the lane direction to `p.curb_parallel_heading_tolerance`, and a road edge on the right (`prim.region_lateral_offset` < 0) within the literal 18 in of the body. The wheels are read through the body side; this is a disclosed narrowing on the obligation span.
- *Subsection 2:* the left curb of a `st.one_way_roadway` under the new assumption `asm.left_curb_parking_ordinance`.
- *Subsection 3:* an angle space (angle_marking, or governed by an angle_parking sign). Its ordinance and the Department's width determination are presumed from the device (status narrowing).

*Reason:* the ordinance in (2) leaves no device on the road, so it must be assumed. The ordinance in (3) does show as a device. *Reversal signal:* if the left-curb ordinance can be read from map data (e.g. a lane attribute), replace the assumption with that attribute.

**NRS_484B_460 (angle parking at the indicated angle).** *Decision:* the duty is "not at rest" (with DEF-260's exceptions over any other road user, since this law's table does not admit the traffic aggregate), unless s occupies a parking space on the highway whose angle is indicated and s's heading is parallel to the stall axis (|dot| ≥ `p.stall_axis_heading_tolerance`, nose-in or backed-in). Where a governing sign states a legend angle that differs from the stall's angle attribute by more than `p.parking_angle_tolerance`, the result is left unknown. *Reason:* the formula language has no trigonometry, so a heading cannot be compared directly with a legend angle. The legend is realised through the stall it governs. A narrowing on the exception span was rejected by the validator ("a span that decides when the rule applies is carried as its words say"), so this reading is stated in the obligation as a definedWhen instead. *Reversal signal:* if an angle-of-heading primitive is added, compare the heading with the legend directly and remove the unknown branch.

**NRS_484B_473_2 (dim lights on a lawfully parked vehicle at night).** *Decision:*
- "lights displayed" and "in the event cowl or parking lamps are not used" are both read as the headlamps being on (`sig.headlamp` ≠ off).
- The duty is low_beam.
- "lawfully" is the rule set `lawful` with scope purpose `standing_or_parking`.
- "parked" is standing, or at rest for the dwell window.
- "nighttime" is `env.darkness`.

*Reason:* `sig.position_lamp` lumps the cowl and parking lamps in with the tail lamps, which are lit whenever the headlamps are, so using it would make the duty never apply. No purpose is declared, because this node constrains lamps, not where a vehicle stands. *Reversal signal:* if `sig.position_lamp` is split so that parking and cowl lamps are separate from tail lamps, add "parking lamps not lit" to the applicability.

**NRS_484B_477_1a (alley in a business district).** *Decision:*
- The duty is "not at rest", with DEF-260's exceptions over any other road user, plus the meets_duty exception for expeditious loading or unloading of goods.
- That exception is a door open (`sig.door_open`) on a halt not yet held for `p.commercial_loading_dwell_time`. This is the standard "expeditious", operationalized with surrogate false.
- "Unless otherwise provided by ordinance" is lifts_duty through the new assumption `asm.local_ordinance_on_alley_halting`.
- The business district is the reused `asm.in_business_district`.

*Reason:* neither the ordinance nor the district can be observed. The door is the observable conduct of loading; it cannot tell goods from passengers, which is disclosed as a purpose narrowing. *Reversal signal:* if cargo-door or vehicle-class signals become available, restrict the exception to goods.

## For the operator

- **Two new parameters, used by NRS_484B_460:**
  - `p.stall_axis_heading_tolerance`: 0.98 ratio, about 11°.
  - `p.parking_angle_tolerance`: 5.0 deg.

  All other parameters are re-proposed with their existing values and conventions.
- **Two new assumptions:**
  - `asm.left_curb_parking_ordinance` (457(2)).
  - `asm.local_ordinance_on_alley_halting` (477(1)).

  Scenes that do not declare them treat the ordinance as absent only where the source says so; otherwise the result is unknown.
- **Traffic aggregate:** `DEF-NRS-484A-285::traffic` is used only by the 450 nodes and 457-1, where the law's table admits it. 460 and 477-1a quantify conflict over any other road user.
- **457-1 span s1:** the text includes the bracket marker "[(2) and (3) appended below]" as the law line supplies it. The validator accepted it.

<!-- batch-29 -->
# Plan — batch 29

No law-local aggregates are needed: every class word in these laws (vehicle, motor vehicle, traffic) is an admitted aggregate, so `aggregates.jsonl` is empty.

**NRS_484B_477_1b (no stopping/standing/parking in an "other" alley if it leaves under 10 feet free).** Decision: the subject is the vehicle aggregate. The local-ordinance carve-out is the declared assumption `asm.local_ordinance_on_alley_halting` (lifts the duty). "in any other" alley is read as not a business-district alley through `asm.in_business_district` declared false. The width left available is measured across the vehicle on each side: the smaller of the distance to the nearest road edge on that side and the lateral gap to any member of traffic at rest abreast. The larger of the two sides is compared with the quoted 10 feet. The prohibited conduct is any halt, with the exception the definition of "stop" carries (conflict with traffic, police officer, device) read for the whole compound. Reason: the definition of "stop" applies because stopping is prohibited, and stand/park are halts that stop already covers. Counting moving traffic as an obstruction would turn every passing car into a violation. Reversal signal: the operator says the alley's own width (not the room beside the vehicle) should be measured, or that stand/park must be read without the stop exception.

**NRS_484B_477_2 (no halting in an alley so as to block an entrance to abutting property).** Decision: "block" is read as the footprint overlapping the entrance, or the body abreast of it along the occupied carrier within `p.curbside_frontage_reach`. Entrances of kind driveway, private_road and property count; an alley junction does not. Reason: "or entrance to any abutting property" covers entrances whoever owns them, and an alley junction is not an entrance to property. Reversal signal: the operator wants blocking read only as physical overlap of the entrance, or wants alley junctions included.

**NRS_484B_490 (no parking on a narrow highway where devices prohibit it).** Decision: "narrow highway" is the posted zone sign of kind narrow_highway, so no assumption is declared. The prohibiting devices are a no_parking/no_standing/no_stopping regulatory sign whose conditions hold, or a no_parking/no_stopping curb zone. "Park" means at rest unless a door is open during the halt and the halt has lasted no longer than `p.commercial_loading_dwell_time`. Reason: the definition of "park" excepts temporary loading or unloading, and an open door is the conduct that shows it. Reversal signal: the operator says highway narrowness must come from road geometry rather than signage.

**NRS_484B_493 (no standing or parking on the left of a one-way street where devices give notice).** Decision: "street" is `asm.within_city_limits`. The left-hand side is judged against the roadway's designated direction, not the vehicle's heading: the vehicle is nearer a left edge than every right edge. The notice is a no_standing/no_parking/no_stopping sign whose conditions hold, or a prohibiting curb zone. "Stand or park" is `drv.motion.standing`. Reason: a parked car may face either way, so only the roadway's direction fixes its sides. Reversal signal: the operator says a specific sign code for "left side" exists, or that the side should be read by lane position.

**NRS_484B_497 (no standing or parking on the left of a laned one-way roadway unless devices permit it).** Decision: "laned" means a lane on the roadway's highway has a recorded same-direction neighbour. The left side is read as in 493. The permitting devices (the lifts-duty exception) are a parking_permitted sign whose conditions hold, or a general-designation parking space. Reason: lane adjacency is the observable form of a multi-lane roadway, and only general bays permit every vehicle. Reversal signal: the operator wants restricted-designation bays to count as permits for eligible vehicles.

**NRS_484B_500 (no stopping/standing/parking at places designated hazardous or congested).** Decision: the designated place is a region governed by a zone sign of kind hazardous_place with no end attribute. The compound halt and the stop exception are read as in 477. Reason: the authority's ground for designating the place is not observed; the sign is the evidence. Reversal signal: the ontology gains a separate zone kind for congested places (see operator note).

**NRS_484B_503 (passenger curb loading zone: only expeditious passenger loading).** Decision: the zone is a passenger_loading curb zone. Its hours come from a governing parking_restricted zone sign's conditions; with no sign, the zone is in effect at all hours. The meets-duty exception is a door open during the halt with the halt no longer than `p.door_open_passenger_time` (this operationalizes "expeditious"). "for any purpose or period of time" is a residue with no effect. Queue, officer and device halts stay excepted. Reason: an open door is the visible conduct of loading passengers, and about a minute is the time a passenger needs to board. Reversal signal: the operator wants a longer passenger dwell, or wants a zone with no hours sign treated as never in effect.

**NRS_484B_507_1 (freight curb loading zone, including paragraph 2's passenger stop).** Decision: three exceptions excuse a halt. (i) Expeditious handling of materials: the new duty fact `fact.carrying_materials_trip` is declared of s, a door is open, and the halt is no longer than `p.commercial_loading_dwell_time`. (ii) Paragraph 2's temporary passenger stop: a door is open, the halt is no longer than `p.door_open_passenger_time`, and no materials-carrying motor vehicle is outside the zone with s in its path ahead within the new `p.loading_zone_approach_reach`. (iii) The stop exception. Hours are read as in 503. Reason: whether a vehicle is carrying materials cannot be seen, so it has to be a declared fact, and the fact is what separates the materials purpose from the passenger purpose. "Waiting or about to enter" is read from the follower's position, not its intention. Reversal signal: the operator says freight purpose should be read from vehicle class (e.g. a truck) instead of a declared fact.

## For the operator

- **Stop/stand/park compound.** Every "stop, stand or park" node (477_1b, 477_2, 500, 503, 507_1) applies the exceptions in the definition of "stop" (conflict with other traffic, police officer, official device) to the whole compound. Read literally, "stand" has no such exception and queued or signal-held vehicles would violate. This is disclosed as a `reading` narrowing on each obligation span.
- **Hazardous or congested places (500).** The zone kind `hazardous_place` is read as the posted designation of both hazardous and congested places. If that kind is meant to cover hazards only, a zone kind for congested places is missing from the ontology.
- **Alley width (477_1b).** The width left available is read from road edges and halted traffic abreast of the vehicle, because an overlapped region's own outline gives no inside distance.
- **Left-hand side (493, 497).** The side is taken from the cross product of the roadway's direction with the vector to each edge's reference point. On a sharply curved way that reference point may lie off the stretch beside the vehicle.
- **New fact.** `fact.carrying_materials_trip` (kind duty, subject user) needs a delivery, freight or work record in the source to be declared.
- **New parameter.** `p.loading_zone_approach_reach` = 12.0 m (about two curbside vehicle spaces). All other parameters are re-proposed with their catalogue values: `p.halt_speed_tolerance`, `p.queue_standstill_gap`, `p.conflict_clearance`, `p.conflict_horizon`, `p.stop_point_tolerance`, `p.curbside_frontage_reach`, `p.commercial_loading_dwell_time`, `p.door_open_passenger_time`.

<!-- batch-30 -->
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

<!-- batch-31 -->
# Plan — batch 31

**NRS_484B_587_1.** Decision: one node, applicable when a vehicle's footprint enters or leaves a controlled-access region while entrance or exit signs govern a ramp lane of the scene. It is compliant when the entry is made over a ramp lane governed by an `entrance` sign. A departure is compliant when, at the observation before it, the vehicle overlapped a ramp lane governed by an `exit` sign. "shall not drive a vehicle onto or from any controlled-access highway" is one obligation span, because a node carries exactly one. Reason: "onto or from" is an event at one observation, so `drv.position.enters_region` and `drv.position.leaves_region` carry it. The devices "giving notice" are read as a status condition, not as the manoeuvre. Reversal signal: the ontology gains an atom for the access points of a controlled-access highway. Or reviewers find that a departure should be judged at the leaving observation rather than at the one before it.

**NRS_484B_587_2a.** Decision: on a controlled-access region, a vehicle whose footprint overlaps a shoulder or median, or overlaps no lane with a painted marking, must be at rest. This is the `requires`/`halt` case `outside_marked_lane`, with the halt, drive and creep witnesses. "shall not drive" is a condition span read through `drv.motion.at_rest`, so s7 is the node's single obligation span. Exceptions:
- "Required by an emergency" lifts the duty through the reused `fact.emergency_at_hand`.
- Subsection 3 meets the duty for the 210(4) vehicles on a paved shoulder governed by a `shoulder_use_permitted` sign whose conditions hold.

The 210(4) list is carried as a definition reference (source NRS-484B-210-1, quoting the (a)–(f) list), with a `why` saying only the vehicle classes are borrowed. s9 names it in `source_spans` and claims the vehicle aggregate alongside the listed classes. The subsection 4 intro ("The provisions of subparagraph (1) of paragraph (c) of subsection 1 do not apply to:") is a residue with scope `none`. A `no_effect` entry against NRS_484B_210_1 was rejected because the span does not name that law by its own words.

Reason: "on a controlled-access highway" (s6) is mapped only to `rel.occupies` + `st.controlled_access`. This differs from the index mapping of the same words in NRS_484B_208_1, which also reads a lane. Here the lanes belong to the obligation span s7, and reading them in s6 would turn the condition into the duty.

Gore areas have no region atom, so they are read only as "no marked lane under the footprint".

Reversal signal: the validator rejects the cross-law definition source for the 210(4) list. Or the ontology gains a gore-area region.

**NRS_484B_587_2b.** Decision: the same frame as 2a. The duty: no `drv.lane.enters_neighbour_lane` between a ramp lane and a non-ramp lane across a marking of the origin lane on that side whose type is `solid` or `double_solid` and whose colour is white. Reason: the line that "separates" the two lanes is the marking on their shared side. `solid_broken` is not read as solid. "shall not drive" is a condition span, and the subsection 4 intro is the same residue as in 2a. Reversal signal: reviewers read `solid_broken` as solid on the side being crossed, or want shoulder crossings included.

**NRS_484B_600_1c.** Decision: speed is at most the value of every in-effect maximum, structure_maximum or zone speed limit sign governing the occupied region. The beacon reading comes from the ontology. Reason: "posted by a public authority" is a status reading of the sign. The "particular portion" is the governed region the vehicle occupies. Reversal signal: minimum signs should be excluded explicitly elsewhere, or advisory limits are added to the ontology.

**NRS_484B_600_1e.** Decision: an unconditional speed bound against the literal 80 mph. Reason: "In any event" adds no condition. Reversal signal: none expected.

**NRS_484B_603_1.** Decision: one surrogate node whose stopping-distance bound applies at every observation of a vehicle. The listed occasions are factors of that one bound, not separate triggers:
- intersection, crest and curve → sight distance;
- weather → surface deceleration and visibility;
- special hazards → conflicting road users;
- narrow or winding → lane margin and curve lateral acceleration.

Reason: the statute states a duty to keep speed safe by degree; it does not state a list of places. "Approaching a curve" is read through the sight distance at the vehicle's position and, once on the curve, through its curvature. The ontology carries no curvature ahead of the road user. "Legal requirements" and "due care" are read through the same bound. "Lower than the prescribed limits does not relieve" is a residue with scope `none`. Reversal signal: the ontology gains preview curvature, or reviewers want each occasion as its own node.

**NRS_484B_620_2.** Decision: speed is at most the in-effect maximum or zone limit on a region governed by a `speed_zone` zone sign. "Upon the road" is read through the reused `asm.within_city_limits`, negated: under DEF-NRS-484A-215 a road is a highway outside a city, so the node applies only where the trace declares the scene outside city limits. Reason: no observable atom separates a road from a street. Reversal signal: the corpus reads "road" as any highway, in which case drop the assumption.

**NRS_484B_627_1a.** Decision: the duty applies once the impeding situation has held for `p.slow_vehicle_pull_right_time` (new, 10 s). The situation: a moving traffic follower within its two-second headway, and the subject more than `p.impeding_speed_margin` (new, 4.5 m/s) below the posted maximum. It also needs one lane each way and enough paved width. The subject must then be on a paved shoulder on its right or within `p.pull_over_edge_offset` of the right edge. Reason: "impede" is operationalized by the platooning differential, measured against the posted limit. The compliance with NRS 484B.630 is a residue, since that section is outside the corpus. Reversal signal: there is no posted maximum (the verdict is then unknown), or the corpus adds 484B.630.

## For the operator

- **Two new parameters, both values to review:**
  - `p.impeding_speed_margin` = 4.5 m/s, from the HCM two-lane platooning differential.
  - `p.slow_vehicle_pull_right_time` = 10 s.
- **The 210(4) list** in 587-2a/2b is carried as a definition reference to NRS-484B-210-1.
- **`asm.within_city_limits`** is reused negated in 620-2.
- **"to drive (or operate)" is a trigger span** in 600-1c, 600-1e and 620-2, so that the speed comparison is each node's single obligation span.
- **NRS 484B.627(1)(a):** "extreme right side" is operationalized with `p.pull_over_edge_offset`. Its blind witness masks `rel.surface_gap` together with `kin.extent`, so Core cannot recompute the gap.
- **NRS 484B.603(1) is a surrogate:** its verdicts are evidence, not legal conclusions.
- **NRS 484B.630 is not in the corpus,** so the "comply with NRS 484B.630" clause of 627-1a is a residue.

<!-- batch-32 -->
# Plan — batch 32

**NRS_484B_627_1b.** Decision: one obligation node. A slow motor vehicle that holds back traffic following it in its lane must drive in the extreme right-hand lane where its direction has at least two clearly marked lanes. The exception is passing slower moving vehicles. It reuses the NRS_484B_627_1a reading of "so slow as to impede": the vehicle's speed is below the posted maximum less a platoon-forming margin, and a follower is within the two-second headway. "Extreme right-hand lane" is the lane whose ordinal equals the count of lanes in that direction. "Necessary to pass" is passing alongside a slower moving vehicle at the observation or within a manoeuvre window (new `p.pass_manoeuvre_time`) before or after it. Reason: the words give a single duty with a measurable trigger. The window covers the closing and return phases of a pass, which the instantaneous `passes_alongside` concept alone would miss. Reversal signal: traces where a vehicle legitimately sets up a pass for longer than the window and gets flagged. Another sign would be reviewers wanting impeding read without a posted limit, for example against the flow speed of adjacent lanes.

**NRS_484B_627_2.** Decision: one obligation node. A vehicle on a roadway must not be at rest where a traffic road user has it in its path ahead within that road user's headway plus queue spacing. "Stop" is read under DEF-NRS-484A-260 because this line prohibits the stop and that definition's scope is "when prohibited". Its exceptions travel with the word whole: avoiding conflict with other traffic, and police or traffic-control-device directions (stop sign, red signal, railway signal or gate). The law's own exceptions are a stop necessary for safe operation (a conflict, or a road user in the path ahead at queue spacing) and a stop "in compliance with law" (a `required_by` rule-set reference). Reason: the definition's exceptions overlap the law's own, so carrying them whole costs nothing and keeps queued and signal-held vehicles out of violation. Reversal signal: queued vehicles or vehicles stopped for a pedestrian flagged as violating. That would mean the conflict reading is too narrow and should also cover pedestrians in a crosswalk ahead.

**NRS_484B_633_2.** Decision: one obligation node, applicable only where a structure_maximum speed limit sign governs the travel region on an elevated structure lying on a highway. The speed must not exceed that sign's value. Subsection (3), appended into the text, is segmented as conditions read through the sign's status: the Department's declaration and the posted signs. The 100-foot placement is not measured. Reason: the "maximum speed which can be maintained with safety to the structure" is by the statute's own terms the declared and posted value. No structural capacity is observable. Reversal signal: scenes whose structure limits are recorded as ordinary maximum signs, not as structure_maximum. The node would then be idle where it should judge.

**NRS_484B_653_1a.** Decision: one surrogate obligation node. A moving vehicle on a highway, or on premises open to the public (new assumption `asm.on_premises_open_to_public`), must not be in a serious conflict or a contact with a road user, obstruction or fire hydrant without braking at least the conflict-response deceleration. The closing sentence on reckless driving is definitional and kept as a residue, because it only names the offence. Reason: willful or wanton disregard is a state of mind. Conflict without response is the observable conduct closest to it, so the verdict is surrogate. Reversal signal: many violations from conflicts that other road users caused, which would call for requiring s to be the closing party. A second signal: the validator or reviewers reject a residue on a definitional span.

**NRS_484B_769.** Decision: one obligation node for bicycles, electric bicycles and electric scooters on a roadway. Wherever the device's turn indicator shows left or right, the rider gives a hand signal of the same meaning. The NRS 484B.420 manner is composed as a definition and read by meaning. The permitted right-arm posture is read as meaning "right", an exception that meets the duty. Reason: "all signals by hand and arm" can only be checked where a signal is shown, and an indicator is the observable sign of one. Brake lamps are not read as signals given. Reversal signal: datasets that record no turn indicators for these devices, which leaves the node idle. Turn signals would then have to be read from the turn itself (a turn intention), which needs a review decision.

**NRS_484B_777_1_o1.** Decision: subsection 1 is split into two nodes. o1 is the duty to ride as near the right side of the roadway as practicable, read as a lateral offset to the right road edge of at most `p.bicycle_right_edge_offset`, as in LVMC_11_40_100_o1. There are three exceptions. (a) A speed lawful by the posted limits and commensurate with nearby traffic travelling its way: this needs some nearby traffic, so the exception is not vacuous. (b) A declared left-turn intention at the roadway. (c) Not safe: read through subsection 2's two listed conditions, an obstruction or road user impeding right-side access, or a lane narrower than the 14-foot shared width. Reason: "lawful" is read through posted limits so the node does not refer to itself. "Without limitation" is closed to the listed conditions. Reversal signal: riders flagged while avoiding debris or animals the scene does not record as obstructions. Another sign would be the 30 m nearby reach proving too wide or too narrow on review.

**NRS_484B_777_1_o2.** Decision: the second duty in its own node. When passing a standing vehicle or one proceeding the same way, the rider keeps a surface gap of at least `p.bicycle_passing_clearance` (the door zone). This is a surrogate for due care, reused from LVMC_11_40_100_o2. The subsection's exceptions are carried as in o1, since the "except" governs the whole sentence. Reason: the two duties have different triggers, and the passing duty applies only while passing. Reversal signal: reviewers reading the exceptions (a)–(c) as limited to the right-side duty. They would then be dropped from o2.

**NRS_484B_777_3.** Decision: one obligation node, the LVMC_11_40_110 reading. No moving rider of the three aggregates on a roadway may ride abreast with two other such riders: a chain of three under `drv.interaction.abreast`. The exception for exclusive bicycle paths and lanes lifts the duty. Reason: "more than two abreast" is a rank of three or more, which the chain catches whether or not the outer riders are themselves abreast. Reversal signal: staggered groups flagged as three abreast, which would call for a tighter lateral gap.

**NRS_484B_785_1a.** Decision: a permission node. An electric scooter may be operated on a roadway or a bicycle lane or path at not more than 15 mph. The local-ordinance exception is composed from LVMC 11.40.185(A) and read as a posted bicycle/e-bike/e-scooter prohibition sign. It applies only where the trace declares the new assumption `asm.local_micromobility_ordinance`, and there it lifts the permission. Reason: the Las Vegas ordinance permits the same places "unless otherwise designated or posted", so the only observable difference is a posted prohibition. Reversal signal: corpora from other jurisdictions under NRS 484A.469 whose ordinances restrict scooter speed or place differently, which the sign reading would not capture.

## For the operator

- Ambiguous "stop" in NRS-484B-627-2: resolved to DEF-NRS-484A-260 by its "when prohibited" scope, with its exceptions carried whole.
- New assumptions: `asm.on_premises_open_to_public` (653-1a) and `asm.local_micromobility_ordinance` (785-1a). Traces must declare them for those branches to apply.
- New parameters: `p.pass_manoeuvre_time` 10 s, `p.nearby_traffic_reach` 30 m, `p.commensurate_speed_margin` 2.2 m/s, `p.right_side_access_reach` 15 m, `p.shared_lane_width` 4.3 m. All others are re-proposed with earlier values.
- Class words in "bicycle lane", "set aside for the exclusive use of bicycles …" and 777-1(2)(b) describe places or hypotheticals, so they claim no aggregate.
- 769 depends on turn indicators being recorded for bicycles and scooters. Where they are not, it stays idle.

<!-- batch-33 -->
# Plan — batch 33

**NRS_484B_913 (fire hose).** Decision: the duty applies to a vehicle whose body touches the outline of a hose obstruction that is not protected. The vehicle complies if it is at rest or if the source says it has the official's consent. Consent is a new permit fact, `fact.consent_to_drive_over_hose`. Reason: the fire department official in command is not a road user the source tracks, so consent can only come from a record. The fire department's ownership and the use the hose was laid for are read from the hose being on the way. "or place" covers every place, so the location words add no condition. Reversal signal: a source that tags hoses with their owner or with an incident, or that tracks the official at the scene as an agent, would turn those readings into observed conditions.

**NRS_484D_100_1 (when lamps must be lit).** Decision: a vehicle on a highway must show lit headlamps or position lamps in three cases: in darkness, when visibility is below 1,000 feet, or when a lamps_on sign governs its region. The parked-vehicle exception is a composition of NRS_484D_165_3 as an exception. "Of this State" is a residue. Reason: the exception reference points to the parked-vehicle provisions, and within this corpus that is 165(3). Which lamps each class of vehicle needs is left out under the approved equipment-specification abstraction. Reversal signal: other parked-vehicle provisions entering the corpus, or the operator wanting per-class lamp sets, would mean adding compositions or lamp atoms.

**NRS_484D_165_3 (parked vehicle lamps).** Decision: a vehicle at rest on a roadway or shoulder, during the 100(1) times, with insufficient light, must have its position lamps lit. The times are borrowed from NRS 484D.100 and the lamp requirement from 165(1), both as definition references. Reason: 100-1 already composes this rule as an exception, so a rule composition back to it would form a cycle. Borrowing the words avoids that. The 165(2) exception for sufficient street lighting is outside the corpus and not carried. Reversal signal: the validator rejects definition borrowing from a rule node, or 165(2) enters the corpus as a limit on this duty.

**NRS_484D_165_4 (dim headlamps when parked).** Decision: a standing vehicle with headlamps on must use low beam. Reason: "parked" maps to drv.motion.standing, as it did for NRS_484B_473_2. The words give no duration, so none is added. Reversal signal: a corpus concept that separates parking from halts in traffic would replace standing.

**NRS_484D_215_1_o1 (beam that reveals at a safe distance).** Decision: a moving motor vehicle on a roadway or shoulder, during the borrowed times, must use high beam, or low beam where its stopping distance fits within the low-beam sight distance. Headlamps off never comply. The rule yields to o2 through a composition exception. Reason: "a safe distance" is made concrete through the stopping-sight-distance model, using speed, reaction time and a deceleration chosen by road surface. Beam reach is not observed, so the low beam's reach is a parameter. Reversal signal: a source that reports beam reach or aim, or an operator wanting low beam always to count as compliant, would change the operationalization.

**NRS_484D_215_1_o2 (dim for oncoming vehicles).** Decision: while an oncoming vehicle is within 500 feet, the motor vehicle must use low beam. High beam or headlamps off violate. Reason: low beam is deemed to avoid glare, and the item's definition reference to 484D.210(2) names it. High beam toward an oncoming driver is read as glare. Reversal signal: a source that reports beam aim would let glare be judged directly.

**NRS_484D_400_5 (siren use).** Decision: an authorized emergency vehicle must not sound its siren unless the source declares an emergency call response or a pursuit; both facts are reused. Showing warning lamps without the siren is a permits case. The audible-range words and the "to warn" purpose are residues. Reason: neither changes when the siren may sound. Reversal signal: a corpus rule that ties siren use to pedestrians or other drivers being present would turn the warn clause into a condition.

**NRS_486_341 (motorcycle's full lane use).** Decision: a motor vehicle must not reach into a lane that a motorcycle or moped occupies by more than the intrusion tolerance while abreast of it. The tolerance is a new parameter, p.lane_intrusion_tolerance. Reason: losing full use of the lane is read as sharing its width side by side. Following within the lane without coming abreast is not read as depriving. Reversal signal: corpus guidance that counts tailgating or cutting in within the lane as deprivation would widen the reading.

**NRS_486_351_1 (lane splitting).** Decision: a motorcycle or moped must not be abreast of two other vehicles, one on its left and one on its right, in two different lanes that are same-direction neighbours or that its own footprint straddles. A police officer on duty lifts the duty through a new duty fact. Reason: "between" is read as abreast with opposite lateral bearings. "Adjacent" is read through st.lane_adjacency, or through the subject straddling both lanes. Reversal signal: a corpus adjacency relation for opposing lanes would extend the reading to them.

## For the operator

New facts proposed: `fact.consent_to_drive_over_hose` (permit, user_region) and `fact.driven_by_police_officer_on_duty` (duty, user). New parameter: `p.lane_intrusion_tolerance` (0.3 m). 165-3, 215-1 o1 and o2 borrow the NRS 484D.100 times as definition references, not rule compositions, so they do not form a cycle with 100-1's exception. 165(2), the sufficient-lighting exception for parked vehicles, is not in the corpus and is not modelled. The low-beam reach (p.headlamp_sight_distance) decides most 215-1 o1 verdicts at night and deserves calibration.

<!-- batch-34 -->
# Plan — batch 34

## NRS_486_351_2 (NRS-486-351-2, with NRS 486.351(3) as supplementary context)

**Decision.** One node, subject `s` of the admitted aggregates `DEF-NRS-486-041::motorcycle`,
`DEF-NRS-486-038::moped` and `DEF-NRS-486-057::trimobile`. The trimobile is claimed through its
admitted aggregate, not the class atom `ru.trimobile`. The obligation span
"abreast of or overtake or pass another vehicle within the same traffic lane" is one prohibition
with alternative acts, so the line gets one node, not two. The node is violated when either of the
following holds for some other road user `b` of the vehicle aggregate:

- **(A)** `s` is abreast of `b` (`drv.interaction.abreast`) while both footprints overlap one lane,
  and subsection 3 does not except it.
- **(B)** `s` passes `b` from behind (`drv.interaction.passes_from_behind`), and the two have shared
  a lane at every observation since `s` was last wholly behind `b` (`drv.interaction.wholly_behind`
  under `since`).

Under (B), an overtaking made from an adjacent lane is not "within the same traffic lane". A "pass"
that does not complete an overtaking means being side by side within the lane, so (A) carries it.
That reading is disclosed as a narrowing.

`b` is quantified inside the obligation, not made a binder. So a motorcycle alone in the scene is
judged, and it complies (the `permit` scenario).

**Reversal signal:** label disagreement on a lawful pass made from an adjacent lane and finished
back in the original lane (`branch_6`), or on a lane split inside one lane that does not complete.

**Subsection 3 (exception, meets_duty).** Riding two abreast is excepted only when all of these
hold:

- Both road users are motorcycles or mopeds. A trimobile is never covered (`branch_4`).
- Both drivers consent. This is the new declared fact `fact.consent_to_travel_abreast`, kind
  `consent`, subjects `user_pair`, read for (s, b) and for (b, s). "Of the drivers" is plural, so
  the consent of both is needed.
- The rank in that lane holds no more than the literal two: the road users abreast of `s` on that
  lane, plus `s` itself, number at most two (`branch_3`).

The exception lifts only branch (A). Subsection 3 permits riding abreast, not overtaking within the
lane (`branch_5`). `branch_1` and `branch_2` differ only in the second driver's consent, which
shows that one-sided consent is weaker than what the words require.

**Reversal signal:** an operator ruling that one driver's consent suffices, or that subsection 3
also permits passing within the lane.

**Other decisions:**

- **"Except as provided in subsection 3"** is boilerplate. It only connects the prohibition to the
  subsection 3 spans, which carry the exception's content. Subsection 3 is not a corpus node, so
  there is nothing to compose.
- **"a person shall not drive"** is one subject span on `ru.subject`, reusing the index mapping of
  "a person". It carries an `observable_reading` narrowing of category `agency`, and so does
  "be operated" / "the drivers". Being abreast needs no motion: a vehicle brought to rest beside
  another in the same lane is still driven abreast of it.
- **"traffic lane"** is mapped to `st.lane` only, as the mapping index does for NRS_486_341 and
  NRS_486_351_1. The definitions table lists "traffic" for this law, but here the word only names
  the lane and decides no road user's membership, so `DEF-NRS-484A-285::traffic` is not claimed.
- **Parameters.**
  - `p.following_heading_tolerance` is proposed again with its earlier value and convention.
  - `p.in_lane_abreast_lateral_gap` is new, set to a lane width (3.7 m). It makes the abreast
    concept's lateral bound decide nothing that the shared lane does not already decide. The
    existing rider value `p.abreast_lateral_gap` (1.0 m) would miss a motorcycle at one edge of a
    wide lane beside a car at the other.
  - **Reversal signal:** a reviewer preferring a dedicated "side by side in one lane" concept with
    no lateral bound.
- **Blind scenario.** It masks `rel.longitudinal_overlap` with `kin.extent` and `rel.surface_gap`,
  so that Core cannot recompute the overlap.

## For the operator

- New declared fact `fact.consent_to_travel_abreast` (consent, user_pair). A source declares it
  from a group-ride or formation record. Without such a record, riding two abreast stays unknown
  rather than excepted.
- New parameter `p.in_lane_abreast_lateral_gap` = 3.7 m (AASHTO 12 ft lane), awaiting review.
- No gaps were filed.
