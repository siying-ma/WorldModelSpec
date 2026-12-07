# drv.interaction.in_path_ahead — task result

## Final verdict: OK

## Gate runs
1. Skeleton, unchanged: `UNUSED_CLAIM` (kin_extent, rel_bearing). Not counted, because the files matched the skeletons. Then I wrote the body and the witnesses.
2. `OK`: 3 witnesses, 2 names, reads 2 atoms.

## Body
`rel_bearing a b "x" > 0  ∧  |rel_bearing a b "y"| ≤ 0.5 · (kin_extent a "width" + kin_extent b "width")`

- The bearing is stored in a's frame as (long, lat), so component `x` is the longitudinal component and `y` the lateral one (`Semantics.evalMeasure` reads it through `comp`).
- `kin_extent … "width"` already returns the full width (twice the stored half-width), so the 0.5 literal (`Units.ratio 1 2`, `.ratio`) halves the sum, as the contract says.
- Zero is written as `.lit Q.zero .metre`.

## Choices the record left open
None that needed a narrowing. The contract fixes both comparisons and how strict each is ("positive" → `gt`, "at most" → `le`), as well as the components and the widths. `narrowings` is empty.

## Witnesses
Two eastbound lanes (10 and 11, each 4 m wide). Both vehicles have half-extent (2 m, 1 m, 75 cm), so the half sum of the widths is 2 m. Each trace has 3 instants, 1 s apart. No relation is supplied, so Core computes the bearing from position and heading.
- `holds`: a drives along lane 10's axis at 5 m/s; b stands 30 m ahead on the same axis. Bearing (30−5k, 0). Result: compliant.
- `fails`: both drive at 10 m/s, with b in lane 11 (y = 4) 1 m ahead. Bearing (1, 4): the longitudinal component is near zero but positive, so only the lateral bound decides it. Result: violated.
- `blind`: the `holds` scene with `rel.bearing` and `kin.position` masked. Result: unknown.

## Why I finished
The gate returned `OK` on the second run.
