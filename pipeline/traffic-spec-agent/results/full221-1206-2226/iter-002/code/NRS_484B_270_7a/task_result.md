# NRS_484B_270_7a — task result

**Final verdict: OK** (8 witnesses, 5 names, composes nothing).

## Gate runs
1. `OK` — first run, on the files as written below. Nothing changed afterwards.

(One stray shell call, a no-op `echo`, was refused by the hook before the gate run; it did not reach the gate.)

## What was written
- **Class of `s` (f2):** `ru_aggregate s DEF-NRS-484A-025::bicycle ∨ ru_aggregate s DEF-NRS-484B-017::electric_bicycle ∨ ru_aggregate s DEF-NRS-484B-018::electric_scooter`.
- **Applicability:** `tt`, as the record states.
- **Obligation (f3, f4, f5):** `∀ v. (¬ same v s ∧ ru_aggregate v DEF-NRS-484A-130::motor_vehicle) → ¬(¬ drv_motion_at_rest s [p.halt_speed_tolerance] ∧ prim_closest_approach_within s v [p.conflict_horizon] ∧ prim_closest_approach_distance s v [p.conflict_horizon] < p.conflict_clearance ∧ kin_accel_longitudinal v ≤ −p.conflict_response_deceleration)`.
  The closest-approach primitives tie `v` to `s`. Where the centres do not approach, the `within` conjunct is false and decides the conjunction, as the record states.

## Choices left open
None beyond the record. The rule has no narrowings of its own. Declarations are unchanged from the skeleton.

## Witnesses
Each witness is a single observation, because the rule reads only the judged instant. The car is track 2, heading east at 10 m/s from the origin.
- `forbid`: the cyclist swerves south from (15, 7.5) at 5 m/s. The centres meet at 1.5 s with a closest distance of 0 m, and the car brakes at −4 m/s². Expected violated.
- `permit`: the cyclist rides at the lane edge, 3.5 m lateral. The closest distance is 3.5 m and the car's acceleration is 0. Expected compliant.
- `idle`: the subject is a pedestrian and the car brakes. Expected not applicable.
- `blind`: the same scene as `forbid`, with `kin.accel_longitudinal` masked. Expected unknown.
- `branch_1`: a cyclist and a pedestrian, with no motor vehicle in the scene. Expected compliant.
- `branch_2`: a cyclist at rest (speed 0) in the car's path, with the car braking. Expected compliant.
- `branch_3` (extra): the car moves away from the cyclist while braking, so the centres never approach. Expected compliant.
- `branch_4` (extra): the car approaches within the horizon to no closer than 3.5 m while braking. Expected compliant.

## Why I finished
The gate returned `OK` on the first run. There are no open doubts, so I wrote no `node_report.json`.
