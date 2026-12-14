# NRS_484B_477_2 — task result

**Final verdict: OK** (13 witnesses, 26 names, composes nothing). Gate runs used: 3 of 6.

## Gate runs
1. **CHECK_FAIL**: `st_lane_enters` was read on a `travel_region` carrier taken from `s`'s occupancy without the lane-first guard that the `st.lane_enters` contract requires. → I added `laneFirst`: `st_lane c ∨ ¬∃ lane l. rel_occupies s l ∧ st_lane_enters l i`, which is the form the gate's message gave.
2. **VACUOUS**: the guard's leaves `rel_occupies s l` and `st_lane_enters l i` moved no witness. → I added `branch_7` (violated). In it, a stop sign governs only a roadway segment recorded as an approach to the intersection, and that segment lies beneath a lane `s` occupies that also enters the intersection. The lane decides the approach, and no device governs the lane.
3. **OK**.

## How the rule is written
- **Class:** `ru_subject s ∧ ru_aggregate s DEF-NRS-484A-320::vehicle` (spans s1 and s2).
- **Applicability:** `s` occupies some `alley` (t1), **and** some `driveway_or_alley_entrance` of kind driveway, private_road or property is within `p.curbside_feature_reach` of `s`'s body. The distance is `st_region_geometry_distance` (c1).
- **Obligation:** `¬ drv_motion_at_rest(s, p.halt_speed_tolerance)` **or** one of the DEF-NRS-484A-260 exceptions:
  - **Conflict with traffic:** another road user of DEF-NRS-484A-285::traffic is either:
    - in `s`'s path ahead with a surface gap ≤ `p.queue_standstill_gap`, or
    - closing on `s` within `p.conflict_horizon` to a closest-approach distance < `p.conflict_clearance`.
  - **Police direction:** a police officer indicating stop governs a `travel_region` that `s` occupies.
  - **Traffic-control device:** a carrier `s` occupies (taken lane-first) enters an intersection that `s` does not occupy. A stop sign, or a signal head showing circular_red, red_arrow(any direction), flashing_red or circular_yellow, governs that carrier. `s` is within `p.stop_point_tolerance` of one of these:
    - a stop line recorded as marking the carrier,
    - a crosswalk recorded as marking the carrier,
    - the intersection itself, where every stop line and crosswalk is decidedly not recorded for the carrier.
- **Purposes:** I added `purposes := [.standingOrParking]` from the node. The skeleton did not have this field.

## Choices the node left open
- **red_arrow:** written as the four `red_arrow(<dir>)` spellings, so any direction counts.
- **Surface gap:** read in its distance form (two arguments).
- **Lane-first guard:** this reads `st.lane`, which the node does not claim. The gate required the guard and accepted it. I recorded this as a doubt in `node_report.json`.
- **Narrowings:** none declared.

## Witnesses
- **Planned:** forbid, permit, idle, blind (masks `st.region_geometry`), branch_1 (queue), and the two purpose witnesses.
- **Added:**
  - branch_2: closest-approach conflict.
  - branch_3: police officer.
  - branch_4: stop sign with a stop line.
  - branch_5: red signal with a crosswalk.
  - branch_6: stop sign with no mark recorded, so the distance to the intersection decides.
  - branch_7: the lane-first guard.

## Why I finished
The gate returned OK.
