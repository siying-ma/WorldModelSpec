# NRS_484B_440_1_o3 — task result

**Final verdict: OK** (14 witnesses, 27 names, composes nothing; 1 coder narrowing). Used 2 of the 6 gate runs.

## Gate runs
1. **VACUOUS**: applicability leaf `st_entrance_of wo c`, the crosswalk-overlap guard of the device-stop exception, moved no witness. I added `branch_8` (violated): a stop sign governs the lane, s is within tolerance of the stop line, but its front overlaps the crosswalk marking the lane's entrance.
2. **OK**.

## How the rule is written
- **Class:** `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- **a4:** `ru_subject s`.
- **a2, a8, a14:** s overlaps a roadway `r` that lies on a highway `h` (`st_on_way r h`), and s also overlaps `h`.
- **a3:** `.not (.asm "asm.in_business_or_residence_district")`.
- **a16, a17 (lifts_duty):** negated in the applicability. They say: s is `ru_disabled` while it overlaps a roadway lying on a highway.
- **"Such stopped vehicles"** is written as `drv_motion_at_rest` (p.halt_speed_tolerance), with the DEF-NRS-484A-260 exceptions negated:
  - **Conflict with traffic:** another road user of the traffic aggregate, either
    - in s's path ahead with a body gap ≤ p.queue_standstill_gap, or
    - closing on s within p.conflict_horizon to a centre distance below p.conflict_clearance.
  - **Police stop direction:** a `police_officer` / `stop` direction governs a travel region s overlaps.
  - **Stop device:** a stop sign or a red signal head (circular_red, red_arrow in any direction, flashing_red) governs a travel region `c` that s overlaps. `c` enters an intersection `i`. s overlaps neither `i` nor a crosswalk marking c's entrance. s is within p.stop_point_tolerance of a stop line or crosswalk marking c's entrance, or of `i`.
- **Obligation:** the applicability's whole roadway-on-highway selection is repeated. For every such roadway `r`, `st_sight_distance r ≥ Units.feet 200`.
- **Purposes:** `[.standingOrParking]`.

## Choices the node left open
- **a13 (declared narrowing, `reading`):** the sight distance "at s's place" is read from the roadway(s) s overlaps on the highway, not from the highway region.
- **red_arrow:** the record names it without a direction, so all four directions are read. They count as one leaf.
- **No lanes-first carrier guard:** I did not add the `st.lane_enters` guard ("a lane that enters, or another carrier only where no occupied lane enters"). The record's applicability text does not state it, and rule 3b forbids adding exclusions the record does not state. This is recorded as a doubt in `node_report.json`.

## Witnesses
| Witness | Verdict | Scene |
|---|---|---|
| forbid, purpose_standing_or_parking_halt | violated | s at rest, sight distance 40 m |
| permit | compliant | sight distance 400 m |
| idle, purpose_standing_or_parking_move | not applicable | s moving at 15 m/s |
| blind | unknown | `st.sight_distance` masked |
| branch_1 | not applicable | queued vehicle 2.5 m ahead |
| branch_2 | not applicable | vehicle closing from 30 m behind |
| branch_3 | not applicable | police stop direction |
| branch_4 | not applicable | stop sign, stop line 1.5 m ahead |
| branch_5 | not applicable | circular red, intersection 3.5 m ahead |
| branch_6 | not applicable | stop sign, crosswalk 1.5 m ahead |
| branch_7 | not applicable | s disabled |
| branch_8 | violated | stop sign, s on the crosswalk |

## Why I finished
The gate returned OK.
