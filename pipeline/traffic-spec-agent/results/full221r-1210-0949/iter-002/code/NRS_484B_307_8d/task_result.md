# NRS_484B_307_8d — task result

**Final verdict: OK** (17 witnesses, 24 names, composes NRS_484B_307_8a_o1)

## Gate runs
1. Skeletons, unchanged: `CHECK_FAIL` (no formula read NRS_484B_307_8a_o1). This run did not count against the budget.
2. Rule and witnesses written: `OK`.

## How the rule is written
- **Class (g3/g6):** the five admitted aggregates plus `ru_trimobile`, joined by `or`, on `s`.
- **Carrier (g5):** `x` ranges over the intersections and `c` over the travel regions, with `st_lane_enters c x`. The st.lane_enters carrier guard is checked during the wait. It holds where `c` is a lane that `s` occupies (`existsRegion lane` with `same`), or where no lane that `s` occupies enters `x`.
- **Steady red alone (g1/g6):** some traffic signal head governing `c` shows circular_red, and no head governing `c` shows any other SignalIndication spelling. This is part of the wait state, so it must hold at every observation of the wait ("the signal does not change").
- **Wait (g5) and compliance (g2):** `waiting` means:
  - `s` is at rest on `c`;
  - its footprint does not overlap `x`;
  - steady red alone governs `c`;
  - the carrier guard holds;
  - `.rule NRS_484B_307_8a_o1 {s↦s}` holds.

  Two complete cycles are `.count greenElsewhere waiting .gt 2`, read at an observation of the wait. The count runs from the start of the latest run of the wait, which is the halt. `greenElsewhere` is true when a head governing a travel region that enters `x`, and that `s` does not occupy, shows circular_green or a green arrow.
- **Proceeding (g4):** `.since (proceeding ∧ 8a) (waiting ∧ count)`. In `proceeding`, `s` is either not at rest on `c`, or occupies `x` having entered it from `c` (`since (occupies s x) (enters_region s x ∧ occupies s c)`). The conjunct `moved` (not at rest, or in `x`) keeps the wait's own observations out of the applicability, so 8a compliance is required at every observation since the halt.
- **No-turn devices (g7):** this applies only where `s` occupies `x`. With a no_left_turn regulatory sign governing `c` whose conditions hold for `s`, the heading change since entry must not be ≥ `p.turn_heading_min`. With a no_right_turn sign, it must not be ≤ −`p.turn_heading_min`. The step is `p.heading_since_step_carla_scene_graph`.
- **Yield (g8/g9/g10):** either `s` is at rest or its longitudinal acceleration is ≤ −`p.conflict_response_deceleration`, or no other road user approaches it as below:
  - **Pedestrian:** on a crosswalk at `x` (`st_entrance_of` a carrier that enters `x`), directed (`dev_governs_crossing`) by either a pedestrian head showing walk or dont_walk_flashing, or a traffic head showing circular_green. It must come within `p.pedestrian_crossing_conflict_horizon`, to a distance below `p.pedestrian_crossing_conflict_clearance`.
  - **Traffic member:** on a carrier `c4` that enters `x`, or in `x` having entered it from `c4`, while a head governing `c4` shows green or a green arrow. It must come within `p.conflict_horizon`, to a distance below `p.conflict_clearance`.
- **Permission:** `permission := true`, `obligation := .tt`, and one case `proceed_after_two_cycles` (permits, `shown := ¬at_rest s`, `when := .tt`, since the case's situation is the applicability itself).

## Choices the node left open
None beyond the record's applicability text, so no narrowing is declared. Two formal devices are equivalent to the record and are not readings:
- 8a compliance is folded into the wait state and the proceeding state, rather than checked as a separate "since the halt" clause.
- The `moved` conjunct keeps the `since` from being satisfied at a wait observation.

## Witnesses
All are built from one parametrised scene generator: 50 observations, every 50 ms. The 50 ms spacing keeps the heading change since entry integrable at the run's step.

| Witness | Expected | What it shows |
|---|---|---|
| permit | compliant | motorcycle waits; cross head rises 3 times; proceeds straight (window: in X, off C) |
| idle | not applicable | green head, no halt |
| blind | unknown | as permit, with `dev.traffic_signal` masked |
| branch_1 | not applicable | still waiting |
| branch_2 | not applicable | red plus green right arrow during the wait |
| branch_3 | compliant | roadway approach segment as carrier |
| branch_4 | not applicable | no-left-turn sign and a left turn |
| branch_5 | not applicable | no-right-turn sign and a right turn |
| branch_6 | not applicable | pedestrian under walk, no response from `s` |
| branch_7 | not applicable | pedestrian directed by a traffic head's circular_green |
| branch_8 | not applicable | car on the cross lane under green |
| branch_9 | not applicable | car in X that entered from the cross lane under green |
| branch_10–14 | compliant | as permit, with `s` a moped, trimobile, bicycle, electric bicycle or electric scooter |

## Why I finished
The gate returned OK. One doubt about how the record maps g5 is left for the reviewer in `node_report.json`.
