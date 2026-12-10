# NRS_484B_253_o1 — task result

**Final verdict: OK** (11 witnesses, 14 names, composes nothing)

## Gate runs
1. `WITNESS_FAIL`: `branch_5` came out unknown (`absent_atom:st_lane_enters`, `st_lane_direction`). In that witness, o's first scene inside x didn't overlap its approach lane c3. So under the contract's guard, the intersection region itself (a `travel_region` with no lane record) was left as a possible carrier with an unknown entrance. The witness was wrong: a vehicle seen entering x should also be seen on its approach. I moved o so that at its entry instant it overlaps both c3 and x.
2. `OK`.

## How the rule is written
- **Class (j1):** `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- **Applicability (j2, j3):** there is an intersection x that s occupies, and s's declared `int.left_turn` at x holds at the judged observation. This follows the record's `applicability`: j5 and j6 sit in the obligation as the condition that raises the duty ("with no such o, s complies").
- **Obligation:** for every intersection x selected the same way (occupies ∧ intention, rule 3c), and for every road user o, the following must hold. If all of these are true:
  - o is not s;
  - o is in the vehicle aggregate;
  - o approaches from the opposite direction (j5);
  - o is within x (j6) or is an immediate hazard (j7);
  - `prim_closest_approach_within s o p.conflict_horizon`;
  - `prim_closest_approach_distance s o p.conflict_horizon < p.conflict_clearance`;

  then s must be at rest (`drv_motion_at_rest s p.halt_speed_tolerance`) or have `kin_accel_longitudinal s ≤ −p.conflict_response_deceleration`.
- **j5:** each road user's approach carrier follows the `st.lane_enters` contract. A carrier is either:
  - a lane the road user occupies that enters x, or
  - a `travel_region` it occupies that enters x, provided no lane it occupies enters x (the contract's guard).

  s's carrier is the one it had at its latest entry into x: `since (¬enters) (enters ∧ carrier)`. o's carrier is the one it occupies while outside x, or, once o is within x, the one it had at its latest entry. The two carriers are opposite when the dot product of their `st_lane_direction` components is below `−p.oncoming_heading_tolerance`. When there are several carriers, any opposed pair raises the duty.
- **j7:** `st_region_geometry_distance o x < kin_speed o × p.yield_critical_gap`, combined with j6 by `or`.
- **j8 (meets_duty):** nothing beyond the duty. A turn made with no such o present complies because the implication is vacuous.
- **Open choices:** "below" is written as strict `lt`, and "at least" as `le` on the negated deceleration. No narrowings were declared.

## Witnesses
`forbid`, `permit`, `idle` and `blind` are written as the record planned them. I also added `branch_1` through `branch_7`:
- `branch_1`: s slows.
- `branch_2`: o is an immediate hazard while still outside x.
- `branch_3`: o stands still within x, so the hazard reading is false.
- `branch_4`: the approaches are roadway segments with no lanes.
- `branch_5`: a perpendicular vehicle.
- `branch_6`: o is a bicycle.
- `branch_7`: the closest approach is above the clearance.

## Doubts
Two doubts are recorded in `node_report.json`:
- **Intersection as a possible carrier:** because x itself is a `travel_region` with no carrier record, a road user that is first seen already wholly inside x leaves the approach unknown.
- **Entry before the recording:** if s entered x before the recording started, it has no approach carrier, so the duty never arises and the instant reads compliant rather than unknown.

## Why I finished
The gate returned `OK`. The two doubts above are left for the reviewer.
