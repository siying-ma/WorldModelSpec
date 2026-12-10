# NRS_484B_250_1 — task result

**Final verdict: OK** (gate run 4 of 6): 19 witnesses, composes nothing; no_effect 1 and 2 were checked on their target and node witnesses.

## Gate runs
1. **WITNESS_FAIL** on branch_2..6. The trace lint refused the opposed-approach traces because the heading of track 2 stayed fixed while its yaw rate implied a turn. Fix: the straight opposed vehicle now has yaw rate 0 and a constant heading. The turning one (branch_4) gets a heading that rotates by an exact rational rotation of 3° per 50 ms (tan 1.5° ≈ 0.026186), at 60 deg/s, with positions integrated along it.
2. **VACUOUS**:
   - The `st_lane_enters` leaf in s's lanes-first guard, in both the applicability and the obligation.
   - The obligation's repeated s6 control test: `st_lane_enters g x`, `dev_traffic_signal_uncovered`, and the three `dev_governs` leaves.

   Fix: added branch_8, where s's lane c1 is recorded as entering no intersection and the roadway segment beneath it enters x. Also added branch_9, 10 and 11: s rides astride c1 and lane c6, which enters a second, uncontrolled intersection x2. So the rule applies while s enters x, and x is controlled by a stop sign on c1, an uncovered signal head on x, or a yield sign on c1.
3. **WITNESS_FAIL** on branch_10 (unknown, absent `st_lane_enters`). The cause is a real formula defect. An intersection is a travel region, but it has no entrance record, so `st_lane_enters(x', x)` is unknown. That meant a device governing another intersection made the control test unknown. Fix: the "carrier entering x" limb now excludes intersections: `¬∃ intersection gi. same gi g` ∧ `st_lane_enters g x`.
4. **OK**. After that I only edited header comments.

## Choices the node left open
- **s7–s10 placement.** I wrote the exception per protected vehicle o, inside the obligation (`¬excepted` in o's conflict), because the record's obligation says so ("An o is excepted (the duty does not apply toward it)"). The skeleton comment suggested putting it negated in the applicability. That cannot work for no_effect_1_node, which expects compliant with no other vehicle.
- **Lanes first for o's carrier c2.** The record only says "a carrier c2 that enters x". I take c2 lanes first, as the `st.lane_enters` contract requires of any rule that ranges a carrier over `st.travel_region`. I declared no narrowing, because the contract dictates this.
- **s6, carrier limb.** It is one travel-region quantifier: `same g x ∨ (g no intersection ∧ st_lane_enters g x)`. The intersection exclusion is explained above.
- **Rule 3c.** The obligation selects x and c again: intersection kind, lanes-first carrier, and s6 negated for each x. The duty is owed through every carrier selected this way.
- **"Entered at an earlier observation".** Written as `¬drv_position_enters_region o x` now, together with `since (occ o x) (enters o x ∧ occ o c2 ∧ guard)`.

## Why I finished
The gate returned OK. I wrote `node_report.json` with the doubts that remain open.
