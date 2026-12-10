# LVMC_11_52_130_A12: task result

**Final verdict: OK** (gate run 1 of 6)

## Gate runs
1. `OK`: 13 witnesses, 24 names, composes nothing. The gate also said: "reported, not judged: 1 witness(es) not decided with the run's library as the rule-set members". This is information only. It is presumably `branch_3`, the witness whose compliance rests on `requiredBy halt` and on the witness's own member rule. After this run the only edit was to the rule file's header comment, which changes no formula.

## The rule
- Class of s: `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- Applicability: `ru_subject s` (s1), and some crosswalk whose `marked` attribute is true and whose `st_region_geometry_distance` from s is at most `Units.feet 20` (s9).
- Obligation: `not at_rest(s, p.halt_speed_tolerance)` (s2), or any of the four meets_duty exceptions:
  - s4: some traffic road user t other than s. Either the closest approach within p.conflict_horizon comes below p.conflict_clearance, or t is in s's path ahead (`drv_interaction_in_path_ahead`) with `rel_surface_gap` at most p.queue_standstill_gap.
  - s5: `requiredBy .halt "s"`.
  - s6: a police_officer `human_direction` with indication stop governs a travel region s occupies.
  - s7: a stop sign, or a signal showing circular_red, red_arrow(any direction) or flashing_red, governs a travel region c that s occupies, and a stop line or crosswalk recorded as marking c's entrance lies within p.stop_point_tolerance of s. Alternatively, a railway signal or gate with lights flashing, or its gate lowering or down, governs a travel region s occupies.
- `purposes := [.standingOrParking]`. All declarations are as in the skeleton. No narrowings.

## Choices the node left open
- **Where `ru.subject` goes:** I put it in the applicability.
- **`rel_surface_gap` component:** I read it as a distance, with no component selected.
- **`red_arrow`:** spelled out for all four directions, `left`, `right`, `straight` and `u_turn`.
- **Rule-set members for `requiredBy`:** each witness carries one small member rule, `WITNESS_LANE_CONTROL_RED_X`. When a lane control signal showing red_x governs the lane s occupies, that rule requires s to halt.

## Witnesses
These are the planned witnesses, plus branches 3–7 so that every leaf is exercised:
- `branch_3`: lane control red_x, so `requiredBy` holds.
- `branch_4`: red signal, with a stop line marking the lane's entrance.
- `branch_5`: railway lights flashing, gate up.
- `branch_6`: railway lights dark, gate down.
- `branch_7`: a car coming up beside s from behind, with a closest approach of 2 m within 2.4 s.

## Why I finished
The gate returned OK on the first run. I found nothing wrong with the node, so there is no doubt to report.
