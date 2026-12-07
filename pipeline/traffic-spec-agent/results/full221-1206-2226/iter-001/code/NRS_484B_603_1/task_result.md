# NRS_484B_603_1 — task result

**Final verdict: OK** (22 witnesses, 25 names, composes nothing; 2 coder narrowings).

## Gate runs
1. Skeleton as written by the harness (not counted): UNUSED_CLAIM, every claimed name. That was expected.
2. WITNESS_FAIL: on `permit`, `branch_3`, `branch_5` and `branch_14` the straight-road car had no `roadCurvature`, so `st_curvature` was unknown. The crest in `branch_15` was a point with no boundary, and the adapter refuses that when occupancy is observed. Fix: the car carries curvature zero, and the crest is a small rectangle with a reference point.
3. VACUOUS: the leaf `rel_occupies s j` in the intersection sight-along-way bound. No witness had the car inside an intersection while one of the ways meeting there did not overlap it. Fix: added `branch_18`, a T junction whose junction square is mapped to the through highway and whose stem highway does not cover it. The car is inside the junction and the sight along the stem is 20 m, so the result is violated.
4. OK.

## How the node is written
- Class: `ru_aggregate s "DEF-NRS-484A-320::vehicle"`. Applicability is `.tt`, because the record reads the occasions (a6, a7, a8, a11) as factors of one bound that holds at every observation. a3 is a residue.
- Stopping distance: d = v·T + v²/(2a). The deceleration a is chosen with `Term.cond`: ice or snow, then wet road or precipitation, then dry. The divisor reads only reading parameters. The factor 2 is written as a sum, so no literal is used.
- Obligation is the conjunction of these bounds:
  - For every road user in the path ahead (`drv_interaction_in_path_ahead`) whose footprint overlaps a highway: d ≤ `rel_surface_gap`.
  - For every road user in a closest-approach conflict (within the horizon, at a distance below the clearance): d ≤ the gap.
  - d ≤ `env_visibility`.
  - In darkness: d ≤ `p.headlamp_sight_distance`.
  - At an intersection or on a carrier entering one, near a crest, or on a curve: d ≤ the `st_sight_distance` of every travel region s occupies.
  - At an intersection: d ≤ `st_sight_along_way` of each highway the intersection lies on that s does not occupy.
  - v²·κ ≤ `p.curve_lateral_acceleration`.
  - In every lane s occupies: lane width − its width ≥ 2·v·`p.lane_keeping_deviation_per_speed`.

## Choices the node left open
- **a12, narrowing 1:** "st.sight_distance at its position" is read as the sight distance of every travel region s's footprint overlaps.
- **a12, narrowing 2:** "each other highway the intersection lies on" is read as a highway the intersection lies on (`st_on_way`) that s's footprint does not overlap.
- **a10:** the convention names the pedestrian and traffic aggregates, but the node does not claim them. I read every road user of the scene, since traffic covers every class. This is recorded as a doubt.
- **Witnesses:** besides the planned scenarios, `branch_2` to `branch_18` each exercise one leaf. They cover the in-path bound, the off-highway case, the two conflict leaves, visibility, darkness, ice, wet road, precipitation, the approach lane, being inside the intersection, the sight along a crossing way, the exclusion of the car's own way and of a way that does not meet there, the crest, the curve sight distance, the narrow lane and the T junction.

## Why I finished
The gate returned OK. The doubts I could not settle are in `node_report.json`.
