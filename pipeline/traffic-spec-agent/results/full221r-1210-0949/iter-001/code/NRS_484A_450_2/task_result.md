# NRS_484A_450_2 — task result

**Final verdict: OK** (12 witnesses, 16 names, composes nothing). Two of the six gate runs were used.

## Gate runs
1. **VACUOUS.** Lane carriers and other carriers were in separate quantifiers, so the whole duty was
   written twice. The non-lane copy's leaves were exercised only by one roadway witness. Three other
   leaves were also never exercised: the lane-first guard's leaves, `rel_occupies s <stop line>` in
   the stop-line approach-start boundary, and the leaves of "no pavement stop line marks the carrier".
   Changes:
   - Merged both branches into one `∀/∃ c : travel_region`. The guard is
     `(∃ k : lane, same k c) ∨ ¬∃ k2 : lane (prevOcc k2 x ∧ st_lane_enters k2 x)`.
   - Added `branch_4`: a roadway approach. The occupied lane is recorded as entering no
     intersection, and an unoccupied lane enters it.
   - Added `branch_5`: the car halts at the stop line, backs out of the stopping zone and rolls
     through, so a new approach starts.
   - Extended `branch_2` with a sign-marked line that marks the lane and a pavement line that marks
     the other lane.
2. **OK.** After this run only a comment in the witness header changed.

## How the rule is written
- Class: `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- Applicability: s enters an intersection `x`. Some travel region `c` meets these conditions:
  - s occupied `c` at the observation before the entry. This is written
    `since (occ s x) (¬occ s x ∧ occ s c)`, which at an entry observation is exactly "at the
    previous observation".
  - `st_lane_enters c x` holds.
  - The lane-first guard holds.
  - A stop sign governs `c`.
- Obligation: for every intersection entered and every carrier selected as above (the selection is
  written again in full), the duty is owed through each carrier. The places are tried in the
  record's order:
  1. A crosswalk that marks `c`.
  2. Otherwise a pavement stop line that marks `c`.
  3. Otherwise the edge of `x`.

  Each place is searched with `since (occ x) (¬occ x ∧ since (¬boundary) place)`:
  - The search starts at the observation before the entry.
  - `boundary` is either the approach start (on `c`, off the mark, short of it along `c`, and
    farther than `p.stop_point_tolerance`) or `drv_position_enters_region s x` (a previous entry).
  - Strong `since` makes the recording's start count as "no halt found", as the record requires.
- `purposes := [.deviceInstruction]`, as the node declares.

## Choices the node left open
- Several crosswalks, or several pavement stop lines, recorded as marking the same carrier: a halt
  at the place of any one of them meets that place, because I used an existential. The record
  speaks only of "that crosswalk". No narrowing is declared because this is not narrower than the
  words. It is recorded as a doubt in `node_report.json`.
- "Is a lane" is written as `∃ k : lane, same k c`. The surface has no kind test on a bound
  variable other than a quantifier.

## Why I finished
The gate returned OK, and every planned scenario is a witness with its planned verdict.
