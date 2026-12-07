# drv.interaction.wholly_behind — task result

## Final verdict
**OK** (3 witnesses, 2 names, reads 2 atoms).

## Gate runs
1. **OK** on the first run. No changes followed.

## Body
`(rel_bearing b a "behind") ∧ (rel_longitudinal_overlap b a < 0 m)`

- "a lies to the rear of b in b's frame" → the Boolean `rel_bearing` with b as subject and a as
  object, using the `behind` selector (longitudinal component < 0).
- "the projections … on b's heading share no length" → the measure `rel_longitudinal_overlap [b, a]`
  (the axis is the subject's heading, here b's) compared `lt` zero.

## Choices the record left open
- The overlap test is strict (`< 0`), following the contract's word "negative". This means an
  overlap of exactly zero (the projections just touching) is not "wholly behind". The contract
  dictates this, so I declared no narrowing.
- The only literal is the zero of the comparison (`Q.zero`, metre). The concept has no parameters.

## Witnesses
- The scene is a sidewalk (region 100). The pedestrian (b, track 2) walks east at 1 m/s. The bicycle
  (a, track 1) also travels east.
- **holds:** the bicycle stays 6 m behind, in line with the pedestrian. The overlap is −4.8 m and the
  bearing is (−6, 0) at every instant.
- **fails:** the bicycle closes at 2 m/s, 1.5 m to the side. The bearing stays to the rear. The
  overlap goes −1.8 → −0.8 → +0.2 m, so the body is false at k = 2, with the overlap leaf deciding.
- **blind:** the same geometry as **holds**, with `rel.bearing`, `kin.heading` and
  `rel.longitudinal_overlap` masked.
- No relations are supplied: Core computes both relations from the kinematics.

## Why I finished
The gate returned OK on the first run. The record was consistent with the Core surface, so there
was no defect to report.
