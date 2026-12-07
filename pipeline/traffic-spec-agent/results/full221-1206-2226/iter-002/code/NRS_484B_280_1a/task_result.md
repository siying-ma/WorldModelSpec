# NRS_484B_280_1a — task result

**Final verdict: OK** (1 gate run of 6)

## Gate runs
1. `OK` — 7 witnesses, 6 names, composes nothing. This was the first run, so nothing was changed after it.

## The rule
- Class of `s`: `ru_aggregate s "DEF-NRS-484A-130::motor_vehicle"`.
- The selection, `selected(p)`, is `p ≠ s ∧ ru_aggregate p "DEF-NRS-484A-165::pedestrian" ∧ (rel_contact s p ∨ conflict(s,p))`. Here `conflict` is `prim_closest_approach_within s p horizon ∧ prim_closest_approach_distance s p horizon < clearance`.
- Applicability: `∃ p, selected(p)`.
- Obligation: `∀ p, selected(p) → (¬ rel_contact s p ∧ (conflict(s,p) → (drv_motion_at_rest s halt_speed_tolerance ∨ kin_accel_longitudinal s ≤ −conflict_response_deceleration)))`. The obligation repeats the applicability's full selection, as the record requires.

## Choices left open
- None beyond the record. I declared no narrowings.
- I added a `branch_3` witness that the plan did not include. In it the car is at rest and the pedestrian's body overlaps the car's front while the pedestrian walks away. That gives contact without conflict, so the contact leaves of the selection in both the applicability and the obligation each change a decided verdict.

## Witnesses
| Witness | Scene | Expected |
|---|---|---|
| `forbid` | Car at 10 m/s, pedestrian standing at (15, 1), car not braking | violated |
| `permit` | Same scene; car brakes at 4 m/s² and stops with its front 0.2 m short of the pedestrian's body | compliant |
| `idle` | Car alone | not applicable |
| `blind` | The `forbid` trace with `kin.accel_longitudinal` masked | unknown |
| `branch_1` | Car at rest; pedestrian crosses 2.5 m ahead | compliant |
| `branch_2` | Pedestrian 4 m ahead; car braking at 4 m/s² still touches them at 0.2 s | violated |
| `branch_3` | Car at rest; pedestrian's body overlaps its front while walking away (contact without conflict) | violated |

## Why I finished
The gate returned OK on the first run, and I have no unresolved doubt about how the node maps its spans.
