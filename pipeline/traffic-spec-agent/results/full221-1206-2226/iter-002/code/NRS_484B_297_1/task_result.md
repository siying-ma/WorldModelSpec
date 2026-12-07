# NRS_484B_297_1 — task result

**Final verdict: OK** (10 witnesses, 10 names, composes NRS_484B_297_6_o1, NRS_484B_297_6_o2)

## Gate runs
1. `OK` — first run, on the rule and witnesses as written below. No further changes.

## How the rule is written
- Class of `s`: `ru_aggregate s "DEF-NRS-484A-165::pedestrian"`.
- Applicability (c1, r1): there is a highway `h` and a sidewalk `w` with `st_on_way w h` and
  `st_region_geometry_distance s w ≤ p.sidewalk_reach`, and neither `NRS_484B_297_6_o1` nor
  `NRS_484B_297_6_o2` applies (`.not (.ruleApplies … [("s","s")])` for each, as exceptions).
- Obligation (o1): for every `h`, `w` selected again in full (w on h, within reach), it is not
  the case that [some carrier `c` of kind `lane`, `shoulder` or `bicycle_lane_or_path` with
  `st_on_way c h`, `rel_occupies s c` and `drv_motion_moves_along_carrier s c`
  (p.halt_speed_tolerance, p.pedestrian_along_way_tolerance)] while s occupies no `sidewalk`.

## Choices the node left open
- The three carrier kinds are written as three region quantifiers joined by `or`, each over the
  kind the record names. No other choices, and no narrowings beyond the record's own.

## Witnesses
These are the planned forbid, permit, idle, blind and branch_1–3. I added these:
- `branch_4` (violated): walking along a bicycle lane of h.
- `branch_5` (compliant): walking along the lane at the curb with the footprint also overlapping
  the sidewalk. This exercises the "overlaps no sidewalk" leaf.
- `branch_6` (compliant): walking along a lane of a second highway that has no sidewalk, while a
  sidewalk of h is within reach. This exercises the carrier's `st_on_way c h` leaf.
- `branch_3` uses `window := (3000, 7000)`. That covers the instants after s leaves the sidewalk
  beside the impassable section. s's body is within 0.14 m of that section when it leaves.

## Why I finished
The gate returned OK on the first run. The node maps every span with claimed atoms, so I have no
open doubt.
