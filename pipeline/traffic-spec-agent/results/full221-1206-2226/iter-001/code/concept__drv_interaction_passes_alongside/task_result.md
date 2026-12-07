# drv.interaction.passes_alongside — task result

**Final verdict: OK** (3 witnesses, 3 names, reads 3 atoms)

## Gate runs
1. OK — first run; nothing changed afterwards.

## Body
`rel_longitudinal_overlap(a, b) > 0 ∧ rel_same_direction(a, b; heading_tolerance) ∧ kin_speed(a) > kin_speed(b) + speed_tolerance`

- "above zero" is written as a strict `gt` against a zero literal (metres).
- "exceeds b's speed by more than speed_tolerance" is written as a strict `gt` against `speed(b) + speed_tolerance`.
- Because the body is a three-valued conjunction, it is false where any conjunct is false and unknown where a conjunct is unobserved and none is false. This matches the contract.

## Choices the record left open
None. The contract fixes both comparisons as strict and names every atom, so I declared no narrowing.

## Witnesses
- Instance: heading_tolerance = 9/10 (a cosine); speed_tolerance = 10 cm/s.
- **holds:** car b stands at rest (heading east, half-length 2 m). Motorcycle a is 3 m to its left, heading east at 1 m/s. a's centre is at x = −1, 0, 1, so the overlap is 2 m at every observation.
- **fails:** both road users move east at 3 m/s side by side with a 2 m overlap. The speed comparison fails.
- **blind:** the same scenes as holds, with kin.heading, rel.same_direction and rel.longitudinal_overlap masked. Both speeds are observed (a is faster), so the result is unknown.
- None of the witnesses supplies a relation. Core computes overlap and alignment from the kinematics.

## Why I finished
The gate returned OK on the first run.
