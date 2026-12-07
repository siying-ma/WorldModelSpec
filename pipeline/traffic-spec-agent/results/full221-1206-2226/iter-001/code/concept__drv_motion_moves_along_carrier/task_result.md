# drv.motion.moves_along_carrier — task result

**Final verdict: OK** (gate run 1 of 6: "3 witnesses, 3 names, reads 3 atom(s)").

## Body
```
kin_speed(u) > speed_tolerance
∧ |kin_velocity(u).x · st_lane_direction(c).x + kin_velocity(u).y · st_lane_direction(c).y|
    ≥ alignment_tolerance · kin_speed(u)
```
- "its speed exceeding speed_tolerance": a strict `gt`.
- "the absolute value of the component of its velocity along that direction is at least
  alignment_tolerance times its speed": `abs` of the dot product with the direction, `ge` the
  product. The evaluator reads the direction normalised (`Geom.unit`). The comparison is written as
  a product, so nothing is divided by a measured value.
- "in either sense": the absolute value.
- "unknown where … c carries no direction": an absent or zero direction reads unknown.
- Kleene `and`: false where u is at rest within the tolerance, unknown where a read atom is
  missing and nothing else settles the result.

## Gate runs
1. OK. This was the first run, with the body and witnesses written as described here.

## Choices the record left open
None beyond the contract's own words, so I declared no narrowings. Witness figures:
speed_tolerance is 0.1 m/s and alignment_tolerance is 0.9. Lane 100 is a 100 × 4 m rectangle with
its direction set to east. The pedestrian walks at 1.5 m/s: west in `holds`, north in `fails`. In
`blind` the `holds` trace is masked for st.lane_direction.

## Why I finished
The gate returned OK on the first run.
