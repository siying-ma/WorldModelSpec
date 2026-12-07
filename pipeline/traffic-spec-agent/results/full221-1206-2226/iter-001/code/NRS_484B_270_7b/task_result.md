# NRS_484B_270_7b — task result

## Final verdict
**OK** (6 witnesses, composes nothing).

## Gate runs
1. `OK`: the first and only run. No changes were needed afterwards.

(Before that, a stray shell command that was not the gate command was refused by the hook. It did not run the gate and used no gate run.)

## How the rule is written
- **Class of `s` (g2):** an `or` of `ru_aggregate s` for DEF-NRS-484A-025::bicycle, DEF-NRS-484B-017::electric_bicycle and DEF-NRS-484B-018::electric_scooter.
- **Applicability (g3 + g4):** `existsUser v`. `v` is not `s`, `v` is in `ru_aggregate DEF-NRS-484A-130::motor_vehicle`, and `drv_interaction_passes_from_behind s v [p.following_heading_tolerance]` holds.
- **Obligation (g3 + g5):** for every `v` that satisfies the same selection, `since safeHere (drv_interaction_wholly_behind s v)` must hold. `safeHere` means: not `rel_contact s v`, and wherever `rel_longitudinal_overlap s v > 0`, `rel_surface_gap s v "lateral" ≥ p.bicycle_passing_clearance`.

## Choices the node left open
- **Argument order of the relations:** I put the rider first (`s, v`). This means the overlap and the lateral gap are measured on the rider's heading, as the operationalization's convention says ("projections on the rider's heading").
- **The `since` operator:** the existential in `since` picks out the latest wholly-behind observation. If any earlier start would satisfy it, the latest one does too, because its stretch is a subset. So the formula judges exactly the stretch the obligation names.
- I declared no narrowings of my own.

## Witnesses
- The car (track 2) is 5 m × 2 m and heads east at y = 0. The cyclist (track 1) is 2 m × 0.6 m and heads east too.
- Lateral gaps while abreast:
  - `forbid`: 0.3 m
  - `permit` and `blind`: 1.5 m
  - `branch_1`: 1.5 m, then 0.4 m
- `idle`: the cyclist stays 0.5 m behind the car's rear the whole time.
- `branch_2`: the cyclist rides 0.5 m behind the car's rear in the same line, moves out while still wholly behind, then passes with a 1.5 m gap.
- `blind` masks the four atoms the node lists, so the result is unknown.

## Note
`branch_2` follows its narrative. The observations before the last wholly-behind one break no clearance anyway, because the overlap is negative there. So `branch_2` does not on its own tell a `since` reading apart from an "always in the past" reading. Other witnesses do exercise the `wholly_behind` leaf (the gate reported no VACUOUS).

## Why I finished
The gate returned OK on the first run.
