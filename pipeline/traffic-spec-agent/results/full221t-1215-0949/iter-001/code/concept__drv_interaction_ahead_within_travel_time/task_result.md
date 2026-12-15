# drv.interaction.ahead_within_travel_time — task result

**Final verdict: OK** (3 witnesses, 2 names, reads 2 atoms)

## Gate runs
1. `OK` — first run, after writing the body and the witnesses. No change after.

## Body
`rel_bearing [a, b, "x"] > 0  ∧  rel_bearing [a, b, "x"] ≤ kin_speed [a] · horizon`

- `rel_bearing` with component `"x"` is the longitudinal component of b's offset in a's frame (m)
  (`Semantics.evalMeasure`, `comp`); `"y"` would be the lateral one, which is not read.
- The bound is a product (speed × horizon), with no division by a measurement. Where a's speed is
  zero the bound is 0, so with the strict first conjunct the body is false, as the contract says.
- The Kleene `and` gives unknown where the bearing or a's speed is unobserved and could change
  the answer.

## Choices left open
None. Writing the bearing's longitudinal component as the `"x"` selector of the measured atom is
the contract's own wording, so I declared no narrowing.

## Witnesses
horizon = 4 s. a (track 1) heads east at 10 m/s from x = 0. b (track 2) is at y = 3. Core
computes the bearing from the kinematics, so no relation is supplied.
- holds: b stands at x = 30. Its offsets are 30, 20 and 10 m, all within 40 m. Result: compliant.
- fails: b heads west at 40 m/s from x = 50. Its offsets are 50 m (too far), 0 m (abreast) and
  −50 m (behind). Result: violated.
- blind: the holds trace with `kin.speed` masked. Result: unknown.

## Why I finished
The gate returned OK on the first run.
