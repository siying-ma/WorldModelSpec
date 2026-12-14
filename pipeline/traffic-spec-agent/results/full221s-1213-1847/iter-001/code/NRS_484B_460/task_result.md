# NRS_484B_460 — task result

**Final verdict: OK** (18 witnesses, 36 names, composes nothing). 3 of 6 gate runs used.

## Gate runs
1. **CHECK_FAIL**: `st_lane_enters` on a carrier `c` taken from `travel_region` lacked the lane-first guard of the st.lane_enters contract. I added `laneFirst c i := st_lane c ∨ ¬∃ lane l. rel_occupies s l ∧ st_lane_enters l i`, the form the gate asked for, inside the device exception.
2. **VACUOUS**: the guard's second limb (`rel_occupies s l`, `st_lane_enters l i`) moved no witness. I added `branch_12`: s is on lane 2, which is recorded as entering no intersection, and on roadway segment 8 beneath it, which is recorded as approaching intersection 5 and is governed by a stop sign. A lane 9 that enters 5 lies beside s, and s does not occupy it. The result is compliant.
3. **OK**.

## How the rule is written
- **Class (s1, s2):** `ru_subject s ∧ ru_aggregate s DEF-NRS-484A-320::vehicle`.
- **Applicability (t1):** s occupies a highway h. Some parking space q lies on h (`st_on_way q h`) and is either angle-marked, or governed by an `angle_parking` regulatory sign whose conditions hold for s (`dev_governs_parking_space`, `prim_conditions_hold`).
- **Obligation (o1, plus the meets_duty exception e1):** the obligation is satisfied when any of the following holds:
  - s is not at rest (`drv_motion_at_rest`, p.halt_speed_tolerance).
  - **e1:** s is on a highway h and occupies a space q on h at the indicated angle. The test is `|heading·axis| ≥ p.parking_angle_heading_tolerance`. The axis counts as indicated when q's `angle_marking` is true, or when a holding angle_parking sign governs q and its legend states either no angle or an angle within p.parking_angle_resolution of q's angle. A `definedWhen (¬contested) ff` limb makes the result unknown in one case: a holding sign governs q with a legend angle farther than the resolution, and q is not angle-marked.
  - **DEF-NRS-484A-260 exceptions:**
    - **Conflict with traffic:** another traffic member is in s's path ahead with `rel_surface_gap ≤ p.queue_standstill_gap`, or is approaching within p.conflict_horizon to a closest-approach centre distance `< p.conflict_clearance`.
    - **Police officer:** an officer whose direction is stop governs a travel region s occupies.
    - **Stop sign or signal:** a stop sign, or a signal showing circular_red / red_arrow(any) / flashing_red / circular_yellow, governs the approach carrier c (taken lane-first) or the intersection i. s does not occupy i, and its body is within p.stop_point_tolerance of a stop line or crosswalk recorded as marking c. Where every stop line and crosswalk is observed not to mark c, the distance is measured to i instead.

## Choices the node left open
- **Intersection governance:** I read "an intersection that a stop sign … governs" as the device governing the carrier, or, alongside that, the intersection itself. The dev.governs contract describes both readings.
- **red_arrow:** spelled out for each arrow direction. It is one enumeration and counts as one leaf.
- **Contested legend angle:** the record says the comparison through q is "unknown" in this case. I wrote it as an undefined limb joined by `or`, so a matching indication can still decide the result.
- **Narrowings:** I declared none of my own.

## Witnesses
The nine planned witnesses are present. I added `branch_4` to `branch_12` so that every leaf is exercised:
- `branch_4`: stop sign governing the intersection, with a stop line.
- `branch_5`: red signal on the lane, with a crosswalk.
- `branch_6`: flashing-red signal governing the intersection, with no marks.
- `branch_7`: stop sign on the lane, with no marks.
- `branch_8`: police officer directing stop.
- `branch_9`: a car approaching from behind.
- `branch_10`: a legend angle within the resolution, with s aligned (compliant).
- `branch_11`: the same legend angle with s across the axis (violated).
- `branch_12`: the lane-first guard.

## Why I finished
The gate returned OK. One doubt remains and is recorded in `node_report.json`: the guard reads `st.lane`, which the node does not claim. The gate required it.
