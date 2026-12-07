# NRS_484B_220_2 — task result

**Final verdict: OK** (gate run 1 of 6).

## Gate runs
1. `OK` — 4 witnesses, 4 names, composes nothing. Nothing changed after it.

## The rule
- Class of `s` (i1): `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- Applicability (i2): `existsRegion roundabout r (rel_occupies s r)`. `st.roundabout` is written as the quantifier's kind.
- Obligation (i3): `forallRegion roundabout r (rel_occupies s r → ¬ drv_motion_circulates_clockwise_about(s, r; p.halt_speed_tolerance))`. The obligation repeats the applicability's full selection of the region (rule 3c) and applies the duty to every roundabout the subject occupies, as the record says ("for every such roundabout r").

## Choices left open
None beyond the record. No narrowings were declared. The two narrowings on i3 are the record's own and are not restated.

## Witnesses
The roundabout is the square (-30,-30)–(30,30) m, with its reference point at the origin. The car runs along x = 20 m at 5 m/s.
- **forbid:** the car heads south, so it moves clockwise. The cross product is −100, well beyond the 0.1 m/s tolerance.
- **permit:** the car heads north, so it moves counter-clockwise.
- **idle:** the car is on a straight roadway and there is no roundabout in the scene.
- **blind:** same as forbid, with `kin.velocity` masked.

## Why I finished
The gate returned OK on the first run, and no doubts remain about how the record maps the spans.
