# NRS_484B_363_2 — task result

**Final verdict: OK** (15 witnesses, 12 names, composes nothing).

## Gate runs
1. Skeleton (uncounted): `UNUSED_CLAIM` (every claimed name), as expected before writing.
2. Skeleton again (uncounted, an accidental re-run before editing): same.
3. After writing the rule and witnesses: **OK**. This was the only counted run.

## How the rule is written
- Class of `s`: `ru_aggregate s "DEF-NRS-484A-130::motor_vehicle"`.
- Applicability: `ru_subject s` ∧ `asm.school_session_day` (xa negated) ∧
  `asm.school_operation_half_hour_period` (xb negated) ∧ ∃ travel region `r`, ∃ zone sign `z`:
  `z` is of kind `school_crossing`, not an end sign, governs `r`, `s` occupies `r` (c1), and
  ¬(c) ∧ ¬(d), where
  - (c) = some speed limit beacon governs `r` ∧ `asm.pupils_in_class_hours` ∧ no beacon governing `r` is flashing (xc1–xc3);
  - (d) = no speed limit beacon governs `r` ∧ some zone sign `z2` of kind `school`, not an end sign, governs `r` with `prim_conditions_hold z2 s` false (xd1–xd2).
  (c) and (d) concern the selected region, so they go inside the quantifier, as the record's applicability says ("for some such r and z none of the exceptions holds").
- Obligation: `kin_speed s ≤ Units.mph 25` (m/s). "In excess of" is a strict comparison, so a speed exactly at the limit complies.

## Choices the node left open
None of substance. "No beacon governing r is flashing" is written as ¬∃ beacon (governs ∧ flashing), which is equivalent to the record's "no beacon governing r is flashing". I used this form so that the beacon variable is anchored without sitting under a negated antecedent. I declared no narrowings.

## Witnesses
These cover the 8 planned scenarios plus branch_5 through branch_11:
- branch_5: exception (b) — operating period declared false; not applicable.
- branch_6: pupils not in class with the beacon dark; violated.
- branch_7: the crossing sign is an end sign; not applicable.
- branch_8: the subject is in a lane the sign does not govern; not applicable.
- branch_9: the subject is a bicycle; not applicable.
- branch_10: the school zone sign's conditions hold; violated.
- branch_11: the school zone sign is an end sign; violated.

## Why I finished
The gate returned OK on the first counted run, and I have no open doubt about the record's mapping.
