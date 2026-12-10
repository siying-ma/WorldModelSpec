# LVMC_11_12_070_A_o2 — task result

**Final verdict: OK** (11 witnesses, composes nothing).

## Gate runs
1. (skeleton, uncounted) `UNUSED_CLAIM` — the skeleton's placeholders.
2. (skeleton, uncounted) same, run by mistake before editing.
3. `VACUOUS` — obligation leaf `st_lane_enters cl x` (the lanes-first guard re-stated in the
   obligation) moved no witness. Changes: added `branch_6` (two crossing priority ways; s on one,
   over a roadway whose way and entrance are unrecorded, oncoming vehicle on its own way: the guard
   keeps the selection for that way decided-false, so compliant, not unknown) and `branch_7` (s waits
   at rest at the entrance while v approaches closely: compliant, exercising the entry event).
   Removed the `¬st_intersection` test from s's carrier selection (redundant there: x lies on h, so
   `¬on_way c h` already excludes it).
4. `OK`.
5. `OK` — re-run after a comment-only change to the witness header (it describes branch_6 and branch_7).

## Rule as written
- Class: `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- Applicability: ∃ intersection x, ∃ highway h: `st_on_way x h` ∧ `drv_road_priority_way_at x h` ∧
  s occupies a carrier entering x not lying on h, lanes first (a lane; or, only where no lane s
  occupies enters x, another travel region).
- Obligation: ∀ intersection x, ∀ highway h: (the same whole selection ∧ `drv_position_enters_region s x`)
  → no road user v ≠ s of the vehicle aggregate with (a) `occ v x ∧ since (occ v x) (v occupies a
  carrier on h entering x)` or (b) v occupies a carrier on h entering x and
  `st_region_geometry_distance v x < kin_speed v × p.yield_critical_gap`.

## Choices the node left open
- Carrier c' of a8/a10 ranges over travel regions that are not intersections (`st_intersection`):
  the intersection x is a travel region lying on h with no entrance record, and would otherwise make
  every v inside x unknown (branch_3 exercises this). Recorded as a doubt in `node_report.json`.
- The obligation quantifies over every selected (x, h) (`forallRegion`), as the record's "x, h and c
  re-bound with the whole selection" requires.
- Witnesses use `window := (0, 2000)` (the whole three-observation trace), since the rule looks back
  (`since`, the entry event).
- No narrowings declared.

## Why I finished
The gate returned `OK`. Two doubts (the intersection exclusion on c'; two crossing priority ways
each counting as the other's through highway) are in `node_report.json` for review.
