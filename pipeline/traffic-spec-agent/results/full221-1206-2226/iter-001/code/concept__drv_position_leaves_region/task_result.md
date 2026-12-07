# drv.position.leaves_region — task result

**Final verdict: OK** (gate run 1 of 6).

## Body
`.rises (.not (.atom "rel_occupies" [aS, aR] []))` — the contract's own reading: "a rise of the
absence of that occupancy". True only at the observation where the footprint stops overlapping the
region. False where the car stays outside or overlaps the region. Unknown where the occupancy here or
at the previous observation is unobserved.

## Gate runs
1. OK — 3 witnesses, 1 name, reads 1 atom. Nothing changed after it.

## Witnesses
Region 100 is an intersection rectangle, x ∈ [0, 20] m, y ∈ [-5, 5] m. Car 1 is 4 m × 2 m and heads
east. There are two observations, at 0 ms and 1000 ms, and the window is [1000, 1000]. Occupancy is
derived from geometry and never supplied.
- holds: the car is at x=10 (inside), then at x=40 (wholly outside) → compliant.
- fails: the car is at x=8, then x=12, inside at both → violated.
- blind: the first observation records only the car's position, so its occupancy is unobserved
  there. `rel.occupies` is also masked in the manifest → unknown.

## Choices left open
None. The contract states the reading exactly, so there are no narrowings.

## Why I finished
The gate returned OK on the first run.
