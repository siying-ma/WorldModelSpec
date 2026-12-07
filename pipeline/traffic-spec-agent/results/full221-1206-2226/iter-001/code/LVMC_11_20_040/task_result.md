# LVMC_11_20_040 — task result

**Final verdict: OK** (gate run 1 of 6: `OK — 16 witnesses, 15 names, composes nothing`).

## Gate runs
1. `OK` on the first full write of both files. No changes after it.

## How the rule is written
- **s1**: `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- **t1/t2 (applicability)**: some intersection `x` that s enters here (`drv_position_enters_region s x`),
  with s's footprint on a travel region `c` (`rel_occupies`) that enters `x` (`st_lane_enters c x`)
  and that some stop sign governs (`existsDevice "stop_sign" d, dev_governs d c`).
- **o1 (obligation)**: the obligation selects `x` and `c` again in full (rule 3c), and the duty is owed
  through every such `c` (`forallRegion`). The places, in the order the words give them:
  `(P1 ∧ D1) ∨ (¬P1 ∧ P2 ∧ D2) ∨ (¬P1 ∧ ¬P2 ∧ D3)`.
  - P1 means some crosswalk marks `c`. P2 means some stop line marked on the pavement marks `c`.
  - Halts: H1 needs a crosswalk that is off the footprint, ahead (`prim_region_offset_along > 0`) and within `p.stop_point_tolerance`. H2 needs a stop line that is not behind (offset ≥ 0) and within tolerance. H3 needs `x` to be off the footprint, ahead and within tolerance. Every halt also needs `drv_motion_at_rest` with `p.halt_speed_tolerance`.
  - Approach start Sk: s is on a carrier `c'` that the governing mark also marks (for place 3, a carrier entering `x`). It must be outside the zone of every mark of that kind marking `c'`, and short of each one.
  - Previous entry Ek: s enters `x` through a carrier entering `x` that the same mark marks (for place 3, any carrier entering `x`).
  - Search: `Y = since (¬(Sk ∨ Ek)) Hk`, read at the observation before the entry as
    `rises (rel_occupies s x ∨ ¬Y)`. At the entry s occupies `x`. At the observation before, it did not, so the `rises` holds exactly when `Y` held there. This keeps the entry being judged from ending its own search. Nothing else bounds the search. There is no window and no path length.

## Choices the node left open
- How to step back to "the observation before the entry" with no `previous` operator: I used the `rises` construction above. The `since`/`rises` semantics come from `Core/Foundations/Temporal.lean`.
- No narrowing was declared. I read every span as the record maps it.

## Witnesses
There are 16 witnesses: the 8 planned ones, plus `branch_4` … `branch_11`. The extra ones cover leaves the plan does not reach:
- `branch_4`: crosswalk plus stop line; the car halts on the line with its front on the crosswalk, so the crosswalk governs → violated.
- `branch_5`: the car halts past the stop line but short of the intersection → violated.
- `branch_6`–`branch_8`: the car halts, backs out of the zone upstream (a new approach), then enters without halting → violated. One for each place.
- `branch_9`–`branch_11`: the car halts, enters, backs out of the intersection, then enters again without halting. The previous entry ends the search → violated. One for each place.

## Why I finished
The gate returned OK. One doubt is left for the reviewer: an entry at the recording's first observation. It is recorded in `node_report.json`.
