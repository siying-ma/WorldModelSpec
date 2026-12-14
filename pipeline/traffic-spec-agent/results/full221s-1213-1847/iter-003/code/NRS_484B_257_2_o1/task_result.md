# NRS_484B_257_2_o1 — task result

**Final verdict: OK** (22 witnesses; no_effect 1 and 2 checked; 1 coder narrowing).

## Gate runs
1. (uncounted) skeleton as written → UNUSED_CLAIM (expected: placeholders).
2. (uncounted, accidental re-run of the unchanged skeleton) → same UNUSED_CLAIM.
3. (counted, run 1 of 6) full rule + 22 witnesses → **OK**. Nothing changed after it.

## How the rule is written
- **Class (t04):** `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- **Applicability:** not (a `human_direction` device with role police_officer governs a travel region s occupies, s being `DEF-NRS-484A-285::traffic`) (t01, lifts_duty) ∧ ∃ intersection x: `drv_position_enters_region s x` (t07) ∧ ¬`drv_control_stop_go_signal_operating x` (t02) ∧ ∀ highway h ¬`drv_road_priority_way_at x h` (t09) ∧ at the observation before the entry, ∃ travel region c: s occupies c, `st_lane_enters c x`, lanes first (c is a lane, or s occupies no lane entering x), and a stop or yield sign governs c (t08).
- **"At the observation before":** Core has no `previous` operator. I wrote `since (occ s x) (¬occ s x ∧ φ)`. At the entry instant (s in x now and not at the observation before), this is exactly φ at the previous observation.
- **Obligation (t05):** selects x again with the whole selection (entry, no stop-and-go signal, no through highway; rule 3c). Then, at the observation before the entry, for **every** sign-governed approach carrier c (the duty is owed through each), the act must be at the place:
  - **Place:** a pavement stop line marking c (`st_stop_line_marked_by … pavement`, `st_entrance_of`). Where c has none, a crosswalk marking c. Where c has neither, the intersection x itself. For the crosswalk and for x, the act counts only where s does not overlap the place.
  - **Act:** body-to-place distance (`st_region_geometry_distance`) ≤ p.stop_point_tolerance, and `prim_region_offset_along s P c` ≥ 0. The motion is `drv_motion_at_rest` (p.halt_speed_tolerance), or — where no stop sign governs c — `kin_accel_longitudinal` < −p.deceleration_resolution.
  - **History bound:** `since (¬start) act`. Here `start` is the approach start (s on c, offset > 0 and distance > tolerance) or a previous entry of s into x. Nothing else ends the search, and only the recording is read.

## Choices the node left open
- **"Only a yield sign governs c"** is written as "no stop sign governs c". Inside the obligation's own selection (c is governed by a stop or a yield sign), this is the same condition. It uses one device leaf instead of two.
- **Several pavement stop lines (or crosswalks) recorded as marking c:** an act at any one of them counts. This is declared as a `reading` narrowing on t05.
- **Witnesses:** I added branches 3–13 so that every leaf moves a decided witness under the gate's tt/ff mutation check:
  - an act at the line, at the crosswalk and at the intersection edge under a yield sign;
  - a "reverse out of the zone" approach-start case for each of the three places;
  - overruns past the stop line and onto the crosswalk, where the next place would have been met;
  - a rolling stop under a stop sign;
  - cruising under a yield sign;
  - a police officer directing traffic;
  - an approach carrier written as a directed roadway segment.

## Why I finished
The gate returned OK on the first counted run. I have no open doubt about how the record maps the spans, so I wrote no `node_report.json`.
