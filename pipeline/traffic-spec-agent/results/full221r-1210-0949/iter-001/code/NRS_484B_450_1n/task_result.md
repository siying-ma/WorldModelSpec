# NRS_484B_450_1n — task result

**Final verdict: OK** (16 witnesses, 26 names, composes nothing; the gate reported, without
judging, that 1 witness is not decided with the run's library as the rule-set members).

## Gate runs
1. Uncounted run on the harness skeletons: `DECLARATION_MISMATCH` (purposes missing, the
   `requiredBy:halt` rule-set operator missing). That is expected for the unfilled skeleton.
2. Counted run on the written rule and witnesses: **OK**.

## How the rule is written
- Class: `ru_subject s ∧ ru_aggregate s DEF-NRS-484A-320::vehicle`.
- Applicability: there is some `driveway_or_alley_entrance` d of kind driveway, private_road or
  property (alley left out) with `st_region_geometry_distance s d ≤ 5 ft` (`Units.feet 5`), and
  it is not the case that s is an `ru_official_vehicle` of kind postal with
  `fact.on_official_business` true for s (s15/s16 are lifts_duty and negated).
- Obligation: `¬ at_rest(s, p.halt_speed_tolerance)` or one of these exceptions:
  - **s5, conflict with other traffic:** some road user u, not s, of the traffic aggregate, where
    either u is in s's path ahead with surface gap ≤ p.queue_standstill_gap, or u reaches its
    closest approach within p.conflict_horizon with centre distance < p.conflict_clearance.
  - **s6, compliance with law:** `requiredBy .halt "s"`.
  - **s7, police officer:** a human_direction device with role police_officer and indication stop
    governs a travel region s occupies.
  - **s8, traffic-control device:** s occupies a travel region c that enters an intersection x, and
    s does not occupy x. A stop sign, or a signal showing circular_red, red_arrow (any direction)
    or flashing_red, governs c. s is within p.stop_point_tolerance of x, or of a stop line or
    crosswalk recorded as marking c's entrance.
- `purposes := [.standingOrParking]`. No narrowings: the record's own reading needed no choice of
  mine.

## Choices the node left open
- `red_arrow` takes a direction in Core's spelling. "a red_arrow" is written as one disjunction of
  the same atom over all four directions.
- ru.subject is written in the class (see the doubt in `node_report.json`).

## Witnesses
These are the planned scenes: forbid, permit, idle, blind (masks st.region_geometry), the two
purpose controls, and branch_1–3. I added branch_4–10, one per exception limb:
- branch_4: queue ahead.
- branch_5: closest approach.
- branch_6: requiredBy, with a member rule whose halt case holds.
- branch_7: police officer.
- branch_8: stop sign with a stop line.
- branch_9: red signal with a crosswalk.
- branch_10: flashing red with the intersection itself.

Every witness has as its `setMembers` one small member rule declaring a halt case. That case holds
only in branch_6.

## Doubts (also in node_report.json)
- **s8:** the lane-first carrier guard in the st.lane_enters contract is not written, because the
  node claims no st.lane.
- **s6:** with the real library, `requiredBy` may be unknown and leave violations unknown. The gate
  flagged one witness as not decided with the run's library.
- **s2:** ru.subject is placed in the class.

## Why I finished
The gate returned OK on the first counted run. The node's mapping was implementable as written, and
the remaining doubts are recorded for review.
