# NRS_484B_627_1a — task result

**Final verdict: OK** (8 witnesses, 26 names, composes nothing, 1 coder narrowing).

## Gate runs
1. `WITNESS_FAIL`: the speed limit sign in every two-lane scene listed lane 13 among the regions it governs, and lane 13 exists only in branch_1's scene. Fix: the two-lane scenes use a sign governing [11, 12]. branch_1 uses one governing [11, 12, 13].
2. `OK`.

(Before the first gate run I sent one shell command that was not the gate command. The hook refused it, so it used no gate run.)

## How the rule is written
- **Class (b1, b5):** `ru_aggregate s "DEF-NRS-484A-130::motor_vehicle"`.
- **Applicability**, three parts:
  - **b2:** `s` is not at rest.
  - **b6 with b7:** a lane `l` that `s` occupies has only one lane in its direction. `l` is on a highway `h` that also has a lane `o` running the opposite way (negative dot product of the lane directions), and `o` also has only one lane in its direction. Inside that same lane and highway selection, the width permits (b7): either the lane width minus the vehicle's width is at least `p.free_passage_width`, or a paved shoulder on `h` lies within `p.offroad_refuge_reach` of the body and has a negative lateral offset.
  - **b3 with b4, held for the whole window `p.slow_vehicle_pull_right_time` (`holdsFor .time`):**
    - Some traffic road user `b`, not `s` and not at rest, follows `s`, with `rel_surface_gap b s ≤ speed(b) × p.following_time_headway_dry`.
    - The speed of `s` plus `p.impeding_speed_margin` is below the value of a maximum speed limit sign that governs a travel region `s` occupies and is in effect there.
    - Where no such posted maximum is in effect, `definedWhen` makes the slowness unknown, as the record says.
- **Obligation (b8):** either
  - `s` occupies a paved shoulder whose lateral offset is negative, or
  - a road edge has a negative lateral offset whose size is at most `p.pull_over_edge_offset`.
- **b9:** a residue; not read.

## Choices the node left open
- **b3 — which beacon goes with which sign (declared as a `reading` narrowing):** a limit is in effect when every speed limit beacon governing the same travel region is flashing. If no beacon governs that region, the limit is in effect.
- **b6 — how "count of one" is written:** the node declares no literal `1`, so I could not compare `st_lane_adjacency count` with it. Instead, "one lane in its direction" is written as: no lane is the lane's same-direction neighbour on its left or its right (`st_lane_adjacency` with "left" and "right", over every lane). The atom's contract decides this pair from the recorded neighbour, ordinal and count, so it holds exactly when the count is one. This is the same claimed atom, not a narrowing. The record's "and no other" is covered by the two counts of one.
- **b7 — "on its right":** written with `prim_region_lateral_offset < 0`. The node claims that name, but under b8's operationalization; it is the claimed name that says "right".

## Witnesses
| witness | verdict | scene |
|---|---|---|
| forbid | violated | as planned |
| permit | compliant | the truck straddles the paved shoulder from 3 s on, its reference point 0.4 m inside the edge |
| idle | not applicable | as planned |
| blind | unknown | `rel.surface_gap` and `kin.extent` masked |
| branch_1 | not applicable | two eastbound lanes |
| branch_2 | compliant | no shoulder, a 5.4 m lane (the lane-width limb of b7); the reference point is 1.2 m from the edge (the road-edge limb of b8) |
| branch_3 | compliant | as permit but the road edge is not mapped (the shoulder limb of b8 alone) |
| branch_4 | violated | a flashing beacon on the truck's lane and a dark beacon on the opposite lane (the beacon leaves) |

Every witness is judged at 10–20 s.

## Doubts recorded in node_report.json
- **b8:** the record requires the shoulder's lateral offset to be *negative*. The primitive returns zero when the reference point is inside the shoulder, so a truck that has moved *entirely* onto the shoulder does not count as being at the right side. The permit witness therefore has the truck straddling the shoulder edge.
- **b6:** the count of one is written through the neighbour relation rather than as a count compared with 1.

## Why I finished
The gate returned OK on run 2 of 6. No node defect blocked writing the rule. The two doubts above are left for review in `node_report.json`.
