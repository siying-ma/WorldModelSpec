# LVMC_11_52_130_A4 — task result

**Final verdict: OK** (24 witnesses, 36 names, composes nothing; the gate also reported, without judging it, that 1 witness is not decided when the run's own library stands in for the rule-set members.)

## Gate runs
0. (Two runs on the unchanged skeletons, which the gate did not count: DECLARATION_MISMATCH. The `purposes` and the `requiredBy` rule-set operator were missing.)
1. **WITNESS_FAIL**: in `branch_16`, a stop line listed an intersection in `entranceOf`, and the adapter refuses that. I rebuilt `branch_16` so the subject is inside an intersection governed by a railway signal whose lights are flashing. The intersection is no carrier, so the result is `violated`. If `st_intersection` were false, the result would be `compliant`.
2. **OK**.

## How the rule is written
- **Class:** `ru_subject s ∧ ru_aggregate s DEF-NRS-484A-320::vehicle`.
- **Applicability (s9/s12/s13/s14/s15):** there is a fire hydrant `h` where either:
  - the distance `st_region_geometry_distance(s,h)` is ≤ `Units.feet 15`, or
  - that distance is ≤ `Units.feet 20` and one of these holds:
    - **s13:** an `angle_parking` regulatory sign whose conditions hold governs (`dev_governs_parking_space`) a parking space that s occupies;
    - **s14:** a `no_parking`/`no_standing`/`no_stopping` sign whose conditions hold governs a travel region that s occupies;
    - **s14:** s occupies a curb zone of kind `no_parking`/`no_stopping`/`fire_lane`, or of colour `red`.
- **Obligation:** `¬drv_motion_at_rest(s)`, or one of the meets_duty exceptions:
  - **s4:** another road user `t` of the traffic aggregate is in s's path ahead, and either the gap is ≤ `queue_standstill_gap`, or `t` approaches within `conflict_horizon` to a centre distance < `conflict_clearance`.
  - **s5:** `requiredBy .halt "s"`.
  - **s6:** a police officer's `stop` direction governs a travel region that s occupies.
  - **s7:** this follows the record's obligation text:
    - The carrier is a lane, or, where s occupies no lane, a travel region that is not an intersection.
    - **(a) Stop sign or signal:** a stop sign, or a signal showing `circular_red`, `circular_yellow`, `flashing_red`, or a red or yellow arrow in any direction, governs the carrier. s must also be within `stop_point_tolerance` of one of:
      - a stop line or crosswalk marking the carrier's entrance, or
      - where every stop line and crosswalk is observed not to mark it, the intersection the carrier enters.
    - **(b) Railway signal or gate:** its lights are flashing or its gate is lowering or down, it governs the carrier, and s is within `crossing_queue_reach` of a railway crossing it does not occupy.
- **Purposes:** `[.standingOrParking]`.

## Choices the node left open
- **Carrier kind tests:** I wrote them as the claimed kind atoms `st_lane c` and `st_intersection c`, which Core dispatches through its class codecs. I did not use extra quantifiers.
- **s5 in the witnesses:** every witness carries one small member rule in `setMembers`, `WITNESS_HALT_FOR_SIREN`. It requires a halt when another road user sounds a siren, and its case holds only in `branch_8`.
- **Narrowings:** none beyond the record's own.
- **Extra witnesses:** `branch_3` to `branch_18` were added so that every leaf moves a decided witness:
  - angle parking, a no-parking sign, a red curb;
  - a queue, and a head-on conflict;
  - a rule-set halt;
  - a police officer;
  - a stop line, a crosswalk with a signal, and the intersection fallback;
  - a stop line or crosswalk too far away that blocks the fallback;
  - a device that governs the roadway but not the occupied lane;
  - an intersection that is not a carrier;
  - railway lights, and a railway gate.

## Why I finished
The gate returned OK. I have no open doubt about how the record maps its spans.
