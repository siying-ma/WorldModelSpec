# NRS_484B_270_2b_o3 — task result

**Final verdict: OK** (5 witnesses, 12 names, composes nothing)

## Gate runs
1. Skeletons unchanged → `UNUSED_CLAIM` (not counted: files identical to the skeletons).
2. Rule and witnesses written → `OK`.

## How the rule is written
- Class of s: `ru_aggregate s "DEF-NRS-484A-130::motor_vehicle"`.
- Applicability: some road user b ≠ s that is in one of the three aggregates for bicycle, electric bicycle and electric scooter;
  `not drv_motion_at_rest b` (p.halt_speed_tolerance); `rel_same_direction s b`
  (p.following_heading_tolerance); `since (drv_interaction_wholly_behind b s)
  (drv_interaction_passes_from_behind s b)` (heading_tolerance = p.following_heading_tolerance);
  and some lane L (`existsRegion "lane"`) with `rel_occupies b L` and
  `st_lane_adjacency L count = 1`.
- Obligation: for every b and L picked out by the same selection as the applicability (rule 3c):
  `rel_surface_gap s b < kin_speed b × p.overtaking_reentry_headway` implies
  `not (drv_position_enters_region s L or drv_interaction_in_path_ahead b s)`.

## Choices the node left open
- The literal "one" (count) is written as `.lit (Units.ratio 1 1) .count`, because Units has no
  count constructor. The gate accepted it.
- `rel_surface_gap` is read without a component (the distance between the nearest points), as the
  operationalization states.
- `in_path_ahead` is called with args (b, s): s lies in the rider's path ahead. This follows the
  record's justification.
- I added no narrowings. The B10 reading is the record's own narrowing.

## Witnesses
The time step is 0.5 s, the car goes 15 m/s and the cyclist 6 m/s, so the bound is 6 m/s × 2 s = 12 m.
- **forbid:** the car overtakes in the opposing lane and returns into the cyclist's lane with a 5 m gap → violated.
- **permit:** the same overtaking, returning with a 20 m gap → compliant.
- **idle:** s follows a motor vehicle and no rider is present → not applicable.
- **blind:** the forbid trace with the surface gap, the extents and the longitudinal overlap masked → unknown.
- **branch_1:** a wide single lane; the car passes inside it and cuts into the cyclist's path ahead with a 4 m gap, never entering another lane → violated.

## Why I finished
The gate returned `OK` on the first counted run. I have no doubts open about how the record maps the spans.
