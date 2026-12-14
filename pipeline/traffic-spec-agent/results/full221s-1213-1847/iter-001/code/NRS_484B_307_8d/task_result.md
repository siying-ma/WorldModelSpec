# NRS_484B_307_8d — task result

**Final verdict: OK** (11 witnesses, 20 names, composes nothing).

## Gate runs

1. Skeleton (uncounted, twice: once before writing anything, once by mistake): `DECLARATION_MISMATCH`, because the skeleton had no case and `permission := false`.
2. Rule written, witness file still the skeleton: `CHECK_FAIL`. The carrier `o2` of p15's traffic was quantified over `travel_region` and taken from `u`'s occupancy without the lane-first guard. I added `st_lane o2 ∨ ¬∃ lane l2. rel_occupies u l2 ∧ st_lane_enters l2 x`. I also added witness branch_8 so the guard's inner leaves are exercised.
3. Rule and 11 witnesses: **OK**.

## How the rule is written

This is a permission, so `obligation := .tt`, `permission := true`, and every condition goes in the applicability. The case `proceed_after_two_cycles` (`permits`, `when := .tt`) shows the act: s enters an intersection, and its heading change stays below `p.u_turn_heading_min` while it is in it.

- **p05:** an `or` of the five admitted aggregates plus `ru_trimobile`.
- **p06:** `drv_position_enters_region s x`, with x quantified over `intersection`. "Straight, right or left" is read while s stays in x from the entry (`until` over `rel_occupies s x`):
  - `|drv_motion_heading_change_since_entry|` (step `p.heading_since_step_carla_scene_graph`) never reaches `p.u_turn_heading_min`.
  - Either it never reaches `p.turn_heading_min` (straight), or `asm.no_turn_prohibiting_device` (p11) holds.
- **p02:** carrier c is quantified over `travel_region` with `st_lane_enters c x`. The `st.lane_enters` lane-first guard sits inside the halt formula. A head h with `dev_governs h c` shows steady red alone: `circular_red` and none of the 16 arrow indications.
- **"Having occupied c at the observation before":** every observation from the start of the halt to the entry has s on c or in x, so the observation just before the entry (s not yet in x) has s on c.
- **p04 (the halt):** s at rest (`drv_motion_at_rest`, `p.halt_speed_tolerance`) on c, at the required place, which is checked in order:
  - the stop line marking c; or else
  - the crosswalk marking c; or else
  - x itself (the entrance end).

  "At the place" means within `p.stop_point_tolerance` (`st_region_geometry_distance`) and not past it (`prim_region_offset_along s · c ≥ 0`). The halt has to begin under the steady red alone: a rise of the halt formula at which h shows it. h must keep showing it at every observation until the entry (`since`); that also covers p09.
- **p08:** `count` of the rises of "a head governing another carrier o into x (o ≠ c) shows circular_green", counted from the start of the latest run of the halt, must be `gt 2`. The literal 2 is `twoCycles : Nat`.
- **p13–p15:** there must be no observation, from the entry while s is in x, at which a road user u is in conflict with s. Conflict means either:
  - u is a pedestrian (aggregate) and the centres approach within `p.pedestrian_crossing_conflict_horizon` to below `p.pedestrian_crossing_conflict_clearance`; or
  - u is traffic (aggregate), u ≠ s, u is under a green display (some carrier o2 into x is governed by a head showing circular_green or a green arrow, and u occupies o2 lane-first or occupies x), and the centres approach within `p.conflict_horizon` to below `p.conflict_clearance`.

## Choices the node left open

- **p15, "occupying x or an approach carrier into it whose head displays a green":** I wrote it as some carrier into x having a green head, with u either on that carrier or in x. A road user inside x counts as proceeding on the green whenever any approach of x shows one.
- **p08, the window for the count:** cycles are counted from the start of the halt up to the observation being judged, as the obligation says ("since s came to rest"). Rises seen after s has driven off, but before it enters, are also counted.
- **p02, "steady red alone":** I read this as circular_red with no arrow of any colour or direction lit, as the justification says.
- I declared no narrowings.

## Witnesses

The trace is sampled at 1 s during the halt (three cross-green cycles) and at 50 ms from drive-off through the passage, as the heading-change step requires.

| Witness | Expected | Situation |
|---|---|---|
| permit | compliant | motorcycle, stop line |
| idle | not applicable | own head green |
| blind | unknown | `dev.traffic_signal` masked |
| branch_1 | compliant | moped, crosswalk only |
| branch_2 | compliant | e-scooter, no mark, entrance end |
| branch_3 | compliant | trimobile, right turn, assumption declared |
| branch_4 | compliant | bicycle on a bicycle-lane approach over a slip lane |
| branch_5 | not applicable | pedestrian conflict |
| branch_6 | not applicable | car on the green cross lane |
| branch_7 | not applicable | car in x under the cross green |
| branch_8 | not applicable | cyclist on the green cross bicycle lane over a slip lane |

## Why I finished

The gate returned OK on the third counted run. The doubts I could not settle (the p15 and p08 readings above, and the observation-before structure for p02) are in `node_report.json`.
