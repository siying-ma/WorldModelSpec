# NRS_484B_307_7a_o1 — task result

**Final verdict: OK** (10 witnesses, 15 names, composes nothing).

## Gate runs
1. `OK` — the first run, on the rule and witnesses as first written. Nothing changed afterwards.

## How the rule is written
- **s1**: both `ru_aggregate` atoms (traffic, vehicle), joined with `and`.
- **Applicability (t1, c1, c4)**: some intersection x such that s enters it (`drv_position_enters_region`) or leaves it (`drv_position_leaves_region`). At s's latest entry into x (`since (not enters) (enters and …)`, which is the current observation when s is entering), some `travel_region` c meets all of these: c is not an intersection; s occupies c; `st_lane_enters c x`; and some `traffic_signal` h governing c shows `flashing_yellow_arrow` of left, right or u_turn.
- **Obligation**: for every intersection x and every travel region c selected as in the applicability (the whole selection is written again):
  - *Where s enters x* (st1): every road user u other than s that has `prim_closest_approach_within` and a `prim_closest_approach_distance` below `p.conflict_clearance` (horizon `p.conflict_horizon`) finds s either at rest (`drv_motion_at_rest`) or with `kin_accel_longitudinal ≤ −p.conflict_response_deceleration`.
  - *Where s leaves x* (o1, e1, c2): at the entry, a head governing c showed one of:
    - circular_green, circular_yellow or flashing_yellow, or
    - a green, yellow or flashing yellow arrow of a direction d2, and the heading change since the entry (`drv_motion_heading_change_since_entry`, step `p.heading_since_step_carla_scene_graph`) makes the movement of d2.

## Choices the node left open
- **h and d are not rebound in the obligation.** The selected head h is itself a head governing c that shows `flashing_yellow_arrow(d)`. That makes o1's "movement of d" one of the arrow disjuncts of the permitted-movement formula. So the duty for each selected (c, h, d) is the same formula of c, and I quantify over x and c only. Writing `move(d)` separately beside the exception would have been logically redundant. This is equivalent to the record, not narrower, so no narrowing is declared.
- **"Other than an intersection"** is written as "no intersection region is c": `not (existsRegion intersection y (same c y))`.
- I added **witnesses** `branch_4` (fya right, straight: violated), `branch_5` (fya u_turn, left turn: violated) and `branch_6` (fya left + green straight arrow, straight: compliant) so the right, U-turn and straight movement comparisons are each exercised.
- **Witness geometry**: in the left-turn trace the headings follow rational unit vectors and the yaw rate is set separately (360 deg/s over five 50 ms samples). The heading change since entry comes out at 72–90 degrees whichever integration rule is used.

## Why I finished
The gate returned OK. One doubt about the equivalence of the o1 write-up is recorded in `node_report.json`.
