# NRS_484B_533 — task result

## Final verdict

`WITNESS_FAIL` (1 gate run of 6). The only failure is the planned witness
`purpose_standing_or_parking_move`: expected `not_applicable`, got `compliant`. Under the record as
it stands, that planned verdict can't be reached, so the **node is wrong** (see below).

## Gate runs

1. `WITNESS_FAIL`: `purpose_standing_or_parking_move: expected not_applicable, got compliant`.
   All the other witnesses (forbid, permit, idle, blind, branch_1, purpose_…_halt) passed, and the
   build, checks, claims and anchoring passed too. I made no change after this run because the
   failure comes from the node, not from the files.

## What was written

- Class: `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- Applicability (w3, w4): `ru_occupant_count s = 0 ∧ |st_grade s| > p.grade_resolution`.
- Obligation (w2 plus the meets_duty exceptions w5–w7, written beside the duty):
  `¬drv_motion_standing(s; p.halt_speed_tolerance) ∨ (¬kin_engine_running ∧ kin_parking_brake ∧ wheelsTurned)`.
- w7 `wheelsTurned` is written per side, left positive. Take the left side as the example: the steer
  angle is > p.steer_angle_resolution, and there is a road edge `e` on a highway `h` that s occupies
  (`rel_occupies`, `st_on_way`) whose `prim_region_lateral_offset` is > 0. Also, every road edge `e2` on `h`
  with an offset < 0 has `st_region_geometry_distance` ≥ that of `e`. The right side mirrors this.
  "No opposite-side edge lies nearer" is written as "every opposite-side edge is at a distance ≥".
  This is the same statement, not a narrowing.
- `purposes := [.standingOrParking]` (the node declares it; the skeleton had left it out).
- No narrowings of my own.

## Why the node is wrong

The span is w2/w3/w4 together with the planned scenario `purpose_standing_or_parking_move`, which expects
`not_applicable`.

- The record's applicability is "s is a vehicle with no person in or on it whose position lies on
  a grade…". It doesn't read the vehicle's motion; standing (`drv.motion.standing`) belongs to
  the obligation.
- The purpose control (`Build.purposeControls`, `standingOrParking`) requires the move witness to
  have the same external situation as the halt witness. Only the subject's kinematics may differ (its
  extent is kept). `ru.occupant_count` (`RoadUser.occupants`), the grade (`RoadUser.roadGrade`) and
  the class are not kinematics, so they must match the halt witness: occupants 0, grade 5 %, a
  vehicle.
- So in the move witness the applicability holds and the obligation is true (the vehicle isn't
  standing). The verdict is necessarily `compliant`. `not_applicable` would need the applicability
  to be false, and the only way to get that is to change occupants or grade, which breaks the
  purpose control. Leaving occupants unobserved ("no occupant reported") would give unknown for an
  unmasked atom, which also breaks the purpose control.

**What the plan agent must change:** set the expected verdict of
`purpose_standing_or_parking_move` to `compliant`. The purpose control needs only "not violated", and
`compliant` is what this record's reading gives for an unattended vehicle that is moving on a grade.
The other way to fix it is to move standing into the applicability, which the record doesn't do and
I am not free to do.

## Choices the node left open

- Zero occupant count is written as a `.count` literal zero.
- In the witnesses, sides are read from `prim_region_lateral_offset` signs (left positive), and the
  steer angle is negative for wheels turned right.

## Why I finished

The only failing witness can't pass under the record's own applicability while the purpose
control holds. The record is wrong on that planned verdict, and I am not allowed to change the
planned verdict or the applicability, so I stopped instead of using more gate runs.
