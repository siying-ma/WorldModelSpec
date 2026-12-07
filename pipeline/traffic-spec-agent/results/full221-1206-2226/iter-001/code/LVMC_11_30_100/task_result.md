# LVMC_11_30_100 — task result

**Final verdict: OK** (gate run 1 of 6: `OK — 6 witnesses, 12 names, composes nothing`).

## Gate runs
1. `OK` — first write of the rule and the six witnesses; nothing changed after it.

## How the rule is written
- Class (g2): `ru_aggregate s "DEF-NRS-484A-165::pedestrian"`.
- Applicability: `asm.within_city_limits` (g4) ∧ (∃ lane c ∨ ∃ shoulder c) such that
  `rel_occupies s c` ∧ `drv_motion_moves_along_carrier s c` (g3) ∧ for every highway h with
  `st_on_way c h`, every sidewalk w with `st_on_way w h` has
  `st_region_geometry_distance s w > p.sidewalk_reach` (g1).
- Obligation: (∀ lane c, ∀ shoulder c: `rel_occupies s c → drv_motion_moves_against_carrier s c`) (g7)
  ∨ ∃ impassable_section z with `prim_region_lateral_offset s z > 0` ∧
  `st_region_geometry_distance s z ≤ p.walkway_practicability_reach` (g5).
- Both concepts take `p.halt_speed_tolerance` and `p.pedestrian_along_way_tolerance`.

## Choices the node left open
- I placed the "no sidewalk" test (g1) inside the carrier quantifier, because the way h is the way of
  the carrier c that s walks on. That is the structure the record's applicability text describes.
- I added no narrowings of my own. The record's two reading narrowings (g7, g5) already cover the
  reading, so I did not restate them.

## Witnesses
The scene is a two-way, two-lane roadway on way h, with a directed shoulder on each side. Pedestrian
s walks at 1 m/s.
- **forbid** (violated): s is in the eastbound lane, walking east.
- **permit** (compliant): s is on the south shoulder, walking west, against the shoulder's direction.
- **idle** (not applicable): a sidewalk on h is about 4 m from s.
- **blind** (unknown): `st.lane_direction` is masked.
- **branch_1** (compliant): an impassable section is about 7.5 m to the north, on s's left.
- **branch_2** (not applicable): the trace declares the scene outside city limits.

## Why I finished
The gate returned `OK` on the first run. I have no open doubt about how the record maps the spans,
so I did not write `node_report.json`.
