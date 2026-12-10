# LVMC_11_20_040 — task result

**Final verdict: OK** (18 witnesses, 16 names, composes nothing).

## Gate runs
1. and 2. (uncounted, skeleton files unchanged) `DECLARATION_MISMATCH`: purposes [] ≠ ['device_instruction']. The first run was a mistaken attempt to pass `--help`, which the hook refused. The second was an accidental re-run. Both came back before any edit, and the harness did not count them.
3. `CHECK_FAIL`: `occ c ∨ rises (¬ occ c)` (meaning "occupies c here or at the previous observation") is the body of the accepted concept `drv.position.leaves_region`, which the node does not claim. I replaced it with `since (enters x) (occ c)`. At the observation of entry this is `occ c` here, or `occ c` at the observation before, where `enters x` is false. The lane guard uses the same form.
4. `VACUOUS`: applicability leaf `st_lane_enters c2 x` (the lane-first guard) moved no witness. I added `branch_11` (not applicable). In it the lane s drives in enters x and no sign governs it. The sign governs only a roadway approach segment beneath the lane. Because lanes come first, the roadway is not s's approach carrier.
5. `OK`.

## How the rule is written
- Class: `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- Applicability: there is an intersection x that s enters (`drv_position_enters_region`), through a `travel_region` c that meets four conditions:
  - s occupies c at the entry or at the observation before it;
  - `st_lane_enters c x` holds;
  - some `stop_sign` governs c;
  - c is a lane (`∃ lane c1, same c1 c`), or no lane s occupies enters x.
- Obligation: for every x and c selected the same way (the selection is written again), `rises (¬ haltFound)`. Here `haltFound = since (¬ (approachStart ∨ enters x)) (halted ∧ ¬ enters x)`.
  - At the entry, `enters x` holds, so `haltFound` is false there. Its fall therefore equals its value at the observation before: a halt that comes after the last approach start or previous entry.
  - `halted` is `drv_motion_at_rest`, plus s on c, plus s at the governing place.
  - The governing place follows the words' order: a crosswalk marking c (w6); else a pavement stop line marking c (w7, w8); else the entrance to x (w9). Each place is tested with `rel_occupies`, `prim_region_offset_along` and `st_region_geometry_distance` against `p.stop_point_tolerance`, as the record states.
  - `approachStart` is s on c with the governing mark ahead of it (offset > 0) and farther away than the tolerance.

## Choices the node left open
- **"Off the mark" in the approach start:** written as "farther than the tolerance". A body that overlaps the mark is at distance zero, so the separate `¬ occ` leaf would be redundant. Recorded as a doubt.
- **A halt at the entry observation itself** does not count. This is the record's "before the entry", recorded as a doubt.
- **"Here or at the observation before"** is written as `since (enters x) (occ c)` (see run 3).
- No narrowings were declared.

## Witnesses
- **Planned:** forbid, permit, idle, blind, branch_1, branch_2, history_boundary, and the two purpose witnesses.
- **Added:**
  - branch_3: place at x's entrance; the only stop line is sign-marked; s jumps fully into x.
  - branch_4, branch_5, branch_6: an approach start after a correct halt, plus halts too far away or past the line.
  - branch_7: a set-back crosswalk with the halt past it.
  - branch_8: a roadway segment as carrier.
  - branch_9: a roadway beneath the lane, also governed, that is not a carrier.
  - branch_10: the previous entry ends the search.
  - branch_11: described under run 4.

## Why I finished
The gate returned OK.
