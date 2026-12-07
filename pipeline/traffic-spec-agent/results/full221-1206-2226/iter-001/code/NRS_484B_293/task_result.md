# NRS_484B_293 — task result

**Final verdict: OK** (10 witnesses, 12 names, composes nothing)

## Gate runs
1. `WITNESS_FAIL` — `blind` built the crosswalk without position/boundary and supplied `occupies`;
   the adapter refuses a structure without a boundary where occupancy is observed. Changed `blind`
   to reuse the `forbid` trace, with `st.region_geometry` masked by the manifest (which leaves the
   crosswalk's reference point unknown, so the right-half test is unknown and nothing else decides).
2. `OK`.

(One stray shell attempt was refused by the hook before running; it was not a gate run.)

## Rule as written
- Class: `ru_aggregate s "DEF-NRS-484A-165::pedestrian"`.
- Applicability: some crosswalk c with `rel_occupies s c`, and `not drv_motion_at_rest(s, p.halt_speed_tolerance)`.
- Obligation: for every crosswalk c that s occupies, either
  `heading_x·(c_y − p_y) − heading_y·(c_x − p_x) ≥ 0`. This is the cross product of s's heading
  with the vector from s's position to c's reference point (`st_region_geometry`), with left
  positive. Or keeping right is impracticable, which is either:
  - some other road user o with a `rel_bearing` y-component below 0 and a `rel_surface_gap`
    distance below `p.pedestrian_passing_clearance`, or
  - some obstruction b with `prim_region_lateral_offset(s,b) < 0` and
    `st_region_geometry_distance(s,b) < p.pedestrian_passing_clearance`.

## Choices the node left open
- Quantifier over the selected crosswalks in the obligation: the duty is written for every
  crosswalk s occupies (rule 3c, the duty at each region selected). In the record's scenes s is
  only ever on one crosswalk, so this choice decides nothing there.
- `rel_surface_gap` read as the distance (no component), matching "the gap between their bodies".
- No narrowing beyond the record's own two was declared.

## Witnesses
Planned: forbid, permit, idle, blind, branch_1. Added to exercise every leaf:
- branch_2: barrier 0.3 m to the right → compliant.
- branch_3: pedestrian 0.4 m to the left → violated.
- branch_4: barrier 2 m to the right → violated.
- branch_5: barrier 0.4 m to the left → violated.
- branch_6: pedestrian 1.9 m to the right → violated.

## Why I finished
The gate returned OK on the second run, and I have no open doubt about the record's mapping.
