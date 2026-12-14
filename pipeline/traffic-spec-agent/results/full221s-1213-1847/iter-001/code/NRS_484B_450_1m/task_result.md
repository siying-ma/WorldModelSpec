# NRS_484B_450_1m — task result

**Final verdict: OK** (gate run 3 of 6): 15 witnesses, 24 names, composes nothing. The gate also said: "reported, not judged: 1 witness(es) not decided with the run's library as the rule-set members".

## Gate runs
1. **CHECK_FAIL**: `st_lane_enters` ranged its carrier `c` over `travel_region` without the lane-first guard that the st.lane_enters contract requires. **Fix:** added `laneFirst := st_lane c ∨ ¬∃ lane l. rel_occupies s l ∧ st_lane_enters l i` inside the e4 carrier/intersection selection.
2. **VACUOUS**: no witness moved the guard's inner leaves (`rel_occupies s l` and `st_lane_enters l i`). **Fix:** added `branch_9`. In it, s's approach carrier is a roadway recorded as a directed approach segment. s also occupies a lane recorded as entering no intersection, and the lane that does enter the intersection is not occupied.
3. **OK**.

## How the rule is written
- **Class:** `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- **Applicability:** `ru_subject s ∧ ∃ elevated_structure b. rel_occupies s b`.
- **Obligation:** `¬at_rest(s; p.halt_speed_tolerance) ∨ e1 ∨ e2 ∨ e3 ∨ e4`. All four exceptions are meets_duty, so each is a disjunct beside the duty.
  - **e1:** some other road user `o` of `DEF-NRS-484A-285::traffic` meets one of two conditions:
    - it is in s's path ahead and the surface gap (the distance, read without a component) is at most p.queue_standstill_gap; or
    - it approaches s within p.conflict_horizon, to a closest-approach distance below p.conflict_clearance.
  - **e2:** `.requiredBy .halt "s"`.
  - **e3:** a human_direction device with role police_officer and indication stop governs a travel region that s occupies.
  - **e4:** all of the following hold:
    - s occupies an approach carrier `c` (with the lane-first guard) that enters intersection `i`;
    - a stop sign, or a signal head showing circular_red, red_arrow(left/right/straight/u_turn), flashing_red or circular_yellow, governs `c` or `i`;
    - s does not occupy `i`;
    - s is within p.stop_point_tolerance of a stop line or crosswalk recorded as marking `c`'s entrance. Failing that, where every stop line and crosswalk is recorded as marking no entrance of `c`, s is within that tolerance of `i`.
- **Purpose:** `purposes := [.standingOrParking]`, from the node's `purposes`; the skeleton did not list it.
- **Narrowings:** none declared.

## Choices the node left open
- **red_arrow(dir):** the record names it without a direction, so it is written as the four direction spellings.
- **Governance:** read as the device governing the carrier, or the intersection itself, as the dev.governs contract allows.
- **e2 witnesses:** they use one small member rule, `member_flagger_stop`: a flagger's stop direction governing the occupied travel region requires a halt. It decides `requiredBy` false in forbid/blind/purpose witnesses and true in `branch_4`. It reads only atoms this node claims, and it does not overlap e3, which reads police officers only.
- **Added witnesses:**
  - `branch_4`: e2.
  - `branch_5`: e1, closest approach.
  - `branch_6`: stop sign and crosswalk.
  - `branch_7`: signal governing the intersection, no mark for the carrier, distance to the intersection.
  - `branch_8`: stop sign governing the intersection, with a stop line.
  - `branch_9`: the lane-first guard.

## Doubts (also in node_report.json)
- **e4, st.lane not claimed:** the lane-first guard reads `st_lane` and a `lane` quantifier, and the e4 element does not claim st.lane. The gate required the guard and did not flag the atom.
- **e4, choice among carriers:** the record states the carrier existentially ("an approach carrier"). The st.lane_enters contract says a duty owed through several carriers must be met through each one, never through the one that favours the road user. Here the existential is an exception that meets the duty.

## Why I finished
The gate returned OK on run 3. I recorded the remaining doubts in node_report.json.
