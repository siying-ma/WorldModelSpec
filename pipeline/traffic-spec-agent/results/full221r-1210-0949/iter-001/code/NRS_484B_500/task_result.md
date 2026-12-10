# NRS_484B_500 — task result

**Final verdict: OK** (gate run 1 of 6: `OK — 17 witnesses, 26 names, composes nothing`).

## Gate runs
1. `OK`. No changes after it.

## How the rule is written
- Class (g4): `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- Applicability (g2, g1, g5): `ru_subject s` ∧ ∃ travel_region r (`rel_occupies s r` ∧ ∃ zone_sign z
  (`dev_governs z r` ∧ `dev_zone_sign_kind z hazardous_place` ∧ ¬`dev_zone_sign_end z` ∧
  `prim_conditions_hold z s`)).
- Obligation (g3): ¬`drv_motion_at_rest s [p.halt_speed_tolerance]` ∨ one of these halt exceptions
  of DEF-NRS-484A-260:
  - conflict: ∃ user o ≠ s with either (`drv_interaction_in_path_ahead s o` ∧ `rel_surface_gap s o` ≤
    p.queue_standstill_gap) or (`prim_closest_approach_within s o [p.conflict_horizon]` ∧
    `prim_closest_approach_distance s o [p.conflict_horizon]` < p.conflict_clearance);
  - police: ∃ travel_region q that s occupies, governed by a human_direction device with role
    police_officer and indication stop;
  - device: ∃ travel_region c that s occupies, ∃ intersection x where `st_lane_enters c x` and
    ¬`rel_occupies s x`, c governed by a stop_sign or by a traffic_signal showing circular_red,
    flashing_red or red_arrow(any direction), and `st_region_geometry_distance s ·` ≤
    p.stop_point_tolerance to a stop_line or crosswalk with `st_entrance_of · c`, or to x.
- `purposes := [.standingOrParking, .deviceInstruction]`, taken from the node's `purposes`. The
  skeleton did not include this field.

## Choices the node left open
- The record names `red_arrow` with no direction, so I tested every direction in the enumeration
  (left, right, straight, u_turn). These are literal values of one enumeration, so they count as one
  leaf.
- I added no narrowings.

## Witnesses
These are the 8 planned witnesses plus branch_1–9. The branches cover:
- branch_1: queue.
- branch_2: approaching vehicle.
- branch_3: police officer.
- branch_4–6: stop sign with a stop line, a crosswalk, or the intersection edge.
- branch_7: red signal.
- branch_8: end sign, not applicable.
- branch_9: green signal, violated.

## Doubt (also in node_report.json)
The `st.lane_enters` contract asks a rule that ranges the carrier over `st.travel_region` to add
the lane-first guard. The node does not claim `st.lane`, so I did not write that guard. I recorded
this as a doubt for review.

## Why I finished
The gate returned OK.
