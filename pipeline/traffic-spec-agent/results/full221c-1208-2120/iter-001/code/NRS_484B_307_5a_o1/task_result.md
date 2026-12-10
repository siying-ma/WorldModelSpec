# NRS_484B_307_5a_o1 — task result

**Final verdict: OK** (7 witnesses, 11 names, composes nothing).

## Gate runs
1. (uncounted) Skeleton unchanged → `UNUSED_CLAIM`. I started this run by mistake while meaning to read Core files. Nothing changed.
2. (uncounted) The same mistake again → `UNUSED_CLAIM` on the unchanged skeleton.
3. (first counted run) Rule and witnesses written → **OK**.

## How the rule is written
- **Class (s1):** `ru_aggregate s "DEF-NRS-484A-285::traffic" ∧ ru_aggregate s "DEF-NRS-484A-320::vehicle"`. "Vehicular traffic" means traffic that is a vehicle, so the two are joined with "and".
- **Signal (t1):** `existsDevice traffic_signal h`. `h` shows `green_arrow(straight)` and none of the other 22 spellings of the signal-indication enumeration. That is how "alone / no other state" is written.
- **Facing (c1):** at one observation, `existsRegion travel_region c`: `rel_occupies s c ∧ ¬ st_intersection c ∧ st_lane_enters c x ∧ ∃h (dev_governs h c ∧ arrow alone)`.
- **Latest entry, or the observation before it:** `since (¬ enters(s,x)) (enters(s,x) ∧ (F ∨ rises ¬F))`, where `F` is the facing formula. Here `rises ¬F` at the entry means F failed at the entry and held at the observation before. This states "at the entry or the observation before it" exactly, without a window.
- **Applicability:** `existsRegion intersection x (leaves_region(s,x) ∧ <latest-entry selection>)`.
- **Obligation:** `forallRegion intersection x (<same whole selection> → |heading_change_since_entry(s,x; p.heading_since_step_carla_scene_graph)| < p.turn_heading_min)`.
- No narrowings of my own. The record's narrowing on o1 is not restated.

## Witnesses
The approach lane enters a 30 m square intersection. The car is sampled every 50 ms. It enters at k=26, and either turns right with a yaw rate of -90 °/s for 1 s (heading change ≈ -90°) or drives straight (0°).
- forbid: violated
- permit: compliant
- idle (circular_green): not applicable
- blind (`kin.yaw_rate` masked): unknown
- branch_1: the arrow with a circular red beside it, so not alone → not applicable
- branch_2: the head governs only the intersection, not the approach lane → not applicable
- branch_3: the arrow is shown only at the observation before the entry, then a circular red → violated. This exercises the "or the observation before it" limb.

## Choices the node left open
- "No other state" includes the enumeration's `unknown` spelling. A head reported as showing the arrow together with `unknown` therefore reads as not alone, which is not applicable rather than unknown. This is recorded as a doubt in `node_report.json`.

## Why I finished
The gate returned OK on the first counted run.
