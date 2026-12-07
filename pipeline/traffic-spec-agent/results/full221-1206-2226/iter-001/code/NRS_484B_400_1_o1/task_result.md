# NRS_484B_400_1_o1 — task result

**Final verdict: OK** (6 witnesses, 9 names, composes nothing).

## Gate runs
1. Skeletons untouched → `UNUSED_CLAIM` (not counted: files identical to the skeletons).
2. Rule and witnesses written → `OK`.

## How the rule is written
- Class: `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- Applicability: for some `intersection` x, `drv_position_enters_region s x` ∧ `intent int.right_turn s x`
  ∧ (c1) some `lane` c with `rel_occupies s c` ∧ `st_lane_enters c x`, and some `turn_lane` l with
  `st_turn_lane_side l right` ∧ `st_lane_enters l x` ∧ dot(`st_lane_direction` l, c) ≥ `p.following_heading_tolerance`.
- Obligation: for every intersection x satisfying that whole selection, some `turn_lane` l of side right
  entering x that s occupies (`rel_occupies s l`) and that is aligned with an approach lane c of s into x.
- Directions are compared by the dot product of the x/y components of `st_lane_direction`.

## Choices the node left open
None beyond the record: no narrowing declared. The `lane` quantifier includes turn lanes by
refinement (the record names `st.lane` without exclusion), so a subject in the turn lane has that
lane as its approach lane.

## Witnesses
One intersection (10), northbound approach with through lane 11 and lane 12 (right turn lane, or an
ordinary lane in branch_1/branch_2), s entering at t = 2 s. forbid: s in lane 11 → violated; permit:
s in lane 12 → compliant; idle: declared right turn false → not applicable; blind: rel.occupies
masked → unknown; branch_1: no turn lane → not applicable; branch_2: right turn lane only on the
opposite (southbound) approach, dot = −1 < 0.9 → not applicable.

## Doubt recorded
`node_report.json`: a subject straddling the through lane and the right turn lane at entry is
compliant under the record's obligation ("compliant where it overlaps one"), while the
st.lane_enters contract says a duty owed through several occupied carriers is met only where met
through every one.

## Why I finished
The gate returned OK on the first counted run.
