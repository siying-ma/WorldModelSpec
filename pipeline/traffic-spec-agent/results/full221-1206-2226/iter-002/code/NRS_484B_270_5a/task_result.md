# NRS_484B_270_5a — task result

**Final verdict: OK** (8 witnesses, 6 names, composes nothing)

## Gate runs
1. (uncounted, skeleton unchanged) `UNUSED_CLAIM` on all six claimed names — expected baseline.
2. (uncounted, skeleton unchanged) same; a second accidental baseline run.
3. (counted, 1 of 6) **OK** after writing the rule and the witnesses.

(One earlier shell call was refused by the hook because it was not the exact gate command; it did not run.)

## Rule
- Class of `s`: `ru_aggregate s "DEF-NRS-484A-130::motor_vehicle"`.
- Selection (d5), the same in both formulas: `u ≠ s` ∧ (`ru_aggregate u` bicycle ∨ electric_bicycle ∨ electric_scooter) ∧ (`rel_contact s u` ∨ `prim_closest_approach_within s u p.conflict_horizon`).
- Applicability: `existsUser u selection`.
- Obligation: `forallUser u (selection → ¬rel_contact s u ∧ ((within ∧ prim_closest_approach_distance < p.conflict_clearance) → (drv_motion_at_rest s p.halt_speed_tolerance ∨ kin_accel_longitudinal s ≤ −p.conflict_response_deceleration)))`.

## Choices left open
- None beyond the record's own narrowings, which are not restated. `narrowings := []`.
- I kept `prim_closest_approach_within` in the conflict antecedent, as the record states it. Where the centres do not approach, it is false, so it decides the antecedent even though the distance is undefined there.

## Witnesses
- forbid, permit, idle, blind, branch_1–3 follow the planned narratives.
- I added `branch_4` (compliant): the car is at rest while a bicycle closes head-on within the horizon. It exercises the at-rest limb of the response.

## Why I finished
The gate returned OK, and I have no open doubt about the mapping, so I wrote no `node_report.json`.
