# NRS_484B_450_1m — task result

**Final verdict: OK** (gate run 1 of the budget; 14 witnesses, 23 names, composes nothing).

## Gate runs
0. Skeleton, not counted: DECLARATION_MISMATCH — `purposes` empty (node: `standing_or_parking`) and
   no rule-set operator (node: `#requiredBy:halt`). Fixed: `purposes := [.standingOrParking]`, and
   the obligation now uses `.requiredBy .halt "s"`, along with the rest of the rule and the witnesses.
1. Counted: **OK**. The gate added one note: "1 witness(es) not decided with the run's library as
   the rule-set members". It reports this and does not judge it. With the run's library in place of
   the witness's `setMembers`, `requiredBy` can be unknown, so a violated witness can read unknown.

After run 1 I changed only the comment header of the rule file (the per-span reading). The
harness re-runs the gate on the final files.

## Rule
- Class: `ru_subject s ∧ ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- Applicability (s11, s12): `∃ elevated_structure e, rel_occupies s e`.
- Obligation: `¬ drv_motion_at_rest s (p.halt_speed_tolerance)` or one of these:
  - s5: an other traffic road user in s's path ahead within `p.queue_standstill_gap` (surface gap
    distance), or a closest approach within `p.conflict_horizon` below `p.conflict_clearance`.
  - s6: `requiredBy halt s`.
  - s7: a police officer showing `stop` governs a travel region s occupies.
  - s8: a stop sign, or a signal showing circular_red / flashing_red / red_arrow(any), governs a
    travel region c that s occupies. c enters an intersection x that s does not occupy, and s is
    within `p.stop_point_tolerance` of a stop line or crosswalk that marks c's entrance, or of x.

## Choices the node left open
- "red_arrow" in the record has no direction. I wrote it as the four `red_arrow(dir)` spellings.
- `rel.surface_gap` is read as the distance, the two-argument form with no component.
- The approach carrier c ranges over every travel region s occupies, taken existentially. The
  `st.lane_enters` contract asks a rule to take lanes first. Writing that guard needs `st.lane`,
  which the node does not claim. I filed this as a doubt in `node_report.json`.
- Witnesses' `setMembers`: one small rule requiring a halt of a road user that occupies a railway
  crossing. It holds only in branch_4, so in every other witness `requiredBy` is decided false.
- No narrowing declared.

## Witnesses
These are the planned eight, plus branch_3 to branch_8:
- branch_3: closest-approach conflict.
- branch_4: requiredBy.
- branch_5: police officer.
- branch_6: stop sign with a stop line.
- branch_7: red signal with a crosswalk.
- branch_8: stop sign near the intersection.

Each exception limb is the only one that holds in its own witness.

## Why I finished
The gate returned OK. The doubt on s8 and the rule-set note are in `node_report.json` for review.
