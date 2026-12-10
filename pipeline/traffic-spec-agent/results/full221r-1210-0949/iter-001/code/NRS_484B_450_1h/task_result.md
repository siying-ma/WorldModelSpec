# NRS_484B_450_1h — task result

**Final verdict: OK** (gate run 4 of 6): 18 witnesses, 30 names, composes nothing.
The gate also said: "reported, not judged: 5 witness(es) not decided with the run's library as the rule-set members".

## Gate runs
1. **WITNESS_FAIL**: `blind` built the safety zone as a point with no boundary. The adapter refuses this because occupancy is observed, so every structure needs a boundary. **Fix:** `blind` now uses forbid's scene, and its manifest masks `st.region_geometry`, which is what leaves the zone's boundary unread.
2. **VACUOUS**: three leaves were never exercised:
   - the "z below k below e" order of the centre-line test;
   - the sign pair "z on the right, e on the left";
   - `st_lane_enters l x` in the carrier guard of s8.

   **Fix:** added three witnesses:
   - `branch_10` (violated): s faces west in the eastbound lane, so the zone is on its right and the curb on its left.
   - `branch_11` (not applicable): s faces east in the westbound lane, with the centre line between the zone and the north curb.
   - `branch_12` (compliant): s's lane is recorded as entering no intersection. The roadway segment under it enters the intersection under a stop sign.
3. **OK**.

## How the rule is written (choices the node left open)
- **s2:** `ru_subject s` goes in the applicability. The class formula holds only the vehicle aggregate, since that is all `class_elements` lists.
- **s11/s12:**
  - "Opposite signs" is written as two strict sign pairs, not as a product compared with zero.
  - "Strictly between" is written as both orderings.
  - The carrier is a lane s occupies, or any travel region where s occupies no lane.
  - "With a designated direction" is not checked separately: `st.lane_direction` is not claimed. A carrier with no direction makes `prim_region_gap_along` unknown, which is what the primitive does anyway.
- **s5:** the queue test is `in_path_ahead` together with surface-gap distance ≤ `p.queue_standstill_gap`. The conflict test is `closest_approach_within` together with closest-approach distance < `p.conflict_clearance`. Both use `p.conflict_horizon`.
- **s6:** `requiredBy .halt "s"`. Each witness supplies one small member rule in `setMembers`: a flagger's stop direction governing a lane requires a halt. That gives the exception a witness of its own (`branch_6`), and it keeps a flagger from counting as a police officer under s7.
- **s8:**
  - The approach carrier follows the guard in the `st.lane_enters` contract: a lane, or another travel region only where no lane s occupies enters the intersection.
  - The red displays are circular_red, flashing_red and red_arrow in all four directions.
- **purposes:** `[.standingOrParking]`, as the node declares. The harness skeleton had left this out.
- No narrowings were declared.

## Why I finished
The gate returned OK and every planned scenario passes with its planned verdict. There is one open doubt about how the rule-set exception (s6) behaves against the run's real library. It is recorded in `node_report.json`.
