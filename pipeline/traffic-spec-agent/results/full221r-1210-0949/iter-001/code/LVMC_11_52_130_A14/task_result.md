# LVMC_11_52_130_A14 — task result

**Final verdict: OK** (14 witnesses, 24 names, composes nothing).

## Gate runs
1. Skeleton, uncounted: `DECLARATION_MISMATCH` (purposes `[]` and no rule-set operator). Expected, since the skeleton was unfilled.
2. Rule and witnesses written: `OK`. The gate also printed: "reported, not judged: 1 witness(es) not decided with the run's library as the rule-set members". Under the witnesses' own `setMembers` every witness reaches its expected verdict. With the run's library as members, one witness (most likely `branch_2`, whose halt is required by a lane-control red X) is not decided. The gate reports this and does not judge it.

## How the rule is written
- **Class of s** (s1, s3): `ru_subject s ∧ ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- **Applicability** (s9): some region of kind `bicycle_lane_or_path` that s occupies (`rel_occupies`).
- **Duty** (s2): `¬ drv_motion_at_rest(s; p.halt_speed_tolerance)`. Each `meets_duty` exception is a disjunct beside it:
  - **s4:** some road user t of `DEF-NRS-484A-285::traffic`, other than s, for which one of these holds:
    - `prim_closest_approach_within(s,t; p.conflict_horizon)` and the closest-approach distance is `< p.conflict_clearance`;
    - `drv_interaction_in_path_ahead(s,t)` and `rel_surface_gap(s,t)` (the distance form) is `≤ p.queue_standstill_gap`.
  - **s5:** `requiredBy .halt "s"`.
  - **s6:** a `human_direction` device with role `police_officer` and indication `stop` governs a `travel_region` that s occupies.
  - **s7:** one of these holds:
    - A `travel_region` c that s occupies has a stop line or crosswalk marking its entrance (`st_entrance_of`) within `p.stop_point_tolerance` of s's body (`st_region_geometry_distance`), and c is governed either by a stop sign or by a traffic signal showing `circular_red`, `flashing_red` or `red_arrow(any dir)`.
    - A railway signal or gate with lights `flashing`, or gate `lowering` or `down`, governs a travel region that s occupies.
- **Purposes:** `[.standingOrParking]`.

## Choices left open
- I put `ru_subject` (s1) in the binder class, beside the vehicle aggregate.
- **Factoring in s7:** the stop-sign and signal limbs share one region quantifier and one stop-line/crosswalk test. The record reads the same mark for both devices, so this changes no meaning.
- **`red_arrow` directions:** the record says "a red_arrow" without a direction, so the rule lists all four arrow directions (one enumeration leaf).
- **Narrowings:** none declared. Every span is written as the record maps it.

## Witnesses
`forbid`, `permit`, `idle`, `blind`, `branch_1` (police officer), and the two purpose pairs, as the plan names them. I added `branch_2` through `branch_8`:
- `branch_2`: required_by, through a lane-control red X member rule.
- `branch_3`: a cyclist closing on s from behind (closest-approach limb).
- `branch_4`: queued 2 m behind a stopped car (path-ahead limb).
- `branch_5`: stop sign with a stop line.
- `branch_6`: circular red with a crosswalk.
- `branch_7`: railway lights flashing.
- `branch_8`: railway gate down.

Every witness carries one small set member, `W_LANE_CONTROL_RED_X`, so `requiredBy` is decided (false) without the library.

## Why I finished
The gate returned `OK` on the first counted run. I have no open doubt about the node's mapping.
