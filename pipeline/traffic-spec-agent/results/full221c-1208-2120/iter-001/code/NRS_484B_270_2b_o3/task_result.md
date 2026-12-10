# NRS_484B_270_2b_o3 — task result

**Final verdict: OK** (gate run 1 of 6: `OK — 7 witnesses, 12 names, composes nothing`).

## Gate runs
1. `OK`: the first and only run, on the rule and witnesses as first written.

## The rule
- Class of s: `ru_aggregate s "DEF-NRS-484A-130::motor_vehicle"`.
- Applicability: `existsUser b` (`overtakenRider`); obligation: `forallUser b (overtakenRider → safelyClear)`.
  The whole selection of b is repeated in the obligation, so both formulas refer to the same rider.
- `overtakenRider` = b ≠ s ∧ one of the three rider aggregates (g2) ∧ ¬`drv_motion_at_rest` b ∧
  `rel_same_direction` b s (g3) ∧ b is on the only lane for its direction (g8) ∧
  `since(¬ wholly_behind(s,b), passes_alongside(s,b))` (g1, with the history bound the record gives) ∧
  the event (g11): s enters a lane that b's footprint overlaps (`drv_position_enters_region`), or
  `rises(in_path_ahead(b, s))`.
- `safelyClear` (g12 operationalization) = `wholly_behind(b, s)` ∧ `rel_surface_gap(s,b)` (distance) ≥
  `kin_speed(b) × p.overtaking_reentry_headway`.

## Choices the node left open
- **g8, "count of lanes in its direction is one".** The node declares no literal, so I could not
  compare `st_lane_adjacency` count with 1 without a bare literal. I wrote it instead as: for every lane l2,
  b's lane l has neither a left nor a right neighbour of the same direction
  (`st_lane_adjacency l left/right l2`, both negated). Core decides these relations false at
  ordinal 1 (left) and at ordinal = count (right), so a lane recorded as ordinal 1 of 1 reads as the
  only lane, and a recorded neighbour makes the condition false. I declared no narrowing, because g8
  is a condition span. I recorded this as a doubt in `node_report.json`.
- **Surface gap**: I read it as the distance, with no component selector, because the record says "the
  surface gap between them".
- **The permit witness's gap**: the narrative gives 8 m. With the reading's 2 s headway at b's 5 m/s,
  the bound is 10 m, so a gap of 8 m would be a violation. The witness keeps the pass as narrated but
  delays the re-entry until the gap is ≈16.6 m.
- **Extra witnesses**:
  - `branch_1` (violated) exercises the path-ahead limb of g11 and the gap bound on its own: s
    passes inside one wide lane, b is wholly behind s, and the gap is 6.5 m.
  - `branch_2` and `branch_3` (violated) cover the electric-bicycle and electric-scooter
    aggregates.

## Why I finished
The gate returned OK on the first run. The rule uses every claimed name and no literal, and all
seven witnesses produce their expected verdicts. One doubt remains on how g8 is written; it is
recorded in `node_report.json`.
