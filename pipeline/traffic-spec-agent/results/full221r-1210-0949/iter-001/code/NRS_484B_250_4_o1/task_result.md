# NRS_484B_250_4_o1 — task result

**Final verdict: OK** (17 witnesses, composes nothing).

## Gate runs
1. `UNUSED_CLAIM` — the skeletons unchanged (not counted).
2. `VACUOUS` — applicability leaves `rel_occupies s l` and `st_lane_enters l x` (the guard "no lane s
   occupied enters x") moved no witness. Added `branch_12`: the dark head governs only a roadway
   segment beneath the car's lane, which is also recorded as entering the intersection. The lane is
   the approach carrier, so the roadway is not, and the rule does not apply.
3. `OK`.

## How the rule is written
- Class: `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- Applicability: there is an intersection x with `drv_position_enters_region s x`, and an approach
  carrier c (kind `travel_region`) for which all of these hold:
  - s occupied c at the observation before the entry;
  - `st_lane_enters c x`;
  - c is a lane, or no lane s occupied then enters x;
  - some uncovered `traffic_signal` head governs c or x, and every such head is `dev_inoperative`.
- "At the observation before the entry" is written `since (occ x) (φ ∧ ¬occ x)`. At an entry
  observation this is exactly φ at the observation before.
- Obligation: for every intersection x entered, the duty applies through every approach carrier c
  selected exactly as in the applicability. It is checked at the three places in the record's
  order:
  1. a pavement stop line recorded as marking c;
  2. otherwise, a crosswalk recorded as marking c;
  3. otherwise, x itself.
- Search: at the observation before the entry, `since (¬(start ∨ enters s x)) halt`. Here `start`
  is the approach start: s on c, offset > 0 and distance > tolerance. `since` reads only the
  recording, so a search that reaches the start of the recording without a halt is violated.

## Choices the node left open
- "Off it" in the approach start is not written separately. A distance above the stop-point
  tolerance already implies it, because the distance is zero where the body overlaps the mark.
- Where several pavement lines (or crosswalks) mark c, a halt at any one of them counts.
- "c is a lane" is written `∃ lane l, same l c` (the only way to test a kind on a variable bound by
  a `travel_region` quantifier).
- No narrowings declared.

## Witnesses
- `forbid`, `permit`, `idle`, `blind` (speed masked), `history_boundary`.
- `branch_1`–`branch_3`: the crosswalk place.
- `branch_4`, `branch_5`: the intersection place, through a roadway segment carrier.
- `branch_6`: halt past the stop line.
- `branch_7`: backs out of the stopping zone, then drives through.
- `branch_8`: roadway segment beneath the lane, not a carrier.
- `branch_9`, `branch_10`: a working head governing the intersection; a head governing only the
  cross street.
- `branch_11`: re-entry after a previous entry.
- `branch_12`: the lane guard in the applicability.

## Why I finished
The gate returned OK. The remaining doubts are recorded in `node_report.json`.
