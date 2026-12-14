# NRS_484B_450_1e — task result

**Final verdict: OK** (17 witnesses; "reported, not judged: 1 witness(es) not decided with the run's library as the rule-set members").

## Gate runs
0. (Uncounted, skeletons unchanged.) DECLARATION_MISMATCH: purposes and the `requiredBy halt` operator were missing. I added `purposes := [.standingOrParking]` and wrote all the formulas.
1. CHECK_FAIL: `st_lane_enters` read a carrier quantified over `travel_region` without the lane-first guard. I added `laneFirstGuard` (`st_lane c ∨ ¬∃ lane ln. rel_occupies s ln ∧ st_lane_enters ln x`), as the gate prescribed. I also added witness `branch_11`, where the carrier is a roadway approach segment, so the guard's leaves are exercised.
2. OK.

## Rule
- Class: `ru_aggregate(s, DEF-NRS-484A-320::vehicle)`.
- Applicability: `ru_subject s ∧ ∃ crosswalk c. rel_occupies s c`.
- Obligation: `¬ at_rest(s)` ∨ s4 ∨ s5 ∨ s6 ∨ s7. All four exceptions are meets_duty, so they sit beside the duty.
  - s4: `∃ u ≠ s` in the traffic aggregate, with either
    - `in_path_ahead(s,u) ∧ surface_gap(s,u) ≤ queue_standstill_gap`, or
    - `closest_approach_within(s,u; horizon) ∧ closest_approach_distance < conflict_clearance`.
  - s5: `requiredBy .halt "s"`.
  - s6: a police_officer / stop human direction governs a travel region that s occupies.
  - s7, either limb:
    - (i) s occupies a travel-region carrier c (lane-first guard applied) that enters intersection x. A stop sign governs c, or a traffic signal showing circular_red, red_arrow(any direction) or flashing_red governs it. s does not occupy x. s is within stop_point_tolerance of a stop line or crosswalk with `st_entrance_of(·, c)`, or of x.
    - (ii) A railway signal or gate governs a travel region s occupies, with lights flashing or gate lowering/down.

## Choices the record left open
- "s's footprint not overlapping x" is read as qualifying all three marks, because the phrase follows the whole list.
- `rel_surface_gap` is read in its distance form (no component), as the record says "the gap between their bodies".
- The carrier guard uses `st.lane`, which the node does not claim. The gate's CHECK_FAIL required it, and the gate then accepted the rule.
- No narrowings declared.

## Witnesses
- The planned witnesses: forbid, permit, idle, blind, both purpose witnesses, and branch_1 (queue).
- branch_2: closest-approach conflict.
- branch_3: requiredBy, through a set-member rule requiring a halt when a siren sounds within 100 m.
- branch_4: police officer.
- branch_5: stop sign + crosswalk marking the entrance.
- branch_6: red signal + stop line.
- branch_7: flashing red + within tolerance of the intersection.
- branch_8: violated, because s's footprint overlaps the intersection.
- branch_9: railway lights flashing.
- branch_10: railway gate down.
- branch_11: a roadway carrier; this exercises the lane-first guard.
- Every witness carries the member rule `memberSiren` in `setMembers`.

## Why I finished
The gate returned OK. Remaining doubts are recorded in `node_report.json`.
