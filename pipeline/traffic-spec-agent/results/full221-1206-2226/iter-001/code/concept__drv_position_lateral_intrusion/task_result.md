# drv.position.lateral_intrusion — task result

**Final verdict: OK** (gate run 1 of 6).

## Gate runs
1. `OK`: 3 witnesses, 2 names, reads 4 atoms. Nothing was changed after this run.

## Body
`kin_extent u "width" / 2 − |prim_region_lateral_offset u r|`
- `kin_extent u "width"`: the full width, divided by the record's declared literal 2 (`Units.ratio 2 1`, `.ratio`).
- `prim_region_lateral_offset u r`: the signed lateral offset. Its magnitude is taken with `.abs`, and its undefined and unknown cases pass through to the concept's value.

## Choices left open
None. The contract gives the arithmetic exactly, so I declared no narrowing.

## Witnesses
The scenes have two eastbound lanes, each 3.5 m wide: lane 101 is the car's own lane (y 0–3.5 m) and lane 100 is the lane beside it on the left (y 3.5–7 m), which is bound to `r`. The car (track 1) has a half-width of 0.9 m and moves east at 10 m/s, sampled at t = 0, 1 and 2 s. The expected interval is [1 cm, 1 m].
- **holds:** the car is at y = 3 m, so the offset is +0.5 m and the value is 0.4 m.
- **fails:** the car is centred at y = 1.75 m, so the value is −0.85 m.
- **blind:** the same scene as holds, with `kin.extent` masked, so the value is unknown.

## Why I finished
The gate returned `OK` on the first run.
