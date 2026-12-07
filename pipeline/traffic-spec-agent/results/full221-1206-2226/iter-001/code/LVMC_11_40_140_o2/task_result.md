# LVMC_11_40_140_o2 — task result

**Final verdict: OK** (6 witnesses, 8 names, composes nothing).

## Rule
- Class of `s`: `ru_aggregate` on bicycle ∨ electric_bicycle ∨ electric_scooter (the three admitted ids).
- Applicability: `asm.in_business_or_residence_district` ∧ ∃ region `d` of kind `driveway_or_alley_entrance`
  with `rel_occupies s d` ∧ ∃ region `w` of kind `sidewalk` with (`rel_occupies s w` ∨
  `st_region_geometry_distance s w ≤ p.stop_point_tolerance`).
- Obligation: ∀ road user `p`: (`ru_aggregate p DEF-NRS-484A-165::pedestrian` ∧
  `prim_closest_approach_within s p [horizon]` ∧ `prim_closest_approach_distance s p [horizon] < p.pedestrian_yield_clearance`)
  → `drv_motion_at_rest s [p.halt_speed_tolerance]`.
- No narrowings of my own; the record's narrowings are not restated.

## Choices the node left open
- "below p.pedestrian_yield_clearance" written as strict `<`.
- The conflict and the rest are judged at the same observation (the record states no window).

## Gate runs
1. WITNESS_FAIL — branch_2 (sidewalk/entrance without boundary, occupancy supplied) is not a trace the
   adapter can produce (every structure needs a boundary where occupancy is observed).
2. WITNESS_FAIL — branch_2 with the bicycle's extent removed: occupancy-observed tracks need a footprint.
3. VACUOUS — the `rel_occupies s w` leaf (sidewalk) did no work: wherever the footprint overlaps the
   sidewalk, the outline distance is 0 ≤ tolerance, so the other disjunct already decides.
4. OK — added `branch_2` (violated): the forbid trace with `st.region_geometry` unobserved in its
   manifest, so the sidewalk condition is met by `rel.occupies` alone (the contract of
   `st.region_geometry` notes occupancy may be observed without geometry).

## Note
In traces where region geometry is observed, the sidewalk `rel.occupies` disjunct adds nothing to the distance
disjunct (distance is zero on overlap); it matters only where geometry is unobserved, which is what branch_2 shows.

## Why I finished
The gate returned OK.
