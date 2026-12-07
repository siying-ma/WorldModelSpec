# NRS_484B_153_2 — task result

**Final verdict: OK** (6 witnesses, 8 names, composes nothing)

## Gate runs
1. `UNUSED_CLAIM ru_subject`: the s2 element claims `ru.subject`, and the first version of the
   rule did not use it. Fix: the applicability now conjoins `ru_subject s` with the door atom.
2. `OK`.

(Before run 1, one shell call that was not the exact gate command was refused by the hook. It
did not count as a gate run.)

## The rule
- Class of `s` (s4): `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- Applicability (s2, s3, s5): `ru_subject s ∧ sig_door_open s "traffic"`.
- Obligation (s3, s6, s7): `¬ ∃ t. ¬same t s ∧ ru_aggregate t traffic ∧ ru_aggregate t vehicle ∧
  (∃ highway h. rel_occupies t h) ∧ ¬drv_motion_at_rest(t; p.halt_speed_tolerance) ∧
  prim_closest_approach_within(s, t; p.door_opening_horizon) ∧
  prim_closest_approach_distance(s, t; p.door_opening_horizon) < p.door_opening_clearance`.

## Choices the node left open
- I put `ru_subject` in the applicability and not in the binder class. Either place gives
  not-applicable when it fails.
- No other reading was needed, and I declared no narrowing. The record's applicability and
  obligation texts fix the placement of s5 (applicability) and s7 (obligation).

## Witnesses
- **Setup:** a highway rectangle, a parked car at the origin (speed 0), and a car passing east
  at 10 m/s. In the near lane (y = 2) its closest approach is 2 m, under the 3 m clearance and
  inside the 3 s horizon. In the far lane (y = 6) it is 6 m.
- **forbid:** traffic-side door open, near lane → violated.
- **permit:** door open, the parked car alone → compliant.
- **idle:** doors closed (`some []`) → not applicable.
- **blind:** `sig.door_open` masked while the obligation would be violated → unknown.
- **branch_1:** only the curb-side door open → not applicable.
- **branch_2:** passing car in the far lane → compliant.

## Why I finished
The gate returned OK, and no doubt about the record's mapping remains.
