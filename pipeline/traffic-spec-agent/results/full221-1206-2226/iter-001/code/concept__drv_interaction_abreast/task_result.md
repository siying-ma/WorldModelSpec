# drv.interaction.abreast — task result

## Final verdict
**OK** (3 witnesses, 3 names, reads 3 atoms).

## Body
```
and (rel_longitudinal_overlap(a, b) > 0)
    (and (rel_same_direction(a, b; heading_tolerance))
         (rel_surface_gap(a, b, "lateral") ≤ lateral_gap))
```
The concept is a state at one observation, so the body uses no time operator. The `and` is three-valued: it is false where any conjunct is false and unknown where a conjunct is unobserved and none is false. This is what the contract asks for.

## Gate runs
1. **WITNESS_FAIL**: the `blind` scene passed `occupies` explicitly. That marked both tracks as occupancy-observed even though they had no extent, so their footprints were undefined and the adapter rejected the trace. I removed the explicit `occupies`. Occupancy now comes from the geometry: unknown for bodies without a footprint. The concept does not read occupancy.
2. **OK**: no changes were needed.

## Choices the record left open
- None needed a narrowing. The contract fixes each choice: "above zero" means strict `gt 0`, "at most" means `le`, a is the subject of the gap's frame (the lateral component), and the alignment uses the atom's own "cosine above tolerance" test with `heading_tolerance`.
- Witness figures (the witness's own):
  - Two bicycles, half-extents 0.9 / 0.3 / 0.6 m, both heading east at 5 m/s, in eastbound lane 10, observed at t = 0, 1, 2 s.
  - Instance values: `heading_tolerance` = 9/10, `lateral_gap` = 1 m.
  - `holds`: b is 1 m to the left of a, so the overlap is 1.8 m and the lateral gap is 0.4 m.
  - `fails`: b is 3 m behind a in the same line, so the overlap is −1.2 m. Headings are aligned and the gap is 0, so only the overlap decides the result.
  - `blind`: the `holds` geometry with no extents and the three atoms masked. The overlap and the gap are unknown and the alignment is true, so the result is unknown.
- No measured relation is supplied: Core computes all three from the kinematics.

## Why I finished
The gate returned OK after two of the six runs.
