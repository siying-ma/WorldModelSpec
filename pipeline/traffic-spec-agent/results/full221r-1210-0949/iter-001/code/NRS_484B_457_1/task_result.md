# NRS_484B_457_1 — task result

**Final verdict: OK** (19 witnesses, 35 names, composes nothing)

## Gate runs
1. **VACUOUS**: two leaves in `deviceHalt` never changed any witness's verdict. These were the lanes-first carrier guard's `rel_occupies s l2` and `st_lane_enters l2 x`. The rule needed no change. I added witness `branch_13`: s straddles lane 11, which is recorded as entering no intersection, and a shoulder recorded as an approach segment into intersection 17. A stop sign and a stop line apply to the shoulder. Lane 12 also enters 17, and s does not occupy it. Each of the two guard leaves now changes this witness's verdict.
2. **OK**.

## How the rule is written
- **Class (a2):** `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- **Applicability (a3–a5):** s is at rest (`drv_motion_at_rest`, `p.halt_speed_tolerance`), on some highway h it occupies, with a road edge lying on h. None of the three halt exceptions in DEF-NRS-484A-260 holds:
  - **Conflict:** another road user b of the traffic aggregate, either in s's path ahead with a body gap of at most `p.queue_standstill_gap`, or approaching s within `p.conflict_horizon` to a closest-approach distance below `p.conflict_clearance`.
  - **Police:** a police officer directing `stop` governs a travel region s occupies.
  - **Device:** a stop sign, or a traffic signal showing circular_red, red_arrow(any direction) or flashing_red, governs an approach carrier c that s occupies. Carriers are taken lanes first, as `st.lane_enters` directs. c enters an intersection x that s is not on. s's body is within `p.stop_point_tolerance` of a stop line or crosswalk marking c's entrance, or of x itself.
- **Obligation:** three alternatives joined with `or`. Each one repeats the applicability's choice of h (a highway s occupies with a road edge on it).
  - **(a6) the duty:** some road edge on h lies to s's right (lateral offset < 0) within 18 in (`Units.inches 18`) of s's body. Also, s occupies at least one carrier on h, and s's heading is aligned (dot product ≥ `p.curb_parallel_heading_tolerance`) with every such carrier. Carriers are read lanes first: any travel region counts only where s occupies no lane on h.
  - **(a8/a9) meets the duty:** `asm.local_ordinance_left_curb_parking` holds, s occupies a one-way roadway on h, and a road edge on h lies to its left (lateral offset > 0) within 18 in.
  - **(a10/a11) meets the duty:** s occupies a parking space on h that either has `angle_marking` true, or is governed by an `angle_parking` sign whose conditions hold for s.
- `purposes := [.standingOrParking]`, as the node declares. The skeleton omitted this field.

## Choices the node left open
- **"Body gap":** written as the gap's length (`rel_surface_gap` with two arguments), not one of its components.
- **"red_arrow":** spelled out for all four arrow directions, as separate options of the one display atom.
- **Lanes-first guards:** written as the `st.lane_enters` and `st.lane_direction` contracts require, both in the device exception and in the parallel test.
- **Narrowings:** none declared. Every reading above is the record's own.

## Witnesses
| Witness | Scene | Verdict |
|---|---|---|
| forbid | s 1.1 m from the right edge | violated |
| permit | s 0.2 m from the right edge, aligned with its lane | compliant |
| idle | s moving | not applicable |
| blind | as forbid, `st.region_geometry` masked | unknown |
| branch_1 | angle-marked parking space | compliant |
| branch_2 | stopped vehicle ahead, 2 m gap | not applicable |
| branch_3 | left curb, one-way roadway, assumption declared | compliant |
| branch_4 | police officer directing stop | not applicable |
| branch_5 | stop sign and stop line | not applicable |
| branch_6 | red signal and crosswalk | not applicable |
| branch_7 | flashing red, s near the intersection | not applicable |
| branch_8 | vehicle closing on s from behind | not applicable |
| branch_9 | angle_parking sign governing the space | compliant |
| branch_10 | at the curb but turned about 14° from the lane | violated |
| branch_11 | as branch_3, assumption declared false | violated |
| branch_12 | s straddles its lane and a shoulder with no recorded direction | compliant |
| branch_13 | lanes-first approach guard | not applicable |
| purpose_standing_or_parking_halt / _move | the paired purpose controls | violated / not applicable |

## Why I finished
The gate returned OK on the second run. I have no doubts about the node's mapping that need a report.
