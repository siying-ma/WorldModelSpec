# NRS_484B_307_9b — task result

**Final verdict: OK** (17 witnesses, 24 names, composes nothing).

## Gate runs
1. Skeleton, uncounted: `DECLARATION_MISMATCH`, because the skeleton had no `cases` and `permission` was false. I ran it once more by mistake while the files were still identical to the skeleton; that run was also uncounted.
2. Counted run 1 (the only counted run): **OK**, on the rule and witnesses as described below.

## How the rule is written
- **Class (k2/k9):** `s` is a member of one of the five admitted aggregates (`ru_aggregate`), or `ru_trimobile`.
- **Carrier (k3):** `c` ranges over `travel_region` and must enter `x` (`st_lane_enters`). The st.lane_enters guard also applies: `c` is a lane, or no lane `s` occupies enters `x`. The heads facing `s` are the ones that govern `c`.
- **Signal (k1/k9):** a head governing `c` shows `circular_red` and a green arrow (left or right), and no head governing `c` shows `circular_green`. This holds at every observation of the wait, which is how "does not change" is read.
- **Place (k5–k7):** the stop line marking `c`. Where there is none, the crosswalk marking `c`. Where there is neither, `x` itself. "Before" the place means:
  - `s`'s footprint does not overlap it;
  - `prim_region_offset_along(s, r, c)` > 0;
  - `st_region_geometry_distance` ≤ `p.stop_point_tolerance`.
- **Wait (k8):** `waiting` (at rest on `c` with the signal held) has held since an observation where `s` was halted at the place. The rises of a green on a head governing another carrier entering `x` (one `s` does not occupy), counted since the wait began, number more than the literal 2 (`.count … .gt 2`).
- **Proceeding (k4):** `s` is moving now, and has been at every observation since the end of the wait (`since`). Moving means on `c` and not at rest, or in `x`.
  - In `x`, `s` must have entered `x` (`drv_position_enters_region`, checked with `since tt` before the heading change is read).
  - Its `drv_motion_heading_change_since_entry` (step `p.heading_since_step_carla_scene_graph`) must not reach `p.turn_heading_min` toward the arrow.
- **Prohibiting sign (k10):** a turn of at least `p.turn_heading_min` opposite the arrow is excluded only where a `no_right_turn` / `no_left_turn` regulatory sign governs `c` and its conditions hold.
- **Yielding (k11–k15):** there is no conflict with:
  - a pedestrian overlapping a crosswalk that marks the entrance of a carrier entering `x`;
  - other traffic overlapping `x`.

  A conflict is: the two approach within the horizon, the closest-approach distance is below the clearance, and `s` is neither at rest nor decelerating at least `p.conflict_response_deceleration`. Pedestrians use the pedestrian horizon and clearance parameters; other traffic uses `p.conflict_*`.
- **Permission:** `permission := true`, `obligation := .tt`. Case `proceed_after_two_cycles` (permits): `shown = ¬at_rest(s)`, `when = tt`.

## Choices the node left open
- **Direction for the turn test.** The arrow direction used for the turn test is the green arrow that a head governing `c` showed at the last wait observation or later (`since moving (arrow shown)`). Left and right are written as two conditions, each applying only where its arrow was shown. During the wait, the signal condition accepts either arrow. So the rule does not require the same arrow at every wait observation. This is noted as a doubt.
- **No narrowings declared.** Every span is carried as the record maps it.

## Witnesses
The planned scenarios are `permit`, `idle` and `blind`. I added branch_1 to branch_14 so every leaf is exercised:
- place variants: crosswalk, intersection edge, and a halt too far from the place;
- a roadway approach segment as the carrier;
- a trimobile subject;
- only two cross-street green cycles;
- turns: opposite the arrow with and without a prohibiting sign (left and right arrows), toward the arrow, and straight under a right arrow;
- conflicts: with a pedestrian, with a car, and with a car while `s` brakes.

All witnesses judge the last observation (window 2750–2750 ms), except `idle`, which judges the whole trace.

## Why I finished
The gate returned OK. Doubts I could not settle are in `node_report.json`.
