# NRS_484B_777_1_o1: result

**Final verdict: OK** (gate run 1 of 6)

## Gate runs
1. `OK`: 18 witnesses, 21 names, composes nothing, 1 coder narrowing. Nothing changed after this run.

## How the rule is written
- **Class of s:** `ru_aggregate` of s for the bicycle, electric bicycle or electric scooter aggregate (one disjunct each).
- **Applicability:** the rider is not at rest (`drv_motion_at_rest`, p.halt_speed_tolerance), and its footprint is on some `roadway` r (`rel_occupies`).
- **Duty (u10, u11):** there is some `road_edge` e with `prim_region_lateral_offset s e <= 0` (the edge lies to the rider's right) and |offset| <= p.bicycle_right_edge_offset.
  - Requiring "some right edge within the bound" is the same as requiring "the nearest right edge within the bound".
- **Exception (a) (u4, u5, u6), in the obligation beside the duty:** two parts must both hold.
  - **Lawful speed:** take every travel region the rider occupies, and every maximum `speed_limit_sign` that governs it and is in effect there. The rider's speed is at most that sign's value. A sign is out of effect on a region where a `speed_limit_beacon` governing that region is observed not flashing.
  - **Commensurate with nearby traffic:** some road user t other than s is nearby traffic: traffic aggregate, `rel_same_direction` (p.following_heading_tolerance), and `rel_surface_gap` <= p.nearby_traffic_reach. For every such t, the rider's speed is at least t's speed minus p.commensurate_speed_margin.
- **Exception (b) (u7):** `intent int.left_turn` of s at a roadway r that s occupies. This repeats the applicability's selection of r.
- **Exception (c) (u9 through v2 and v3):** any one of three conditions.
  - **A road user impedes:** a vehicle, bicycle or pedestrian u other than s, where `rel_bearing` gives:
    - lateral component < 0 (u is to the right);
    - lateral component greater than the offset of every right road edge (u is nearer than the edge);
    - longitudinal component between 0 and p.right_side_access_reach.
  - **An obstruction impedes:** an `obstruction` o with:
    - lateral offset < 0;
    - offset greater than that of every right road edge;
    - `st_region_geometry_distance` <= p.right_side_access_reach.
  - **The lane is too narrow:** a `lane` the rider occupies has `st_lane_width` < p.shared_lane_width.

## Choices the node left open
- **u9 (declared as a narrowing):** I read "abreast of or ahead of" a road user as rel.bearing's longitudinal component >= 0. That is, the other road user's reference point is not behind the rider's.
- **u4:** the beacon is tied to the sign through the region both govern, because the vocabulary has no device-to-device relation. This is an exception span, so it cannot be narrowed; it is recorded as a doubt instead.

## Witnesses
The four planned witnesses (forbid, permit, idle, blind) and the four planned branches (branch_1 to branch_4) are all included. I added ten more so that every condition in the formula changes the verdict of at least one witness:

| Witness | Expected | What it shows |
|---|---|---|
| branch_5 | violated | Speeds above a maximum sign whose beacon is flashing |
| branch_6 | compliant | As branch_5, but the beacon is dark |
| branch_7 | violated | A same-direction car much faster than the bicycle |
| branch_8 | compliant | Debris ahead and to the right |
| branch_9 | violated | As forbid, with an electric bicycle |
| branch_10 | violated | As forbid, with an electric scooter |
| branch_11 | compliant | A pedestrian standing ahead and to the right |
| branch_12 | compliant | Another cyclist standing ahead and to the right |
| branch_13 | violated | Road users and obstructions that each fail exactly one condition of exception (c), plus a same-direction car beyond nearby reach |
| branch_14 | violated | The bicycle rides near the *left* edge |

In branch_4 the parked car faces west. Otherwise it would count as nearby traffic under exception (a) (see the doubts).

## Doubts (in node_report.json)
- **u6:** parked same-direction vehicles count as nearby traffic, and their zero speed makes exception (a) hold trivially.
- **u4:** the beacon-to-sign tie goes through the region both govern.
- **u9:** obstructions behind the rider within reach count, as the convention states; and "abreast" compares reference points.

## Why I finished
The gate returned OK on the first run. The doubts above don't stop the rule from being written as the node maps it, so I recorded them for review rather than treating the node as wrong.
