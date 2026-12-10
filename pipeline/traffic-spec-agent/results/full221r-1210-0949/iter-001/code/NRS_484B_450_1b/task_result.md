# NRS_484B_450_1b — task result

**Final verdict: OK** (29 witnesses; the gate notes that 2 witnesses are not decided when the run's library is used as the rule-set members instead of the witnesses' own member rule. It reports this without judging it.)

## Gate runs
1. **VACUOUS** — applicability leaf `rel_occupies s l`: no witness exercised the "occupies no lane" guard on the non-lane carrier. I added `branch_23`. In it, s halts on the curb lane 0.3 m past the driveway along the lane and about 1 m from its corner, and a roadway with no direction lies under the lane. With the guard the verdict is not_applicable; without it the roadway's unknown gap would make it unknown.
2. **OK**.

## How the spans are written (rule file header has the detail)
- s4 class: `ru_aggregate s DEF-NRS-484A-320::vehicle`. s2: `ru_subject s` in the applicability.
- s11: there is an entrance e whose kind is driveway, private_road or property (the private attribute is not read). Either s occupies e, or there is a carrier c (a lane s occupies, or another travel region s occupies when s occupies no lane) where `prim_region_gap_along s e c ≤ 0` and `st_region_geometry_distance s e ≤ p.curbside_feature_reach`.
- s3: `not drv_motion_at_rest(s, p.halt_speed_tolerance)`, with the four meets_duty exceptions OR-ed next to it:
  - s5: some other road user o in the traffic aggregate is either in s's path ahead (`drv_interaction_in_path_ahead`) with `rel_surface_gap ≤ p.queue_standstill_gap`, or reaches its closest approach within `p.conflict_horizon` at a centre distance `< p.conflict_clearance`.
  - s6: `requiredBy .halt "s"`.
  - s7: a human direction with role police_officer and indication stop governs a travel region s occupies.
  - s8: on a travel region c that s occupies, either a stop sign governs c, or a signal governs c and shows circular_red, red_arrow(any direction) or flashing_red. In addition, s must overlap neither the intersection c enters nor a crosswalk that marks c's entrance, and must be within `p.stop_point_tolerance` of a stop line or crosswalk marking c's entrance, or of the intersection c enters.
- `purposes := [.standingOrParking]`.

## Choices the node left open
- `rel_surface_gap` is read as the distance (no component selected), as its contract allows.
- red_arrow is tested for all four arrow directions, since the record names red_arrow without a direction.
- No narrowing was declared.
- Every witness's `setMembers` holds one small member rule, "a vehicle must halt where a flagger's stop direction governs a travel region it occupies". This keeps `requiredBy` decided: false in most scenes, and true in `branch_6`.

## Why I finished
The gate returned OK. I wrote one doubt about s8 to `node_report.json`.
