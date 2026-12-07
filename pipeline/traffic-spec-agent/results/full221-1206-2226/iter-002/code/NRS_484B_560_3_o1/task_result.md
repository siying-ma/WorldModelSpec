# NRS_484B_560_3_o1 — task result

## Final verdict: OK

## Gate runs
1. **OK** — 7 witnesses, 13 names, composes nothing. Gate note (reported, not judged): 5 witnesses
   are not decided when the run's own library stands in for the rule-set members (the witnesses
   use their own `setMembers`, as required). Nothing changed after this run.

## How the rule is written
- Class (y4): `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- Applicability (y2, y3): `.requiredBy .halt "s"` ∧ ∃ region r of kind `railway_crossing` with
  `st_railway_crossing_kind r railroad`, and (`rel_occupies s r` ∨ ∃ region l of kind
  `travel_region` with `rel_occupies s l`, `prim_region_offset_along s r l > 0` and
  `st_region_geometry_distance s r ≤ p.crossing_queue_reach`).
- Obligation (y5, y6): ∀ lane l, `rel_occupies s l` → (dot product of the normalised
  `st_lane_direction l` and `kin_heading s` components ≥ `p.following_heading_tolerance` ∧
  `st_lane_adjacency l ordinal = st_lane_adjacency l count`), or ∃ road user u ≠ s with
  `drv_interaction_abreast s u [p.following_heading_tolerance, p.adjacent_line_lateral_gap]` and
  `rel_bearing s u right` (lateral component of the bearing below zero).

## Choices the node left open
- None that narrows a span; `narrowings` is empty. "Lateral component below zero" is written with
  the Boolean `rel_bearing … "right"` selector, which Core defines as exactly that.
- The witnesses' `requiredBy .halt` member is a small rule in the witness file: a road user must
  halt where a railway signal's lights flash.
- I added the witness `branch_3` (violated): the car is at rest on the crossing itself. It
  exercises the `rel_occupies s r` branch of y3, where the approach branch is false because the
  offset is zero.

## Why I finished
The gate returned OK on the first run. I have no open doubt about how the node maps its spans, so
I wrote no `node_report.json`.
