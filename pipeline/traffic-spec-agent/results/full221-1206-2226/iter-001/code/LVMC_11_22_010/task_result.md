# LVMC_11_22_010 — task result

**Final verdict: OK** (5 witnesses, 6 names, composes nothing)

## Gate runs
1. `BUILD_FAIL` — `Term.measure` was given three arguments (`[]` params). Fix: `.measure "kin_accel_longitudinal" [vS]`.
2. `OK`.

## Rule as written
- Class of `s`: `ru_aggregate(s, "DEF-NRS-484A-320::vehicle")`.
- Applicability: `ru_subject(s) ∧ ¬ drv_motion_at_rest(s; p.halt_speed_tolerance)` (o1 and t1).
- Obligation (d1, surrogate): `¬ ∃u. ¬(u = s) ∧ prim_closest_approach_within(s,u; p.conflict_horizon) ∧ prim_closest_approach_distance(s,u; p.conflict_horizon) < p.conflict_clearance ∧ kin_accel_longitudinal(s) > −p.conflict_response_deceleration`.

## Choices the node left open
- Where `ru.subject` (o1) goes: I put it in the applicability as a conjunct. The record's own agency narrowing reads the person through the subject vehicle, so I declared no narrowing.
- I used strict comparisons because the record says "below" the clearance and "above" minus the response deceleration.
- I declared no narrowings: everything written is the record's own reading.

## Witnesses
All scenes have a straight eastbound course with cars of half-extent 2.25 × 0.9 m, a car (track 2) standing at x = 25 m, and instants at 0, 1 and 2 s.
- forbid: the subject holds 10 m/s with acceleration 0. The time to close is 2.5, 1.5 and 0.5 s, all inside the 3 s horizon, so the rule is violated.
- permit: the same approach, but the subject brakes at −3 m/s² (speeds 10, 7, 4). Compliant.
- idle: the subject is parked at speed 0. Not applicable.
- blind: the same as forbid with `kin.accel_longitudinal` masked. Unknown.
- branch_1: the subject drives alone. Compliant.

## Why I finished
The gate returned `OK` on the second run, and no doubt is left open.
