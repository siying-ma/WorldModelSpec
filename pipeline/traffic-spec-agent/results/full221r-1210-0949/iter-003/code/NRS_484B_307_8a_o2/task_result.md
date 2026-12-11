# NRS_484B_307_8a_o2 — task result

**Final verdict: OK** (12 witnesses, 10 names, composes NRS_484B_307_8c, NRS_484B_307_8d)

## Gate runs
1. Skeleton, unchanged (not counted): CHECK_FAIL — neither exception composition was read.
2. WITNESS_FAIL — `blind` came out unknown for `aggregate_unresolved:DEF-NRS-484A-135::motorcycle`
   (the class of NRS_484B_307_8d), not for the masked `dev.traffic_signal`. The subject was a
   `motor_vehicle`. Changed it to `truck`.
3. WITNESS_FAIL — same result: under the run's reading, a truck also leaves the motorcycle aggregate
   unresolved. Changed the subject to `trailer`, which is in both the traffic and vehicle aggregates
   and decidedly outside 8d's classes.
4. VACUOUS — no witness exercised three leaves: the `dev_governs e c` in "no head governing c shows
   another state", and the two leaves of the guard for a non-lane carrier. Added `branch_1`
   (a second head shows green but governs only the opposite approach: violated), `branch_2`
   (the lane's head shows a green right arrow beside the red: not applicable) and `branch_3`
   (the approach carrier is a roadway segment entering the intersection; a lane s occupies enters
   none; another lane enters it but s isn't on it: violated).
5. **OK**.

4 of the 6 counted runs used.

## How the rule is written
- Class: `ru_aggregate s "DEF-NRS-484A-285::traffic"` ∧ `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- e1/e7, steady red alone governing carrier c: some `traffic_signal` device governing c shows
  `circular_red`, and every `traffic_signal` device governing c shows none of the other states
  (every other spelling of `SignalIndication`, with arrows in all four directions).
- e3: an intersection x and a carrier c that s occupies, with `st_lane_enters c x`. c is a lane, or
  a `travel_region` of another kind only where no lane that s occupies enters x (the
  `st.lane_enters` contract's guard). This is written as two quantifier branches.
- History: `since (occupies s c ∧ redAlone c) (at_rest s ∧ occupies s c ∧ ¬occupies s x ∧ redAlone c)`,
  together with `redAlone c` at the observation.
- e5/e8: `.not (.ruleCase "NRS_484B_307_8d" "proceed_after_two_cycles" [("s","s")])` and
  `.not (.ruleCase "NRS_484B_307_8c" "turn_on_red" [("s","s")])` in the applicability.
- e6, the obligation: `drv_motion_at_rest s [p.halt_speed_tolerance]`.
- Case `remain_stopped_on_red` (requires halt): `shown` = at rest. `when = .tt`, because the record's
  situation is the applicability itself, exceptions included. Purpose: `deviceInstruction`.

## Choices the node left open
- No reading narrowed a span, so `narrowings` is empty.
- Witness choice: the subject is a `trailer`, not the "car" in the narratives. Any motor-vehicle
  class leaves 8d's motorcycle aggregate unresolved under this run's reading, so the 8d exception
  stays unknown wherever its applicability isn't otherwise decided false. That would have made
  `blind` unknown for the wrong reason.
- Witness choice: the lane is the second of three in its direction. That way neither limb of 8c
  (rightmost lane, or leftmost lane of a one-way roadway) can hold, and the 8c exception is
  decided false while s moves.
- The stop controls keep s on the lane throughout `halt`/`drive`/`creep`, so the case holds alike
  in all three. In `drive`, the front of s reaches into the intersection on the last sample.

## Why I finished
The gate returned OK. A doubt about the 8d exception's unresolved aggregate is recorded in
`node_report.json`.
