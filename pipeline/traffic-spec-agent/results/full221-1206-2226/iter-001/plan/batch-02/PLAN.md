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
