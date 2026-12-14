# NRS_484B_477_1a — task result

**Final verdict: OK** (15 witnesses, 26 names, composes nothing; 1 narrowing declared by the coder)

## Gate runs
1. **CHECK_FAIL**: `st_lane_enters` on a carrier `c` that ranges over `travel_region` was missing the lane-first guard. I added `approachGuard` (`st_lane c ∨ ¬∃ lane n. rel_occupies s n ∧ st_lane_enters n i`), worded as the gate asked.
2. **DECLARATION_MISMATCH**: `purposes` was empty, but the node declares `standing_or_parking`. I set `purposes := [.standingOrParking]`.
3. **UNUSED_CLAIM** `ru_subject`: I added `ru_subject s` to the applicability (span s1).
4. **VACUOUS**: no witness exercised the guard's leaves `rel_occupies s n` and `st_lane_enters n i`. I added `branch_9` (violated). In it, s sits on an ungoverned lane that enters the intersection. Underneath is a roadway approach segment that has a stop sign and a stop line. The lane decides.
5. **OK**.

## How the rule is written
- **Class:** `ru_aggregate s DEF-NRS-484A-320::vehicle`.
- **Applicability:** s is the subject; s occupies some `alley`; `asm.in_business_district` is declared; `asm.local_alley_ordinance` is not declared true (e0 is `lifts_duty`, so it is negated).
- **Obligation:** one of the following holds:
  - s is not at rest (`drv_motion_at_rest`, p.halt_speed_tolerance).
  - **e1 loading:** s is at rest, any door is open (`sig_door_open [s]`), and `sinceRise(at_rest)` ≤ p.commercial_loading_dwell_time.
  - **Traffic conflict (DEF-260):** some traffic member o ≠ s is in s's path ahead with surface gap ≤ p.queue_standstill_gap. Or o's centre approaches s's within p.conflict_horizon to a closest-approach distance below p.conflict_clearance.
  - **Police:** an officer directing stop governs a travel region that s occupies.
  - **Device:** s occupies an approach carrier c (with the lane-first guard) that enters intersection i. A stop sign governs c, or a signal head that governs c shows circular_red / red_arrow(any) / flashing_red / circular_yellow. s does not occupy i. s is within p.stop_point_tolerance of a stop line or crosswalk recorded as marking c. If the marks are observed and none is recorded for c, s must instead be within that distance of i.

## Choices the node left open
- **Declared narrowing on o1:** the device's control of the intersection is read through its governance of the approach carrier (`dev_governs d c`). A device recorded as governing only the intersection region is not read. This follows the dev.governs contract.
- **The approach carrier is existential ("an approach carrier"),** as the record's obligation words it. That is the right shape for an exception, but the st.lane_enters contract says "never picks the carrier that favours the road user". See the doubts.
- **The time since the halt began (kin.time)** is written as `Term.sinceRise` of the at-rest reading.

## Doubts (also in node_report.json)
- **The gate's guard uses `st_lane` and a `lane` quantifier,** although the node claims neither `st.lane` nor any lane kind. The gate's CHECK_FAIL required that exact form and did not flag it as unclaimed.
- **The device exception is existential over approach carriers.**

## Why I finished
The gate returned OK on run 5 of 6.
