# drv.position.enters_region — task result

**Final verdict: OK**

## Body
`rises (atom "rel_occupies" [s, r] [])`: the occupancy of region `r` by road user `s` holds at this
observation and did not hold at the one before. The contract itself says to read it as a rise of
that occupancy. `rises` passes unknowns through, so where the occupancy here or at the observation
before is unobserved, the result is unknown.

## Witnesses
- Intersection 100 is the rectangle x∈[0,20], y∈[-10,10]. Car 1 is 4 m × 2 m and drives east
  along y=0. Occupancy is computed from the footprint. There are three observations, 1 s apart.
- **holds** (compliant): x = -10, 3, 15. Judged at t=1000 ms, where the car is outside before and
  inside here.
- **fails** (violated): x = 5, 10, 15, inside the whole time. Judged at t=2000 ms.
- **blind** (unknown): the holds trace with `rel.occupies` masked. Judged at t=1000 ms.

## Gate runs
1. OK (3 witnesses, reads 1 atom). No changes after it.

## Choices left open
None. The contract names the rise of `rel.occupies` directly, so no narrowings were declared. The
only free choice was each witness's window: a single judged observation, so the first observation,
which has no observation before it, is never judged.

## Why I finished
The gate returned OK on the first run.
