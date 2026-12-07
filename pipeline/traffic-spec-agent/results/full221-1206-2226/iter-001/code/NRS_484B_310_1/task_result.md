# NRS_484B_310_1 — task result

**Final verdict: OK** (9 witnesses, 16 names, composes nothing), after 2 of 6 gate runs.

## Gate runs
1. `UNUSED_CLAIM drv_motion_at_rest`. The concept was reached only through
   `drv.position.halted_short_of_entrance_mark`, which calls it. The fix was to write the halt as
   `drv_motion_at_rest s ∧ drv_position_halted_short_of_entrance_mark s c x`. By its contract the
   second implies the first, so the conjunction means the same thing.
2. `OK`.

## How the rule is written
- **Class (f2, f4):** `ru_aggregate s "DEF-NRS-484A-285::traffic"` ∧ `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- **Applicability (f1, f3, entry):** ∃ intersection `x`, ∃ travel region `c`: `drv_position_enters_region s x`
  ∧ `rises (occupies s x ∨ ¬occupies s c)` ∧ `st_lane_enters c x` ∧ ∃ traffic signal `d`:
  `dev_governs d c` ∧ `dev_traffic_signal_shows d flashing_red`.
  - The language has no "previous observation" operator, so "occupied c at the observation
    before" is written as that rise. Given the entry, it holds exactly when s occupied c at the
    observation before.
- **Obligation (f5):** ∀ `x`, ∀ `c`: if the same selection holds (rule 3c), then `rises (¬S)`, where
  `S = since (¬Start ∧ ¬EntryC) H`.
  - At the entry `S` is decided false, because H fails on x and EntryC holds. So `rises (¬S)` is `S`
    at the observation before.
  - That means a halt at an observation no earlier than whichever is later: the approach start or
    the previous entry through c.
  - If neither bound is in the recording, `since` reads from the first observation. With no halt
    recorded, the result is violated.
  - `Start` is s on c and outside the zone of every stop line and every crosswalk recorded as
    marking c. "Outside the zone" means off the mark, `prim_region_offset_along > 0`, and
    `st_region_geometry_distance > p.stop_point_tolerance`. Where no mark of c is recorded,
    `Start` also requires s to be outside the same zone at x's edge.
  - `EntryC` is `enters_region s x` ∧ the same rise as in the applicability.
- `purposes := [.deviceInstruction]`, as the node declares.
- No narrowings: I made no choice that the record left open.

## Witnesses
- The nine witnesses are forbid, permit, idle, blind, history_boundary, purpose on/off, and two
  extra `branch_n` witnesses.
- **`branch_1`:** halt at the stop line, back up beyond the zone, then enter without halting
  (violated). This exercises the approach-start leaves for a mark.
- **`branch_2`:** no mark; halt at x's edge, back up, then enter without halting (violated). This
  exercises the x's-edge leaves.
- **Blind setup:** the stop line is 7.5 m short of x, which keeps x's edge out of the 5 m
  tolerance. With the line's association masked, H is undecided, so the verdict is unknown.

## Why I finished
The gate returned OK. One doubt is recorded in `node_report.json`: the at_rest conjunct is
redundant and is written only because the record claims the concept separately.
