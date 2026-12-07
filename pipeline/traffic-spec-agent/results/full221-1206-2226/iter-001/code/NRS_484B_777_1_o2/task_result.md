# NRS_484B_777_1_o2 — task result

**Final verdict: OK** (gate run 1 of 6: `OK — 17 witnesses, 23 names, composes nothing`).

## Gate runs
1. `OK`. Nothing changed afterwards.

## How the rule is written
- Class (u1): the bicycle, electric_bicycle and electric_scooter aggregates joined with `or`; "operating" is `¬drv_motion_at_rest(s)`.
- Applicability (u2, u14–u16): s occupies some roadway r; and some road user v of the vehicle aggregate, v ≠ s, with `drv_interaction_passes_alongside(s, v)` and (`drv_motion_standing(v)` or (`¬drv_motion_at_rest(v)` and `rel_same_direction(s, v)`)).
- Obligation (surrogate, u12/u13): for every such v, `rel_surface_gap(s, v)` (the distance) ≥ `p.bicycle_passing_clearance`. Each `meets_duty` exception is a disjunct beside it:
  - (a) u4–u6: lawful speed (for every travel region s occupies and every speed-limit sign that governs it, is not of kind `minimum`, and is in effect because every speed-limit beacon governing that region is flashing, s's speed ≤ the sign's value) **and** commensurate (some traffic road user t ≠ s travels the same way within `p.nearby_traffic_reach`, and for every such t, s's speed ≥ t's speed − `p.commensurate_speed_margin`).
  - (b) u7: `int.left_turn` is declared for s at a roadway s occupies. This repeats the u2 selection.
  - (c) u9/v2/v3: one of three conditions:
    - an obstruction whose lateral offset is to s's right and closer to s than a right road edge, within `p.right_side_access_reach` of s's body;
    - a road user of the vehicle, bicycle or pedestrian aggregate that is to s's right (`rel_bearing` "right"), closer than a right road edge, with a longitudinal bearing between 0 and `p.right_side_access_reach`;
    - a lane s occupies whose width is below `p.shared_lane_width`.

## Choices the node left open
- "Nearer than the right road edge": I read this as "there is a road edge whose lateral offset from s is negative (on s's right), and the object's lateral offset is greater than that edge's".
- "Maximum" speed-limit sign: I read this as any sign whose kind is not `minimum`, so `maximum`, `structure_maximum` and `zone` all count.
- When a sign is in effect: I read "in effect by the beacon reading" as "every speed-limit beacon governing the same region is flashing". A sign with no beacon on its region is always in effect.
- "Abreast of or ahead of" for a road user: its longitudinal bearing (from its reference point) is ≥ 0 and ≤ `p.right_side_access_reach`.
- "Abreast of or ahead of" for an obstruction: I could not write this with the claimed atoms. Only the distance from s's body to the obstruction (≤ reach) and its lateral offset are written. I raised this as a doubt in `node_report.json`.
- No narrowings declared.

## Witnesses
The node's six planned witnesses: forbid, permit, idle, blind, branch_1 (a slower car moving the rider's way) and branch_2 (narrow lane).

I added eleven branch witnesses:
- branch_3 / 4 / 5 (compliant): a pedestrian / a bicycle / a stopped motorcycle on the rider's right, inside the edge, within reach.
- branch_6 (violated): pedestrians on the right, one behind the rider and one beyond reach.
- branch_7 (compliant): debris on the right.
- branch_8 (compliant): lawful and commensurate speed.
- branch_9 (violated): the posted maximum is in effect and the rider is over it.
- branch_10 (compliant): the same sign, but the beacon is dark.
- branch_11 (compliant): left turn declared.
- branch_12 / 13 (violated): an electric-scooter rider / an electric-bicycle rider.

In forbid, the parked car stands beyond the right road edge. That is why the car itself does not count as an impediment under (c).

## Why I finished
The gate returned OK. One doubt remains, about how u9 is written for obstructions. It is recorded in `node_report.json`.
