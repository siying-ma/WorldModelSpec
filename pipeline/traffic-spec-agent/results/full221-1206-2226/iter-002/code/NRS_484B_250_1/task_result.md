# NRS_484B_250_1 — task result

**Final verdict: OK** (18 witnesses; no_effect 1 and 2 checked against `NRS_484B_250_4_o1` / `_o2`).

## Gate runs
1. Skeleton, unchanged → `UNUSED_CLAIM`. This run was not counted against the budget.
2. First full rule and witnesses → `CHECK_FAIL`. I had written "occupied c at the observation before" as
   `(occ ∧ ¬enters) ∨ rises(¬occ)`. The `rises(¬occ)` part is the inline body of
   `drv.position.leaves_region`, which the node does not claim.
   *Change:* rewrote it as `since (occupies u x) (occupies u r ∧ ¬occupies u x)`
   (`occupiedBeforeEntry`). This reads u's occupancy of r at the last observation before its current stay
   in x began. At s's entry that is exactly the observation before. For v it is the observation before its
   latest entry into x, which is what the record says.
3. → `WITNESS_FAIL` on branch_10. The trace lint requires the heading to follow the yaw rate, and my 90°/s
   yaw rate never changed v's heading.
   *Change:* v now turns exactly 90° left (west → south) over one 50 ms interval: yaw rate 1800°/s at that
   scene and 0 everywhere else.
4. → `OK`.

## Rule as written
- **Class of `s`:** `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- **Applicability:** there is an intersection x such that:
  - s enters x (`drv_position_enters_region`);
  - some travel region c that enters x (`st_lane_enters`) was occupied by s at the observation before the
    entry;
  - ex1 holds negated: no `traffic_signal`, `stop_sign` or `yield_sign` device governs x itself or a
    travel region entering x (`dev_governs`).
- **Obligation:** for every (x, c) that the applicability's whole selection picks out (ex1 included, per
  rule 3c), there is no user v such that:
  - v is a vehicle and is not s;
  - v occupies x now and did not enter it now;
  - some travel region e entering x was occupied by v before its latest entry;
  - no highway has both c and e on it (`st_on_way`);
  - the pair is not excepted. Excepted means the dot product of the directions of c and e is below
    −`p.oncoming_heading_tolerance`, **and** at least one of these holds:
    - s's declared `int.left_turn` at x;
    - v's turn indicator shows left;
    - v gives a left hand signal;
    - v's `drv_motion_heading_change_since_entry` into x (step `p.heading_since_step_carla_scene_graph`) is
      ≥ `p.turn_heading_min`;
  - the closest approach falls within `p.conflict_horizon`, with distance below `p.conflict_clearance`.
- **No narrowings declared.**

## Choices the node left open
- **"The observation before":** the language has no operator for it, so I wrote it with `since` as above.
  At s's entry this is exact. For v, an entry before the recording began cannot be seen, so a vehicle
  already in x at the first observation is not counted. This is recorded as a doubt.
- **Where ex2–ex4 go:** they are about the pair (s, v), which only the obligation binds. I negated them
  inside v's condition, per entry carrier e, as the record's obligation states. ex1 stays in the
  applicability and is restated in the obligation's selection.

## Witnesses
- The 8 planned witnesses.
- **branch_1** (violated): devices of all three kinds govern only a lane of a far junction. Both s and v are
  wholly inside x at entry.
- **branch_2–6** (not applicable): a signal at x; a stop sign on c; a stop sign at x; a yield sign on c; a
  yield sign at x.
- **branch_7–10** (compliant): v approaches through the opposed lane (from a different highway) and the
  pair is excepted. Each branch exercises one limb: v's left turn indicator, v's left hand signal, s's
  declared intention, or v's heading change of 90°.

## Doubts (also in `node_report.json`)
- **c:** a vehicle that entered x before the recording began comes out as compliant, not unknown.
- **ex2:** under the record's reading, ex2–ex4 can only affect a vehicle that also came "from a different
  highway", so they matter only for opposed approaches on different highways.

## Why I finished
The gate returned OK on the 4th run (3 runs counted against the budget). The rule follows the node's
elements and obligation. The two doubts are about the record's reading; they are not defects I could
resolve in Lean.
