# LVMC_11_30_030 — task result

**Final verdict: OK** (6 witnesses, 8 names, composes nothing)

## Gate runs
0. (uncounted, files identical to skeletons) UNUSED_CLAIM — run by mistake before editing.
1. BUILD_FAIL — `Term.measure` was given a third (params) argument. Removed it.
2. OK.

## How the rule is written
- Class of s: `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- Selection of w (shared by applicability and obligation, re-bound whole in the obligation):
  w ≠ s, `ru_aggregate w "DEF-NRS-484A-320::vehicle"`, `rel_same_direction s w` (p.following_heading_tolerance),
  `.since .tt (drv_interaction_wholly_behind s w)` (no window), `drv_motion_at_rest w` (p.halt_speed_tolerance),
  and `existsRegion "crosswalk" c` with `st_region_geometry_distance w c ≤ p.stop_point_tolerance` and some p ≠ s, w,
  `ru_aggregate p "DEF-NRS-484A-165::pedestrian"`, `rel_occupies p c`.
- Applicability: `existsUser w selection`.
- Obligation: `forallUser w (selection → ¬ drv_interaction_passes_from_behind s w (p.following_heading_tolerance))`.
- Anchoring: w ↔ s by rel_same_direction / wholly_behind; c ↔ w by the ground distance; p ↔ c by rel_occupies.

## Choices left open
None beyond the record's own narrowings; `narrowings` is empty. The crosswalk quantifier is over kind
`crosswalk` without the `marked` attribute, since the span covers marked and unmarked crosswalks alike.

## Witnesses
Two-lane eastbound roadway, crosswalk x ∈ [20, 24]; w at rest 2 m short of it; pedestrian on it.
forbid: s passes in the adjacent lane (wholly behind → abreast → wholly ahead). permit: s halts behind w
in the same lane. idle: s alone. blind: forbid with st.region_geometry masked. branch_1: no pedestrian.
branch_2: s westbound in lane 2, which ends up wholly behind w with headings opposed.

## Why I finished
The gate returned OK.
