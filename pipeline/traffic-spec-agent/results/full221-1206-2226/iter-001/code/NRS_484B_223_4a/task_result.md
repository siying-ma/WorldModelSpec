# NRS_484B_223_4a — task result

**Final verdict: OK** (6 witnesses; composes nothing). 2 of 6 gate runs used.

## Gate runs
1. `VACUOUS` — obligation leaf `st_turn_lane_side n right` (the "single" check, repeated in the
   obligation) moved no decided witness: in every witness where the rule applied, no turn lane
   neighboured `l`. Fix: added witness `branch_2` (violated), a two-lane approach where lane 10 is
   a **left** turn lane next to the right turn lane 11. Lane 11 is still the single right turn lane,
   and s in it with no right-turn intention is violated. If that leaf were flipped, the verdict
   would change. The rule was not changed.
2. `OK`.

## How the rule is written
- Class (subj): `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- Applicability (t, place): `existsRegion turn_lane l` with
  `rel_occupies s l ∧ st_turn_lane_side l right ∧ single l`. Here `single l` is
  `forallRegion turn_lane n. ¬((st_lane_adjacency l left n ∨ st_lane_adjacency l right n) ∧ st_turn_lane_side n right)`.
  This says neither side neighbour of `l` is a right turn lane, which is how the record reads
  "single".
- Obligation (ob + ex, meets_duty): `forallRegion turn_lane l. selected(l) → intent int.right_turn s l`.
  As rule 3c requires, it repeats the record's whole selection of `l`. The right-turn purpose is
  the only way to meet the duty. So s is violated when the declaration is false, compliant when it
  is true, and unknown when there is no declaration, exactly as the record's obligation states.
- I made no choice the record left open, and declared no narrowings.

## Witnesses
`forbid` (violated), `permit` (compliant), `idle` (not applicable: s in the through lane),
`blind` (unknown: `rel.occupies` masked). Plus two added branch witnesses:
- `branch_1` (not applicable): two right turn lanes side by side, so no lane is the single one.
- `branch_2` (violated): the left neighbour is a left turn lane, so lane 11 is still the single
  right turn lane.

## Why I finished
The gate returned `OK`. I have no doubt left open about the node's mapping.
