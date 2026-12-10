# NRS_484B_307_4a_o1 — task result

**Final verdict: OK** (9 witnesses, 11 names, composes nothing).

## Gate runs
1. (uncounted, skeleton unchanged) `UNUSED_CLAIM` on every claimed name — expected for the skeleton.
2. (uncounted, skeleton unchanged) the same run repeated by mistake; no change.
3. (counted, 1 of 6) **OK** after writing the rule and nine witnesses.

## How the rule is written
- **s1 (class):** `ru_aggregate s "DEF-NRS-484A-285::traffic"` ∧ `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- **Applicability:** ∃ intersection x, ∃ travel_region c, ∃ traffic_signal h: `s` leaves x now
  (`drv_position_leaves_region`), and `since (¬ enters x) (enters x ∧ (A ∨ rises ¬A))`, where
  A = `rel_occupies s c` ∧ c is no intersection (`¬ ∃ intersection y. same y c`) ∧
  `st_lane_enters c x` ∧ `dev_governs h c` ∧ the arrow condition. The arrow condition is that h
  shows `green_arrow(d)` for d ∈ {left, right, u_turn} and none of the other 25 indication
  spellings, written as one negated disjunction. `A ∨ rises ¬A` at the entry is exactly "A at the
  entry, or at the observation before it".
- **Obligation:** ∀ x, c, h (the same quantifier kinds): for each d, the whole selection with that
  d ⇒ the heading change since the entry into x (`drv_motion_heading_change_since_entry s x`, step
  `p.heading_since_step_carla_scene_graph`) is ≥ `p.turn_heading_min` (left), ≤ −`p.turn_heading_min`
  (right), or ≥ `p.u_turn_heading_min` (u_turn).
- **Narrowings:** none of my own. The record's narrowing on o1 is not restated.

## Choices the node left open
- **"No other state":** I counted every other indication of the enumeration as another state,
  `dark` and `unknown` included. A head reporting `unknown` beside the arrow therefore makes the
  arrow condition false rather than unknown. I filed this as a doubt in `node_report.json`.
- **"Other than an intersection":** written as "no region of kind intersection is c", using the
  claimed intersection kind with `same`.

## Witnesses
The scenes are sampled every 50 ms. Car 1 approaches on lane 2, which is governed by head 10 and
recorded as entering intersection 1.
- forbid (violated): green left arrow alone; the car goes straight.
- permit (compliant): green left arrow alone; the car turns left, +90°.
- idle (not applicable): circular green alone; the car goes straight.
- blind (unknown): forbid with `kin.yaw_rate` masked.
- branch_1 (violated): green right arrow alone; the car goes straight.
- branch_2 (compliant): green right arrow alone; the car turns right, −90°.
- branch_3 (violated): green U-turn arrow alone; the car turns only +90°.
- branch_4 (not applicable): green left arrow with circular red, so the arrow is not alone.
- branch_5 (violated): the approach lane ends 4.4 m before the intersection. At the entry the car
  no longer overlaps the lane, but it did at the observation before (the "or the observation
  before it" limb).

## Why I finished
The gate returned OK on the first counted run. One reading doubt is left open and recorded in
`node_report.json`.
