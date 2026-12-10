# NRS_484B_227_1_o1 — task result

**Final verdict: OK** (gate run 1 of 6: `OK — 8 witnesses, 11 names, composes nothing`).

## Gate runs
1. OK — first and only run; nothing changed after it.

## How the rule is written
- **Class (f1):** `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- **Applicability (f2 + f6 lifts_duty):** s not at rest (`¬ drv_motion_at_rest s [p.halt_speed_tolerance]`);
  some `highway` h with `rel_occupies s h` and some `median_or_divider` d with `st_on_way d h`;
  no `intersection` s occupies; no `median_or_divider` o that s occupies with
  `st_median_or_divider_opening o`.
- **Obligation (f3):** for every highway h selected again exactly as in the applicability (occupied,
  median lying on it): every `lane` l on h (`st_on_way l h`) s occupies has
  `¬ drv_motion_moves_against_carrier s l [p.halt_speed_tolerance, p.following_heading_tolerance]`; and where
  s occupies no lane on h, every `roadway` r on h it occupies has the same negated call.

## Choices the node left open
- The f6 exception speaks of the road user's position (at an opening / crossover / intersection),
  not of the selected highway, so per rule 3c it stays only in the applicability; the obligation
  re-states the highway selection (occupied + median on it) without it.
- "Any lane … it overlaps" is written with `forallRegion` (every occupied lane on the highway is
  held to the duty), as the record's obligation says.
- Lanes and roadways are tied to "that highway" through `st_on_way`, the claimed relation.
- No narrowings of my own were declared.

## Witnesses
forbid (violated), permit (compliant), idle (not applicable — no median), blind (unknown —
`st.lane_direction` masked), plus branch_1 (violated — roadways without lanes, roadway leaf),
branch_2 (not applicable — at rest), branch_3 (not applicable — inside an intersection),
branch_4 (not applicable — over a median opening).

## Why I finished
The gate returned OK on the first run; no doubt about the node's mapping remained that would
warrant a `node_report.json`.
