# NRS_484B_450_1j — task result

**Final verdict: OK** (16 witnesses, 27 names, composes nothing; the gate reports, without judging,
that 5 witnesses are not decided when the run's own library is used as the rule-set members).

## Gate runs
1. (Not counted: the skeleton files were unchanged) DECLARATION_MISMATCH: `purposes` and the
   `requiredBy` operator were missing. That was expected from the skeleton.
2. WITNESS_FAIL: in the five device witnesses (branch_6..10), the fire-station entrance named highway 1
   in `ways`, but highway 1 was not in those scenes. Fix: added the highway region to those scenes.
3. OK.

## How the rule is written
- s4: the class of `s` is `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- s2: `ru_subject s` is joined into the applicability with "and".
- Applicability is s11 ∨ (s12 ∧ s13):
  - s11: some `fire_station_entrance` f with `st_region_geometry_distance s f ≤ 20 ft`.
  - s12/s13: some highway h that s occupies, an entrance f on h (`st_on_way`) and a `centre_line` k
    on h. The centre line's lateral offset from s and the entrance's must have the same sign, with
    the centre line's magnitude smaller. This is written as
    `(off k > 0 ∧ off f > off k) ∨ (off k < 0 ∧ off f < off k)`, using `prim_region_lateral_offset`.
    The same f must also be within 75 ft.
- Obligation: ¬`drv_motion_at_rest s (p.halt_speed_tolerance)`, or one of the four `meets_duty`
  exceptions, each as the node states it:
  - s5: some road user u, not s, in the traffic aggregate. Either u is in s's path ahead with
    `rel_surface_gap` ≤ queue gap, or the closest approach is within the horizon and below the
    clearance.
  - s6: `requiredBy .halt "s"`.
  - s7: a police-officer human direction with indication stop governs a travel region that s
    occupies.
  - s8: s occupies a travel region c, and c enters intersection x, which s does not occupy. Either
    a stop sign governs c, or a traffic signal governs c showing circular_red, flashing_red or a
    red_arrow (any direction). s is within the stop-point tolerance of a stop line or crosswalk
    recorded as marking c's entrance, or of x.
- `purposes := [.standingOrParking]`. No narrowings: there was no choice beyond the record.

## Witnesses
- The planned scenarios: forbid, permit, idle, blind, the two purpose controls, branch_1 and
  branch_2.
- Added branches:
  - branch_3: the opposite side with the centre line on s's right (the second sign disjunct).
  - branch_4: held in a queue (s5).
  - branch_5: a closely overtaking car (s5, conflict).
  - branch_6: a police officer (s7).
  - branch_7: a flagger. The witness set-member rule `W_flagger_halt` requires the halt (s6).
  - branch_8: a stop sign and stop line (s8).
  - branch_9: a red signal and crosswalk (s8).
  - branch_10: a stop sign and the intersection edge (s8).
- Every witness carries the set-member rule, so `requiredBy` is decided, false unless a flagger is
  present.

## Choices the node left open
- The s8 carrier ranges over `travel_region`, as the node states it. It does not add the
  `st.lane_enters` contract's "lanes first, other carriers only where no occupied lane enters the
  intersection" guard. It also does not add the contract's "duty owed through each carrier" rule.
  The node's obligation text is existential ("governs a carrier c s's footprint overlaps"). This
  doubt is recorded in `node_report.json`.

## Why I finished
The gate returned OK, and the rule states the node's elements as mapped.
