# LVMC_11_52_130_A16 — task result

**Final verdict: OK** (16 witnesses, 26 names, composes nothing).

## Gate runs
1. (uncounted, skeleton as written) `DECLARATION_MISMATCH`: purposes `[]` vs `['standing_or_parking']`, rule-set operators `[]` vs `['#requiredBy:halt']`. I then wrote the rule and the witnesses.
2. `OK`. The gate also reported, without judging it: "7 witness(es) not decided with the run's library as the rule-set members". That is the `requiredBy halt` exception read against the real library rather than each witness's own `setMembers`.

## How the rule is written
- **Class (s3):** `ru_aggregate s "DEF-NRS-484A-320::vehicle"`. **s1:** `ru_subject s` is conjoined into the applicability.
- **Place (s8/s9):** `existsRegion elevated_structure z (rel_occupies s z ∨ st_region_geometry_distance s z ≤ 0)`.
- **s4 (lifts_duty, negated):** `existsUser b (¬same s b ∧ ru_aggregate b "DEF-NRS-484A-285::traffic" ∧ drv_interaction_in_path_ahead s b ∧ rel_surface_gap s b ≤ p.queue_standstill_gap)`. The gap is the two-argument read of `rel_surface_gap`, which is the distance.
- **s5 (lifts_duty, negated):** `requiredBy .halt "s"`.
- **s6 (lifts_duty, negated):** two limbs:
  - A police officer: a `human_direction` device with role `police_officer` and indication `stop` that governs a `travel_region` `s` occupies.
  - A device: a `travel_region` `c` that `s` occupies, governed by either
    - a `stop_sign`, or a `traffic_signal` showing `circular_red`, `red_arrow(left|right|straight|u_turn)` or `flashing_red`. Here `s` must be within `p.stop_point_tolerance` of a stop line or crosswalk with `st_entrance_of l c`, or of the intersection given by `st_lane_enters c i`; or
    - a `railway_signal_or_gate` with lights `flashing` or gate `lowering`/`down`. Here `s` must be within that tolerance of the same marks or of a `railway_crossing`.
- **Obligation (s2):** `¬(drv_motion_at_rest s ∨ drv_motion_standing s)`, both with `p.halt_speed_tolerance`.
- `purposes := [.standingOrParking]`. I declared no narrowings, because I made no choice beyond what the record states.

## Choices left open and what I chose
- "Ground distance is zero" is written as `≤ 0 m`. The distance is never negative, so this is the same as zero, and it avoids an exact-equality comparison on rationals.
- The witnesses supply the `requiredBy` library through `setMembers` as a small member rule, `MEMBER_HALT`. It requires a halt nowhere (applicability `.ff`) in every witness except `branch_4`, where it requires one everywhere (`.tt`).
- Branch witnesses I added so every exception leaf is exercised:
  - `branch_2`: a car 2 m ahead in the path → not applicable.
  - `branch_3`: the same car 12 m ahead → violated.
  - `branch_4`: a rule requires the halt → not applicable.
  - `branch_5`: a police officer directing stop → not applicable.
  - `branch_6`: a stop sign and a stop line 1 m ahead → not applicable.
  - `branch_7`: a circular red signal and a crosswalk 2 m ahead → not applicable.
  - `branch_8`: a stop sign and the intersection the lane enters 4 m ahead → not applicable.
  - `branch_9`: railway lights flashing and a crossing 3 m ahead → not applicable.
  - `branch_10`: railway gate down with lights dark → not applicable.

## Doubts (also in node_report.json)
- **s2:** `drv.motion.standing` implies `drv.motion.at_rest`, so the disjunction is equivalent to `at_rest` alone. The "stand / park" words add nothing to the verdict beyond "stop".
- **s5:** reading `requiredBy` against the run's library left 7 witnesses undecided. The gate reports this but does not judge it.

## Why I finished
The gate returned `OK` and the files carry the node's record as mapped.
