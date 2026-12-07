# LVMC_11_52_070 — task result

**Final verdict: OK** (7 witnesses, 13 names, composes nothing)

## Gate runs
1. `OK` — first run, on the rule and witnesses as first written. No changes after it.

## How the node is written
- Class of `s`: `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- Applicability (s1–s4): `ru_subject s` and some `parking_space` `p` with `rel_occupies s p` and
  (`st_parking_space_angle_marking p` or some `regulatory_sign` `d` with
  `dev_regulatory_sign_code d angle_parking` and `dev_governs_parking_space d p`).
- Obligation (s5, s7 meets_duty): `¬ drv_motion_standing s [p.halt_speed_tolerance]` or
  (some `lane` `l` with `st_region_geometry_distance s l ≤ p.angle_parking_lane_reach`, and for every
  `lane` `l` within that reach, `kin_heading s · st_lane_direction l > 0`, both read normalised
  through their x/y components).
- `purposes := [.standingOrParking]` set from the node's purposes.

## Choices the node left open
None of substance: the record states the selection, the lane reach, the "every such lane"
quantifier and the positive-component test. No narrowing declared. `st.lane` is carried as
the kind of the lane quantifiers; `st.region_geometry` through its accessor
`st_region_geometry_distance`, which also anchors the lane variable.

## Witnesses
Eastbound lane 10 the stalls open onto (0.7 m from the car body), westbound lane 11 beyond the
1.5 m reach (4.2 m), angle stall 20; the car's heading is (0.6, −0.8) front-in or (−0.6, 0.8) backed
in. `forbid`/`purpose_…_halt`: backed in, at rest, doors closed. `permit`: front-in. `idle`: a parallel
space with angle_marking false and no sign. `blind`: as forbid, `st.lane_direction` masked.
`branch_1`: angle_marking false, governed by an angle_parking sign (`governsParkingSpace = [20]`).
`purpose_…_move`: as halt, moving at 0.3 m/s along its heading. The far westbound lane is there so
that the reach test inside the universal quantifier also matters to a decided witness.

## Why I finished
The gate returned `OK` and I have no open doubt about the node's mapping.
