# drv.lane.entering_adjacent_lane — task result

## Final verdict: OK

(3 witnesses, 6 names, reads 6 atoms)

## Gate runs

1. **VACUOUS** — the leaf `rel_occupies(x, i)` inside the quantifier over the scene's intersections
   did no work, because no scene contained an intersection. Change: every trace now contains one
   intersection (region 200, x ∈ [50, 70] m, y ∈ [0, 8] m), beyond the lanes' east end, which x
   never overlaps. Every narrative still holds ("x overlaps no intersection"). The holds
   narrative says "no intersection"; the scene meets that in the sense the contract uses (x
   overlaps none), but it now has one intersection away from x.
2. **OK**.

## Body

`st_lane(l) ∧ st_lane(m) ∧ (st_lane_adjacency(l,left,m) ∨ st_lane_adjacency(l,right,m)) ∧
rises(rel_occupies(x,m)) ∧ rel_occupies(x,l) ∧ ¬∃ i:intersection. rel_occupies(x,i) ∧
d·|d| > c·|c|·(h·h)(e·e)`

- d = heading·direction, with both read normalised. Each read vector is the unit vector times a
  factor ≥ 1, so d = cos·f·g, and (h·h)(e·e) = f²g².
- t ↦ t·|t| is strictly increasing, so the comparison is exactly cos > along_cosine for either sign
  of the parameter. It uses no square root, no division and no case split. A cosine equal to the
  bound reads false, as the contract says.
- st.intersection is read as the kind of the region quantifier. The evaluator conjoins kind
  membership with the body, so a region whose kind the source cannot tell makes the quantifier
  unknown. The gate accepted this as using the claim.

## Choices the record left open

- How to write "cosine exceeds along_cosine" without a square root: the monotone t·|t| form
  above. This is an exact equivalent, not a narrowing.
- `rises` is false at the trace's first observation. That follows from the contract's own "did
  not overlap m at the observation before", so the witnesses are judged at t = 50 ms
  (`window := some (50, 50)`).
- No narrowings are declared.

## Witnesses

- Lanes 100 (l) and 101 (m), both pointing east; 101 is 100's left neighbour. Track 1 has
  half-extent 2×1×1 m and heads east at 10 m/s. along_cosine = 0.9. Observations are at 0 and
  50 ms.
- **holds:** x is at y = 2 m (in 100 only), then at y = 3.5 m (in 100 and 101). The body is true at
  50 ms.
- **fails:** x is at y = 3.5 m at both observations, so the overlap with 101 did not rise. The
  body is false at 50 ms.
- **blind:** the holds motion, with the lanes recorded with directions only (no neighbour,
  ordinal, count or successor list) and st.lane_adjacency masked. The body is unknown at 50 ms.

## Why I finished

The gate returned OK on run 2 of 6.
