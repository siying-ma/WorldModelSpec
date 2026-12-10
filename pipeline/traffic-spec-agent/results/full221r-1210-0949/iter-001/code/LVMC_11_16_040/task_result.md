# LVMC_11_16_040 — task result

**Final verdict: OK** (10 witnesses, 17 names, composes nothing)

## Gate runs
1. Skeleton, not counted: `UNUSED_CLAIM` (every claim; nothing was written yet).
2. `VACUOUS`: applicability leaf `st_lane_enters a x` (t8). In `branch_1` the stop sign on the crossing approach also made s's way the priority way, so t7 removed the duty as well and the t8 carrier leaf changed no verdict. **Change:** `branch_1` now has a stop sign on both approaches (an all-way stop). Neither way has priority, so only t8 removes the duty.
3. `OK`.

## How the rule is written
- Class: `ru_subject s`.
- t2: `∃ x : intersection`, with `rel_occupies s x` true now.
- t3: `since (rel_occupies s x) (enters_region s x ∧ onceWithin .path (100 ft) s viewNotClear ∧ ¬through)`. This takes the latest entry into x, because leaving x breaks the run. The view is judged over the last 100 ft s travelled before that entry.
- t5: `∃ c : travel_region`, `rel_occupies s c ∧ st_sight_distance c < st_region_geometry_distance s x`.
- t6: `∃ h : highway`, `st_on_way x h ∧ st_sight_along_way s h < 100 ft`.
- t7: negated and read at the entry observation, inside the `since`. Some travel region k that s occupies enters x. It is taken lanes first: k is a lane (`∃ lane l, same l k`), or no lane s occupies enters x. k lies on a highway h2 with `drv_road_priority_way_at x h2`.
- t8: negated and read at the judged observation. Either `drv_control_stop_go_signal_operating x`, or some travel region a with `st_lane_enters a x` is a `drv_road_yield_controlled_carrier`.
- t1: obligation `kin_speed s ≤ 15 mph`.
- No narrowings are declared, and no parameters are used.

## Choices the node left open
- **t5, which region's sight distance is "at s":** Core keeps `st.sight_distance` on regions. I read "at s" as the sight distance of a travel region s occupies, and some such region being short is enough. This is a condition span, so it cannot be declared as a narrowing. It is filed as a doubt in `node_report.json`.
- **When t7 and t8 are read:** t7 at the entry observation and t8 at the judged observation, as the record's applicability text says.
- **Overlap between t7 and t8:** `drv.road.priority_way_at` requires some yield-controlled approach. So whenever t7 holds at an observation, t8's yield limb holds there too. t7 only changes a verdict where the devices change between the entry and the judged observation. `branch_3` and `branch_6` show this with heads that flash at entry and then go dark. This follows from the record, so I did not report it as a defect, but the reviewer may want to know that t7 is mostly redundant with t8.

## Witnesses
- The planned ones are `forbid`, `permit`, `idle`, `blind`, `branch_1` (now an all-way stop) and `branch_2` (stop-and-go head).
- I added four:
  - `branch_3` (n/a): through street on a lane, with the heads going dark after entry.
  - `branch_4` (violated): the sight-distance limb of t5.
  - `branch_5` (violated): s enters below the limit and speeds up inside x, which exercises the continuing `since` run.
  - `branch_6` (n/a): through street on an unmarked roadway segment while the body touches a lane that enters no intersection, which exercises the lanes-first guard.

## Why I finished
The gate returned OK. One doubt remains open, on t5, and is recorded in `node_report.json`.
