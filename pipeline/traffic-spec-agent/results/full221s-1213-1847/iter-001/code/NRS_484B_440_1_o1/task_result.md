# NRS_484B_440_1_o1 — task result

**Final verdict: OK** (15 witnesses, 31 names, composes nothing). 3 gate runs used.

## Gate runs
1. `CHECK_FAIL`: `st_lane_enters` on a carrier ranging over `travel_region` was missing the
   lane-first guard. Fix: added `laneFirst` (`st_lane c ∨ ¬∃ lane ln. rel_occupies s ln ∧ st_lane_enters ln i`),
   written the way the gate's message prescribes.
2. `VACUOUS`: the guard's leaves (occupies/lane_enters on `ln`) and the "none recorded" fallback's
   `st_entrance_of` leaves never moved a witness. Fix: added `branch_9` (violated: only the roadway
   beneath the occupied lane is governed by a stop sign and marked by the line, so the lane decides),
   and gave `branch_7` a far-side stop line and crosswalk that mark only the opposite approach.
3. `OK`.

## How the rule is written
- Class: `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- Applicability: `ru_subject s` ∧ ¬asm(in district) ∧ ∃ highway h (s occupies h ∧ ∃ roadway r on h
  that s occupies ∧ ∃ shoulder on h within `p.offroad_refuge_reach` of s's body) ∧ ¬(s a vehicle,
  recorded disabled, occupying a roadway on a highway). The g9 standard sits in the applicability
  because the record's applicability text puts it there.
- Obligation: ¬at_rest(s) ∨ conflict with traffic (in path ahead within the queue gap, or a closest
  approach within the horizon below the clearance) ∨ police stop direction governing a travel region
  s occupies ∨ an official device (stop sign; signal showing circular_red, flashing_red or a red
  arrow in any direction; railway lights flashing or gate not up) governing an approach carrier s
  occupies, with s within `p.stop_point_tolerance` of the stop line or crosswalk recorded as marking
  that carrier, or of the intersection where neither is recorded.
- `purposes := [.standingOrParking]` added, as the node declares it (the skeleton left it out).

## Choices the node left open
- "Short of" the mark: read as the ground distance from the body to the mark, which is the only
  geometry the node claims.
- Railway device: written literally as the obligation states it, "lights flashing or gate not up".
  That includes `gate = none`, a crossing that has no gate (see the doubt below).
- Approach carrier: a travel region s occupies that enters the intersection, under the lane-first
  guard the gate requires. The guard reads `st_lane` and quantifies over `lane`. The node does not
  list `st.lane`, but the gate accepted it.
- No narrowings were declared.

## Why I finished
The gate returned OK. The remaining doubts are in `node_report.json`.
