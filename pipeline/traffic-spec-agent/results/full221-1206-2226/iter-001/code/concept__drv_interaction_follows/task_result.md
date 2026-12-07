# drv.interaction.follows — task result

**Final verdict: OK** (3 witnesses, 2 names, reads 2 atoms)

## Gate runs
1. `UNUSED_CLAIM` (rel_ahead_behind_in_lane, rel_same_direction). This run was on the untouched skeletons, started by mistake before any edit. The harness did not count it against the budget.
2. `OK`. This run was on the body and witnesses below.

## Body
`rel_ahead_behind_in_lane(b, a) ∧ rel_same_direction(a, b; heading_tolerance) ∧ ∀ c. ¬(rel_ahead_behind_in_lane(c, a) ∧ rel_ahead_behind_in_lane(b, c))`

## Choices the record left open
- **Quantifier range.** The contract says "every road user, whatever its class", so the quantifier ranges over every road user in the scene, and the body adds no class condition.
- **No exclusion of a and b.** The body does not test `same` to drop a and b from the quantifier. Both fall in its range but cannot satisfy the conjunction, because the atom never puts a road user ahead of itself (the dot product of a zero offset is not > 0). So only a third road user can make the quantified part false.
- **Narrowings.** None declared, because nothing beyond the contract's words had to be chosen.

## Witnesses
- **Setup.** There is one eastbound lane (region 10, x 0–200 m, y 0–4 m). Each car is 4 m × 2 m and drives at 10 m/s. The trace has 3 observations, 1 s apart. `heading_tolerance` is set to 9/10.
- **holds.** Car 1 (a) is at x = 20+10k and car 2 (b) at x = 30+10k. Result: compliant.
- **fails.** Car 3 is added between them at x = 25+10k. Result: violated.
- **blind.** The holds scene, with `rel.ahead_behind_in_lane` and `rel.occupies` masked, so the order in the lane is unknown. Result: unknown.

## Why I finished
The gate returned OK.
