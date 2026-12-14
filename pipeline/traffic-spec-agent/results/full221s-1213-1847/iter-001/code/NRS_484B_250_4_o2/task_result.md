# NRS_484B_250_4_o2 — task result

**Final verdict: OK** (15 witnesses, 18 names, composes nothing; 1 coder narrowing).

## Gate runs
1. Skeleton unchanged → `UNUSED_CLAIM` (not counted). Baseline.
2. Rule + 13 witnesses → `BUILD_FAIL`: a `Trace` is a list (`τ.scenes` does not exist). Changed it to `τ.length` in the witness window.
3. → `VACUOUS`: the guard "no lane s occupies enters x" (`rel_occupies s l`, `st_lane_enters l x`) moved no witness, in either the applicability or the obligation. Added `branch_10` (compliant) and `branch_11` (not applicable). In both, s straddles lane c and a shoulder approach segment that enters x.
4. → `OK`.

## How the rule is written
- **Class**: `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- **Applicability** (f1–f4): there is an intersection x that s enters at this observation (`drv_position_enters_region`). There is also a carrier c that s occupies with `st_lane_enters c x`. c is either a lane, or a travel region where no occupied lane enters x (the guard the contract of `st.lane_enters` prescribes). A `traffic_signal` head governs c (or governs x itself beside that reading), and that head is uncovered and `dev_inoperative`.
- **Obligation** (f9): restates the whole selection of x and c (per rule 3c), and owes the duty through every selected carrier.
  - **Place** (in the words' order): a stop line marking c (`st_entrance_of`) that is marked on the pavement. Where none, a crosswalk marking c, with s not overlapping it. Where none, x's edge, with s not overlapping x.
  - **"At the place"**: `st_region_geometry_distance ≤ p.stop_point_tolerance`, and `prim_region_offset_along s mark c ≥ 0`.
  - **Halt**: `drv_motion_at_rest` (p.halt_speed_tolerance) while s is on c at the place.
  - **End of the search**: either the approach start (s on c, offset > 0 and distance > tolerance from the place) or an entry of s into x.
  - **Search**: H = `since (¬end) halt` and E = `since (¬halt) (end ∧ ¬halt)`. Both are read at the observation before the entry through `since (enters) (Z ∧ ¬enters)`. That form equals Z at the previous observation whenever s enters x here, so the current entry is not taken as the "previous entry".
  - **Verdict**: obligation = `definedWhen (H' ∨ E') H'`. A halt found is compliant. An end reached without a halt is violated. Reaching neither is unknown, as the record states. No window, no path length and no trace-start boundary is used.

## Choices left open (declared narrowing on f9)
- "On its upstream side" is read as offset ≥ 0, so the reference point lying on the mark still counts.
- The halt counts only while s occupies c ("the place on c's approach").

## Witnesses
- **Planned scenarios**: forbid, permit, idle, blind and history_boundary. history_boundary has a halt 39.5 m short of the line, outside the zone, then a drive through the zone.
- **Branch witnesses**, each testing one alternative:
  - `branch_1`: crosswalk place.
  - `branch_2`: x-edge place.
  - `branch_4`: the head governs x only.
  - `branch_5`: a one-way roadway segment as the carrier, with no lanes.
  - `branch_6`: the search ends at the previous entry (s backs out and re-enters).
  - `branch_7`: covered head, with inoperative not recorded.
  - `branch_8`: a stop line indicated only by a sign is not "clearly marked", so the edge governs.
  - `branch_9`: s halts past the line.
  - `branch_10` / `branch_11`: the lane-first guard.

## Why I finished
The gate returned OK. One doubt is recorded in `node_report.json`.
