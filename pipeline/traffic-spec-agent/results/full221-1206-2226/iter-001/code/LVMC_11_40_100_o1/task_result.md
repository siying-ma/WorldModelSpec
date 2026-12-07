# LVMC_11_40_100_o1 — task result

**Final verdict: OK** (9 witnesses, composes nothing)

## Gate runs
1. Skeletons unchanged → `UNUSED_CLAIM` (all claims unused; not counted against the budget).
2. Rule and witnesses written → `OK`.

## How the rule is written
- Class of `s`: disjunction of `ru_aggregate` over the three admitted ids
  (`DEF-NRS-484A-025::bicycle`, `DEF-LVMC-11-02-082::electric_bicycle`, `DEF-LVMC-11-02-083::electric_scooter`).
- Applicability: `existsRegion "roadway" r (rel_occupies s r)` ∧ ¬`drv_motion_at_rest(s; p.halt_speed_tolerance)`.
- Obligation: `existsUser o (drv_interaction_passes_alongside(s, o; p.following_heading_tolerance, p.halt_speed_tolerance))`
  ∨ `existsRegion "road_edge" e (-p.bicycle_right_edge_offset ≤ prim_region_lateral_offset(s, e) ≤ 0)`.

## Choices the node left open
- None that narrow a span. The relief clause quantifies over every road user `o` without a
  `same` exclusion: `passes_alongside(s, s)` cannot hold (a road user's speed never exceeds its
  own by more than the tolerance), so the record's "another road user" is met as written.
- No narrowings added; the record's own (agency, right edge, as practicable) are not restated.

## Witnesses
Roadway y 0..10 m, right road-edge strip y -0.2..0, sidewalk y -3..-0.2; riders head east at 2 m/s.
- forbid: bicycle at y = 5 (offset -5) → violated.
- permit: bicycle at y = 0.6 (offset -0.6) → compliant.
- idle: electric scooter on the sidewalk → not applicable.
- blind: bicycle at y = 4, no road-edge region built, `st.road_edge` masked → unknown.
- branch_1: bicycle at y = 3 passing a standing car (abreast, same heading, faster) → compliant.
- branch_2: bicycle at rest mid-roadway → not applicable (exercises `drv.motion.at_rest`).
- branch_3 / branch_4: electric bicycle / electric scooter mid-roadway → violated (exercise the other two aggregates).
- branch_5: bicycle heading west at y = 0.6, so the edge is on its left (offset +0.6) → violated (exercises the `≤ 0` bound).

## Why I finished
The gate returned `OK` on the first counted run, and no doubt about the node's mapping is still open.
