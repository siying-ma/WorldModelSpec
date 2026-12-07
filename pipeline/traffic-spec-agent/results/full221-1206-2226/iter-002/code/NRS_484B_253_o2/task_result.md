# NRS_484B_253_o2 — task result

**Final verdict: OK** (gate run 1 of 6: `OK — 7 witnesses, 13 names, composes NRS_484B_413_2`).

## Gate runs
1. `OK`. Before that run, I wrote the rule and seven witnesses (forbid, permit, idle, blind, branch_1–3). After it, I only extended the rule file's header comment; no formula changed.

## How the rule is written
- **Applicability (t2):** s enters an intersection x (`drv_position_enters_region`) through a travel region c, where c is an approach to x (`st_lane_enters c x`). The phrase "the carrier it occupied at the observation before" is written as `since(occ s x, occ s c ∧ ¬occ s x)`. Because s enters x at this observation, the `since` can only be anchored at the observation before.
- **Obligation:** for every (x, c) selected as in the applicability (the selection is restated in full; the duty is owed through every selected carrier, as the `st.lane_enters` contract requires), no road user v makes all of the following true at once:
  - v ≠ s, and v is a vehicle under `ru_aggregate` DEF-NRS-484A-320::vehicle.
  - v occupies x now and did not just enter it, so it was in x at the observation before.
  - v's entry carrier cv is `since(occ v x, occ v cv ∧ ¬occ v x)`; cv is an approach to x, and the dot product of the lane directions of cv and c is below −p.oncoming_heading_tolerance.
  - v showed a left signal (indicator or arm signal) at some observation since it came onto cv.
  - v complies with NRS_484B_413_2 at this observation.
  - v is not at rest, and its yaw rate is above p.yaw_rate_resolution.
  - The closest approach of s and v falls within p.conflict_horizon, at a centre distance below p.conflict_clearance.

## Choices the node left open
- **"At some observation since it came onto that carrier" (sg):** split into two stretches that together cover every observation from v's coming onto cv until now:
  - v's latest run on cv, up to the observation before its entry into x;
  - v's stay in x since that entry.
- **Lane directions:** read with the "x"/"y" component selectors of `st_lane_direction`, which Core normalises to unit vectors.
- **Narrowings:** none declared; every reading follows the record.

## Witnesses
All witnesses use 5 instants 50 ms apart. A short step keeps the composed rule's heading integration within its sampling step. v's heading change after entering is about 0.5°, so NRS_484B_413_2 is not engaged for v and counts as complied with.
- **forbid (violated):** v shows its left indicator only while inside x.
- **permit (compliant):** s is alone.
- **idle (not applicable):** s stays on its approach lane and never reaches x.
- **blind (unknown):** as forbid, with `kin.yaw_rate` masked.
- **branch_1 (violated):** v's indicator shows only on its approach lane.
- **branch_2 (violated):** v gives an arm signal only on its approach lane.
- **branch_3 (violated):** v gives an arm signal only inside x.

branch_1 to branch_3 make sure each signal leaf, in each of the two stretches, decides some witness.

## Why I finished
The gate returned OK, and no doubt about the node's mapping remains open.
