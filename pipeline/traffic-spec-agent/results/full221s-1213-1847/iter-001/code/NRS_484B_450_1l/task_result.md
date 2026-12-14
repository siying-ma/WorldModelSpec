# NRS_484B_450_1l — task result

**Final verdict: OK** (17 witnesses, 32 names, composes nothing; the gate notes, without judging, that
3 witnesses are not decided when the run's library stands in for the rule-set members).

## Gate runs
1. **CHECK_FAIL**: `st_lane_enters` was read on a carrier `c` that ranged over `travel_region`
   without the lane-first guard that st.lane_enters' contract prescribes. Fix: I added
   `laneFirst c x := st_lane c ∨ ¬∃ lane ln. rel_occupies s ln ∧ st_lane_enters ln x`, worded as
   the gate asked.
2. **VACUOUS**: the guard's inner leaves (`rel_occupies s ln`, `st_lane_enters ln x`) moved no
   witness. Fix: I added `branch_11`, an unmarked approach. `s` stands on roadway segment 15, which
   enters intersection 21 under a stop sign. The curb lane `s` occupies is recorded to enter no
   intersection. A turn bay that does enter 21 lies outside `s`'s footprint.
3. **OK**.

## How the rule is written
- Class of `s`: `ru_subject s ∧ ru_aggregate s DEF-NRS-484A-320::vehicle` (s1, s3).
- Applicability (s9–s11): some `v ≠ s` of the vehicle aggregate, at rest (`drv_motion_at_rest`,
  p.halt_speed_tolerance). Their bodies are abreast (`rel_longitudinal_overlap s v > 0`), and the
  lateral `rel_surface_gap s v` is below p.free_passage_width. `v` occupies a highway `h`, and a
  road edge `e` lying on `h` (`st_on_way`) has |`prim_region_lateral_offset v e`| ≤
  p.pull_over_edge_offset. `v` is on `s`'s side toward `e`.
- Obligation: `¬ at_rest s`, or one of these exceptions:
  - s4: some `u ≠ s` of the traffic aggregate is either in `s`'s path ahead with the surface gap ≤
    p.queue_standstill_gap, or approaches `s` within p.conflict_horizon to a closest-approach
    distance below p.conflict_clearance.
  - s5: `.requiredBy .halt "s"`.
  - s6: a police_officer / stop human direction governs a travel region `s` occupies.
  - s7: the stop sign or red-signal approach at a stop line, a crosswalk or the intersection,
    within p.stop_point_tolerance, with `s` not occupying the intersection and the lane-first guard
    applied. Or an active railway signal or gate governs a region `s` occupies.
- `purposes := [.standingOrParking]`, as the node declares.

## Choices the node left open
- **"Has the sign of" (s9):** I wrote it as the product of the bearing's lateral component and the
  edge's lateral offset from `s`, taken as above zero. This is the same strict condition, written as
  a single leaf.
- **Gap in s4:** read as `rel_surface_gap s u` without a component, which gives the distance between
  the nearest points. That is the record's "gap between their bodies".
- **Red arrow "of any direction":** written as one disjunct per arrow direction.
- **No narrowings were declared.**

## Witnesses
- **Planned:** the 8 scenarios the node plans (forbid, permit, idle, blind, the purpose pair,
  branch_1 and branch_2).
- **Added, one per leaf of the exceptions:**
  - branch_3: closest approach.
  - branch_4: required_by, via a school bus showing flashing red lamps.
  - branch_5: police officer.
  - branch_6: stop sign at a stop line.
  - branch_7: red signal at a crosswalk.
  - branch_8: stop sign with only the intersection as the mark.
  - branch_9: railway lights flashing.
  - branch_10: railway gate down.
  - branch_11: the lane-first guard.
- **Set member:** every witness names one small rule, `member_school_bus_halt`. Its case requires
  its subject to halt where a school bus ahead shows flashing red lamps. Without it the library
  would declare no halt case, so `requiredBy` would stay unknown everywhere.

## Why I finished
The gate returned OK on run 3 of 6. One doubt is recorded in `node_report.json`: the lane-first
guard reads `st.lane`, which the node does not claim.
