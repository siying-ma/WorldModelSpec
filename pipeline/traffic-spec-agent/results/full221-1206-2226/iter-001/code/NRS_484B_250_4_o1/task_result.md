# NRS_484B_250_4_o1 — task result

**Final verdict: OK** (gate run 1 of 6: `OK — 11 witnesses, 16 names, composes nothing`).

## Gate runs
1. `OK`. This was the first full gate run, so nothing changed afterwards. (Before it I made one
   malformed shell call, a gate command with a `--help` suffix. The hook refused it and it did not run.)

## What was written
- **Class**: `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- **Applicability (t, c1)**: there is some intersection `x` that `s` enters here
  (`drv_position_enters_region`). The entry is through a carrier `a` (a `travel_region`) that
  `s` occupied at the observation before the entry and that enters `x` (`st_lane_enters`). At
  least one `traffic_signal` head governs `x` or `a`, and every head that governs `x` or `a` is
  `dev_inoperative`.
- **Obligation (ob1)**: for every intersection and every carrier `c` that meet the whole
  selection again (rule 3c) and that `s` occupied at the observation before the entry, the duty
  through `c` is checked at one place:
  - the pavement stop line recorded as marking `c`;
  - otherwise, where every stop line is decidedly not one, the crosswalk recorded as marking `c`;
  - otherwise, where no crosswalk marks `c` either, the entrance end of `c` at `x`.

  The act is: at rest, on `c`, `prim_region_offset_along ≥ 0`, off the place (for a crosswalk or
  `x`), and within `p.stop_point_tolerance`. The search is
  `since (¬start ∧ ¬enters s x) act`, read at the observation before the entry.
- **"At the observation before the entry"**: the language has no `previous` operator, so this
  is `atPrevEntry φ := since (enters s x) (φ ∧ ¬enters s x)`. At the entry observation this
  equals φ at the observation before it, keeping unknowns. The same construction lets an earlier
  entry into `x` end the search without the current entry ending it.
- **Approach start**: `s` is on a carrier `b` that the place is recorded as marking
  (`st_entrance_of P b`, or `st_lane_enters b x` when the place is the intersection edge). It is
  short of the place along `b` (offset > 0) and farther than the tolerance from it. "Off the
  place" follows from the distance, because a ground distance above zero means no overlap.

## Choices the node left open
- **More than one pavement stop line marking `c`**: a halt at any one of them meets the duty
  (existential over such lines). Recorded as a doubt.
- **A halt at the entry observation itself** is not part of the search, which starts at the
  observation before the entry. A vehicle cannot be at rest and entering in the same observation,
  except through sampling.
- **"None" for the stop line** means no stop line marked on the pavement that is recorded as
  marking `c`. A stop line indicated only by a sign does not count as "clearly marked".
- **Reaching the start of the recording without finding the act** gives violated, not unknown.
  This matches the planned `history_boundary` witness and rule 6c. The obligation text says
  "unknown only where it reaches neither", which reads differently, so this is recorded as a doubt.
- No narrowings declared.

## Witnesses
These are the 5 planned witnesses plus `branch_1`–`branch_6`:
- `branch_1`, `branch_3`, `branch_5`: for each place (stop line, crosswalk, intersection edge),
  `s` halts, reverses beyond the zone, then enters without halting again. All three are violated.
  They exercise the approach-start leaves.
- `branch_2`: crosswalk place, compliant. Its decoys are a sign-indicated line marking `c` and a
  pavement line marking another lane.
- `branch_4`: intersection-edge place, compliant. Its decoy is a crosswalk marking another lane.
- `branch_6`: the dark head governs only `c`, violated.

Every scene also has an operating head on an unrelated lane, which exercises the `forallDevice`
antecedent.

## Why I finished
The gate returned `OK` on the first run. The doubts I could not settle are in `node_report.json`.
