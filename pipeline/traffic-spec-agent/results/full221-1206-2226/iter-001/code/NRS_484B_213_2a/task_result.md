# NRS_484B_213_2a — task result

**Final verdict: OK** (gate run 1 of 6).

## Gate runs
1. `OK` — 6 witnesses, 13 names, composes nothing; 1 coder narrowing. Both files were written in one pass before this run, and nothing changed after it.

## The rule
- Class (a1): `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- Applicability: `¬a6 ∧ a5 ∧ (a3 ∨ a4)`
  - a6 (lifts_duty, negated): ∃ one_way_roadway W, `rel_occupies s W`.
  - a5 (operationalization): ∃ lane R, `rel_occupies s R` ∧ `st_sight_distance R < kin_speed s · p.passing_sight_time`.
  - a3: ∃ crest C, `st_region_geometry_distance s C ≤ kin_speed s · p.passing_sight_time` ∧ velocity · (C's reference point − position) > 0. The dot product is written as `vx·(Cx−px) > −(vy·(Cy−py))`, so no zero literal of a derived unit is needed.
  - a4: `st_curvature s > p.curvature_resolution`.
- Obligation (a2): ¬∃ lane L, `rel_occupies s L` ∧ `drv_motion_moves_against_carrier s L [p.halt_speed_tolerance, p.following_heading_tolerance]`.

## Choices the node left open
- **a5, declared as a narrowing (`reading`):** `st.sight_distance` is an attribute of a region, and the record says only "the sight distance at s's place". I read it as the sight distance recorded for some lane the subject's footprint overlaps. I used `lane` because it is the carrier kind the node claims; the abstract `travel_region` kind is not claimed.
- I wrote the "points toward" test of a3 as a positive dot product, split across the two sides of the comparison (above).

## Witnesses
The road is two-way along x, with lane 10 eastbound (y 0–4) and lane 11 westbound (y 4–8). The subject drives east at 20 m/s, so the hazard bound is 220 m. The crest region is 140–160 m ahead.
- `forbid`: subject in lane 11, sight distance 100 m, crest ahead, curvature 0. Expected and got violated.
- `permit`: same as forbid with the subject in lane 10. Compliant.
- `idle`: sight distance 500 m, no crest, curvature 0. Not applicable.
- `blind`: same as forbid, with no sight distance recorded and `st.sight_distance` masked. Unknown.
- `branch_1`: same as forbid plus a one-way roadway covering both lanes. Not applicable.
- `branch_2`: no crest, curvature 0.01 /m, sight distance 100 m, subject in lane 11. Violated.

## Why I finished
The gate returned `OK` on the first run. No doubt about the node's mapping remains open: the one choice I made is declared as a narrowing on the rule's record.
