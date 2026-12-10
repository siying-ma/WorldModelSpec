# LVMC_11_60_040 — task result

**Final verdict: OK** (7 witnesses, composes nothing)

## Gate runs
1. Skeleton, unchanged (not counted): `DECLARATION_MISMATCH`, because `purposes` was `[]` and the node declares `standing_or_parking`. I then added `purposes := [.standingOrParking]` and wrote the formulas and scenes.
2. `OK`.

## How the rule is written
- Class of `s` (t1): `ru_aggregate s "DEF-LVMC-11-02-140::taxicab"`.
- Applicability: t3's `ru_aggregate s "DEF-NRS-484A-320::vehicle"` ∧ some `highway` region that `s` occupies (t4, `rel_occupies`) ∧ `asm.within_city_limits` (t5).
- Obligation: `¬ drv_motion_standing(s, p.halt_speed_tolerance)` (t2) ∨ some `curb_zone` that `s` occupies whose `st_curb_zone_kind` is `taxicab_stand` (t6/t7, meets_duty, so it sits beside the duty).
- t8 is the node's residue and has no formula. I added no narrowings: the record left no choice open.

## Witnesses
A highway with x from −100 to 100 m and y from −10 to 10 m. An eastbound lane with y from 0 to 4 m. A taxicab-stand curb zone with x from 20 to 40 m and y from 4 to 6 m. The subject is a 5 m × 1.8 m body. There are 3 observations, 1 s apart.

| Witness | Scene | Expected |
|---|---|---|
| forbid | At rest in the lane with its doors closed | violated |
| permit | At rest inside the stand | compliant |
| idle | No class listed | not applicable |
| blind | Door state unobserved (`sig.door_open` masked) | unknown |
| branch_1 | Curb door open | compliant |
| purpose_…_halt | At rest throughout | violated |
| purpose_…_move | Moving at 6 m/s in the same external situation | compliant |

## Choice left open, and the doubt it raises
In the `idle` witness, the narrative's "passenger car not listed ru.taxicab" cannot be written as `ru.motor_vehicle`. For the taxicab aggregate, the reading classifies `ru.motor_vehicle` as *unresolved*, so the class would be unknown and the rule would not be not-applicable. I built the car with an empty class list instead, which decides membership as false. I recorded this in `node_report.json`.

## Why I finished
The gate returned OK on the first counted run. The rule states the node's elements as mapped.
