# NRS_484B_440_1_o2 — task result

**Final verdict: OK** (17 witnesses, 35 names, composes nothing, 1 coder narrowing). Used 3 of 6 gate runs.

## Gate runs
1. **CHECK_FAIL**: `st_lane_enters` was read on a carrier quantified over `travel_region` without the lane-first guard that st.lane_enters requires. **Fix:** I added the guard the gate spelled out: the carrier is a lane (`st_lane c`), or s occupies no lane that enters the intersection.
2. **VACUOUS**: the three leaves of that new guard (`st_lane c`, `rel_occupies s ln`, `st_lane_enters ln i`) were not exercised by any witness. **Fix:** I added two witnesses:
   - `branch_10` (not_applicable): the stop sign and stop line belong to the lane s occupies.
   - `branch_11` (compliant): the stop sign and stop line belong only to the roadway under s's lane. That roadway is not an approach carrier, so the halt is not excepted.
3. **OK**.

## How the rule is written
- **Class:** `ru_aggregate s DEF-NRS-484A-320::vehicle`.
- **Applicability** requires all of the following:
  - s is standing (`drv_motion_standing`, p.halt_speed_tolerance).
  - s occupies a roadway that `st_on_way` places on a highway.
  - `asm.in_business_or_residence_district` is false.
  - s is not `ru_disabled` (g15, lifts_duty, negated).
  - The halt is not one the definition of stopping excepts. That is, none of these holds:
    - **Queue:** a road user of the traffic aggregate is `in_path_ahead` of s, with a body gap ≤ p.queue_standstill_gap.
    - **Conflict:** a road user of the traffic aggregate `closest_approach_within` p.conflict_horizon, with closest-approach distance < p.conflict_clearance.
    - **Police:** a human_direction device with role police_officer and indication stop governs a travel region s occupies.
    - **Device:** an approach carrier s occupies (`st_lane_enters` an intersection, with the lane-first guard) is governed by one of:
      - a stop sign;
      - a signal showing circular red, any red arrow or flashing red;
      - a railway signal or gate with lights flashing, or gate lowering or down.

      In addition, s's body is within p.stop_point_tolerance (`st_region_geometry_distance`) of a stop line or crosswalk marking that carrier's entrance (`st_entrance_of`), or of the intersection itself.
- **Obligation:** it is violated when some road edge e meets both conditions:
  - **e is s's open-side edge:** e is the nearest road edge on its side (sign of `prim_region_lateral_offset`), and some road edge on the other side is no farther from s.
  - **The clear width on e's side is below p.free_passage_width.** That holds if any of these is true:
    - |offset to e| minus half of s's width (`kin_extent`) is below it. I wrote every comparison with "half a width" doubled, so no literal 2 enters the rule.
    - An obstruction on e's side, abreast of s, has a clear across-heading distance below it.
    - Another standing vehicle abreast of s (`rel_longitudinal_overlap` > 0) on e's side (`rel_bearing` y) has a lateral `rel_surface_gap` below it.

## Choices the node left open
- **Narrowing (g11, reading), declared on the rule:**
  - The open side is decided by the nearest road edge on each side of s.
  - An obstruction counts as abreast when the ground distance from s's body to it is no more than its clear distance across s's heading.
- **Red arrow:** I took any direction.
- **"Active" railway signal or gate:** I read it as lights flashing, or gate lowering or down.
- **Lane-first guard:** it reads `st_lane`, which the node does not claim. The gate required the guard by the st.lane_enters contract and accepted it.
- **Road edges:** these are every road edge in the scene. Nothing ties them to s's roadway, because no claimed atom relates an edge to a roadway.
- **Missing reference:** the record points to "atoms as in node o1" for the excepted halts, but o1 was not available to me. I wrote the exception from this record's applicability text.

## Why I finished
The gate returned OK. I wrote the remaining doubts to `node_report.json`.
