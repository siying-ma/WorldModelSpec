# LVMC_11_22_020 — task result

**Final verdict: OK** (6 witnesses, 7 names, composes nothing)

## Gate runs
1. Skeleton, unchanged (accidental; not counted): `UNUSED_CLAIM` for every claimed name.
2. Skeleton, unchanged (accidental repeat; not counted): same.
3. After writing the rule and witnesses: `OK`.

## What was written
- Class: `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- Applicability: `asm.within_city_limits` ∧ ¬`drv_motion_at_rest(s, p.halt_speed_tolerance)` ∧
  ∃ region of kind `highway` h with `rel_occupies(s, h)`.
- Obligation (surrogate): ¬∃ road user u ≠ s with `rel_contact(s,u)` ∨
  (`prim_closest_approach_within(s,u,p.conflict_horizon)` ∧
  `prim_closest_approach_distance(s,u,p.conflict_horizon) < p.conflict_clearance`).
- Witnesses: forbid (crossing car, the centres meet inside the horizon, no contact), permit (a
  faster car ahead, moving away), idle (subject at speed 0), blind (forbid's geometry with
  kin.speed masked), branch_1 (subject alone), and an added branch_2 (a car driving alongside at the
  same velocity with overlapping bodies: contact with no approach of the centres, violated). branch_2
  tests the `rel_contact` leaf on its own.

## Choices left open
None beyond the record. No narrowings were declared. The `.not (.same s u)` exclusion is in the
record's words ("other than s").

## Why I finished
The gate returned OK. I found no defect in the node.
