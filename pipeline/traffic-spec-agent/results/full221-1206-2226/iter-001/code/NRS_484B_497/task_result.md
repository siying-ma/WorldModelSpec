# NRS_484B_497 — task result

**Final verdict: OK** (15 witnesses, 21 names, composes nothing). Used 4 of the 6 gate runs.

## Gate runs
1. `BUILD_FAIL` at witness line 69 ("Application type mismatch"). I first suspected a name clash or the subject literal, so I renamed the helper `vehicle` to `egoCar` and typed the subject id.
2. `BUILD_FAIL`, same line. I split the `Build.scene` call over several lines to find the failing argument.
3. `BUILD_FAIL` at line 71, the users list. The real cause was that the call to `egoCar` was missing its `speed` argument. I added `Units.metresPerSecond 0`.
4. `OK`.

## How the rule is written
- **Class (x4):** `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- **Applicability:**
  - **x2:** `ru_subject s`.
  - **x1:** there is a one-way roadway `w` that s's footprint overlaps (`rel_occupies`), lying on a highway `h` (`st_on_way`). It is "laned" when some lane `l` on `h` has a recorded left or right neighbour `l2` (`st_lane_adjacency l left|right l2`).
  - **x5:** `d` is `w`'s designated direction (`st_lane_direction`). For each road edge on `h`, take the cross product of `d` with the vector from s's position (`kin_position`) to the edge's reference point (`st_region_geometry`). A positive value puts the edge on the left, a negative one on the right. s is on the left-hand side when some left edge is nearer to s's body (`st_region_geometry_distance`) than every right edge.
  - **x6 (`lifts_duty`, negated):** either a regulatory sign `d` with code `parking_permitted`, whose conditions hold for s (`prim_conditions_hold`), governs a travel region s overlaps; or s overlaps a parking space whose designation is `general`.
- **Obligation (x3):** `not (drv_motion_standing s [p.halt_speed_tolerance])`.
- **Purposes:** `[.standingOrParking]`, as the node declares.

## Choices left open
None that needed a narrowing. Every span is written exactly as the node maps it, so `narrowings` is empty.

## Witnesses
- **Planned:** the 9 scenarios the node plans: forbid, permit, idle, blind, the purpose pair, and branches 1–3.
- **Added (branch 4–9), so that each condition in the rule changes at least one witness's verdict:**
  - **branch_4:** only the right neighbour is recorded.
  - **branch_5:** only the left neighbour is recorded.
  - **branch_6:** s stands in a disabled parking space.
  - **branch_7:** a `parking_permitted` sign whose class condition (bus) does not hold for s.
  - **branch_8:** a `one_way` sign governs `w`.
  - **branch_9:** a `parking_permitted` sign governs only the other lane.

  All of branches 4–9 expect `violated`.

## Doubt
On x1, the record reads "laned" from any lane lying on the same highway `h`, not from lanes inside the one-way roadway `w`. I wrote it that way; see `node_report.json`.

## Why I finished
The gate returned `OK`, and every span is written as the node maps it.
