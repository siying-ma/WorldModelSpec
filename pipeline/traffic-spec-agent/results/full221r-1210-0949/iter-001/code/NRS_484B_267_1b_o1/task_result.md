# NRS_484B_267_1b_o1 — task result

**Final verdict: OK** (14 witnesses, 22 names, composes nothing).

## Gate runs
1. `WITNESS_FAIL` — branch_10: expected violated, got compliant. At k = 3, while crossing, s was in
   the right lane 0.75 m from the edge with an east heading, which already met the position. Fix
   (witness): give the crossing its own heading.
2. `VACUOUS` — the obligation leaf `rel_occupies s c` (the shoulder carrier) moved no verdict.
   branch_9 also met the position through the lane at k = 3, so the shoulder branch decided nothing.
   Fix (witness): added `crossHeading`. s heads (3, -1) while crossing in branch_7, branch_9 and
   branch_10, so the crossing never meets the position through a lane.
3. `OK`.

## How the rule is written
- Class: `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- Applicability: there is some road user e, not s, for which the following conjunction **rises**
  (true here, false at the previous observation):
  - e is in the authorized emergency vehicle aggregate, or `ru_official_vehicle` with kind
    `regulatory_agency`;
  - e shows `sig_warning_lamp e red flashing front`;
  - `prim_closest_approach_within e s p.siren_warning_horizon` holds, and the closest-approach
    distance is `< p.siren_warning_clearance`.

  The a6 exception is `lifts_duty`, so it is negated: no `human_direction` device with role
  `police_officer` governs a `travel_region` that s occupies. a7 is the record's residue.
- Obligation: `within .time p.pull_over_time` of the position, where the position is all of:
  - some `road_edge` on a `highway` that s occupies (`st_on_way`) has
    `|prim_region_lateral_offset| ≤ p.pull_over_edge_offset`;
  - no lane s occupies has a right `st_lane_adjacency` neighbour;
  - the heading is parallel: where s occupies a lane, the dot product of its heading with every
    occupied lane's `st_lane_direction` is `≥ p.curb_parallel_heading_tolerance`. Where it occupies
    no lane, the same test applies to an occupied shoulder's direction;
  - s occupies no intersection.
- The dot product is the sum of the products of the normalised x and y components
  (`kin_heading`, `st_lane_direction`).

## Choices the node left open
- The shoulder carrier is read existentially ("an occupied shoulder"). The lane carrier is read
  universally, with a check that s occupies at least one lane, as the `st.lane_direction` contract's
  guard requires. No narrowing is declared; this is recorded as a doubt in `node_report.json`.
- In the witnesses, the immediate approach rises at k = 1, when e switches its lamp on. `rises` is
  false at the first observation, so a rise at t = 0, as the forbid narrative says, cannot be
  observed.
- I added branch witnesses 2–10 to exercise the leaves:
  - the official vehicle;
  - not within the horizon;
  - closest approach not below the clearance;
  - the lane centre, too far from the edge;
  - the left edge;
  - a skewed heading in a lane;
  - stopped in an intersection;
  - pulled onto the shoulder (compliant);
  - stopped skewed on the shoulder.

## Why I finished
The gate returned OK on the third run.
