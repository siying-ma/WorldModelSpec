# NRS_484B_220_1 — task result

**Final verdict: OK** (4 witnesses, 7 names, composes nothing)

## Gate runs
1. OK — first run, on the rule and witnesses as written below. Nothing was changed after it.

## How the rule is written
- Class of `s`: `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- Applicability (h1): there is a region `r` of kind `one_way_roadway` that `s` occupies (`rel_occupies`)
  and that some `regulatory_sign` device `d` governs (`dev_governs d r`), where `d` has code `one_way`
  (`dev_regulatory_sign_code d one_way`).
- Obligation (h3): for every `one_way_roadway` region `r`, if the whole h1 selection holds for it again
  (occupied, governed by a one_way sign), then `not (drv_motion_moves_against_carrier s r)` with
  `p.halt_speed_tolerance` and `p.following_heading_tolerance`, in the concept's parameter order.

## Choices the node left open
- None beyond the record's own narrowings. `narrowings` is empty. The record says "for every such
  roadway", so the obligation uses a universal quantifier over the restated selection.

## Witnesses
- The roadway is region 10 (0–200 m by 0–10 m). It is one-way eastbound (`lane.direction = east`)
  and governed by sign 20 (regulatory, code one_way, `conditions := some {}`).
- The car is track 1, a motor vehicle moving at 10 m/s with 1 s samples:
  - forbid: heading west, so the result is violated.
  - permit: heading east, so the result is compliant.
  - idle: the same region is a plain two-way `roadway` with no sign, so the result is not applicable.
  - blind: `kin.velocity` is masked, so the result is unknown.

## Why I finished
The gate returned OK on the first run and I have no doubts left open, so I did not write
`node_report.json`.
