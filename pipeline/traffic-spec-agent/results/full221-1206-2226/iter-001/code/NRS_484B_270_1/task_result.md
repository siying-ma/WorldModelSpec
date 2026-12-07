# NRS_484B_270_1 — task result

**Final verdict: OK** (5 witnesses, 5 names, composes nothing; "reported, not judged: 3 witness(es) not decided with the run's library as the rule-set members").

## Gate runs
1. Skeleton, unchanged — `DECLARATION_MISMATCH` (rule-set operators [] ≠ ['#lawful:every']); not counted (the files were identical to the skeletons).
2. Rule and witnesses written — `OK`.

(Before run 1, one shell call that was not the gate command was refused by the hook; it ran nothing.)

## The rule
- Class of `s`: `ru_aggregate s "DEF-NRS-484A-130::motor_vehicle"`.
- `lawfulRider r` := `not (same r s) ∧ (bicycle ∨ electric_bicycle ∨ electric_scooter aggregate of r) ∧ lawful .every "r"` (a4 + a5).
- Applicability: `not drv_motion_at_rest s (p.halt_speed_tolerance)` ∧ `existsUser r lawfulRider`.
- Obligation: `forallUser r (lawfulRider → ¬(prim_closest_approach_within s r h ∧ prim_closest_approach_distance s r h < p.conflict_clearance ∧ accel r ≤ −p.conflict_response_deceleration ∧ accel s > −p.conflict_response_deceleration))`, with h = p.conflict_horizon.

## Choices the node left open
- The rider's whole selection (other than s, class, lawful) is restated in the obligation's antecedent, so "every such r" denotes the same riders as the applicability's.
- The distance primitive takes the same horizon as the `within` primitive (p.conflict_horizon), as the record states.
- No narrowings were declared.

## Witnesses
The road is open and runs along +x. s is a car going east at 12 m/s. A cyclist rides 15 m ahead at 5 m/s. Closest approach comes 15/7, 8/7 and 1/7 s ahead, all inside the 3 s horizon.
- forbid: the lateral offset is 1 m, below the 2.5 m clearance. The cyclist decelerates at 3 m/s² and s does not decelerate.
- permit: the lateral offset is 5 m and neither brakes.
- idle: the only other road user is a car.
- blind: same as forbid, with `kin.accel_longitudinal` masked.
- branch_1: same as forbid, and s also decelerates at 3 m/s².

`setMembers` contains one small rule that applies to every road user and has obligation `tt`, so `lawful .every r` is true.

## Doubt (also in node_report.json)
With the run's library as members, `lawful .every r` was not decided in 3 witnesses. In real traces the rule may often come out unknown unless every rule engaged for the rider is decided.

## Why I finished
The gate returned OK.
