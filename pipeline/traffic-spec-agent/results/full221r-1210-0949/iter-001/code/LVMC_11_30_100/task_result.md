# LVMC_11_30_100 — task result

**Final verdict: OK** (13 witnesses; the rule composes no other rule)

## Gate runs
1. `OK` on the first run, with all 13 witnesses. No changes were needed after it.

## How the rule is written
- **Class (p2):** `ru_aggregate s "DEF-NRS-484A-165::pedestrian"`.
- **p4:** `asm "asm.within_city_limits"`.
- **p3 (walking along a street):** a `highway` region h, and a `travel_region` carrier c that s occupies (`rel_occupies`) and that lies on h (`st_on_way c h`). The carrier is either:
  - a lane (`existsRegion lane cl (same cl c)`), or
  - a roadway or shoulder, but only where s occupies no lane (this is the `st.lane_direction` guard).

  s must also be moving along c (`drv_motion_moves_along_carrier s c [halt_speed_tolerance, pedestrian_along_way_tolerance]`).
- **p1 (no sidewalk):** no `sidewalk` region w lies on h (`st_on_way w h`) with `st_region_geometry_distance s w ≤ p.sidewalk_reach`.
- **p5 (when practicable):** no `impassable_section` i lies on h with `prim_region_lateral_offset s i > 0` and `st_region_geometry_distance s i ≤ p.obstruction_reach`.
- **p6 (the duty):** for every highway h and every travel region c chosen by the same carrier selection as the applicability (occupied, on h, lane-first carrier, moving along it), s moves against c's designated direction (`drv_motion_moves_against_carrier`).

## Choices the node left open
- **Region kinds:** I tested c's kind by binding c to a `same` region under quantifiers of kind lane, roadway or shoulder, inside an outer `travel_region` quantifier. This uses all the kind atoms the node claims, and anchors each variable to s through `rel_occupies` and `same`.
- **Highway conditions not repeated in the obligation:** the obligation repeats the carrier's whole selection, but not the highway-level conditions (no sidewalk, practicable). The applicability already decides those, and in a scene with one highway a repeated copy could never change a verdict.
- **Narrowings:** I declared none. The node's own narrowings (reading "facing traffic" through the carrier's direction, and reading practicability only through an impassable section) are carried as written.

## Witnesses
The four planned witnesses plus planned `branch_1`, and extra branches 2–9 so that every leaf changes a decided verdict:
- **branch_2** (violated): impassable section on s's right.
- **branch_3** (violated): impassable section on the left but out of reach.
- **branch_4** (violated): a sidewalk out of reach.
- **branch_5** (violated): a sidewalk in reach but on another highway.
- **branch_6** (violated): an impassable section on the left, in reach, but on another highway.
- **branch_7** (violated): s on a shoulder (no lane occupied), walking with the shoulder's direction.
- **branch_8** (compliant): a roadway written without lanes, s walking against its direction.
- **branch_9** (not applicable): s crossing the lane.

## Why I finished
The gate returned `OK`.
