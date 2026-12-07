# NRS_484B_213_2c — task result

**Final verdict: OK** (7 witnesses, 12 names, composes nothing, 1 coder narrowing)

## Gate runs
1. `CHECK_FAIL` — `units: compares m^2·s^-1 with m`: the "approaching" test compared the dot product
   (velocity · vector to the structure's reference point) with a zero in metres. Fixed by writing
   the dot product as `x term > −(y term)`, so both sides carry m²/s and no literal is needed.
2. `OK`.

## Rule as written
- Class: `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- Applicability: not (s occupies some `one_way_roadway`) ∧ (some `lane` s occupies has
  `st_sight_distance` < `kin_speed s` × p.passing_sight_time) ∧ (some `elevated_structure` e with
  `st_region_geometry_distance s e` ≤ `Units.feet 100` and velocity·(e's reference point − s's
  position) > 0).
- Obligation: no `lane` l2 that s occupies with `drv_motion_moves_against_carrier s l2
  [p.halt_speed_tolerance, p.following_heading_tolerance]`.

## Choices the node left open
- **c3 (narrowing, `reading`)**: `st.sight_distance` is recorded on a region, and the record does
  not say which kind of region "the subject's place" is. I read it as a lane the subject's footprint
  overlaps; it is enough for one such lane to have a short sight distance. I declared this in
  `narrowings`.
- "Approaching" is a strictly positive dot product of the velocity with the vector from the
  subject's position to the structure's reference point (`st_region_geometry` x/y), as the record
  states.

## Witnesses
The road is two lanes: lane 10 eastbound and lane 11 westbound. The bridge spans x 40–140 m. The
subject drives east at 20 m/s, so 220 m is the sight-distance threshold.
- `forbid`: the subject is in lane 11, heading toward the bridge with a 17.5 m gap; sight distance
  is 100 m. Result: violated.
- `permit`: the same, with the subject in lane 10. Result: compliant.
- `idle`: the bridge is at x 2000 m. Result: not_applicable.
- `blind`: `st.sight_distance` is masked. Result: unknown.
- `branch_1`: the subject's lane has a 500 m sight distance; the other lane keeps 100 m. Result:
  not_applicable.
- `branch_2`: a one-way roadway covers the road. Result: not_applicable.
- `branch_3` (added): the subject is past the bridge, 17.5 m from it and moving away. Result:
  not_applicable. It exercises the approaching (dot-product) leaf.

## Why I finished
The gate returned `OK` on the second run. The single reading choice (c3) is declared as a
narrowing on the rule's record.
