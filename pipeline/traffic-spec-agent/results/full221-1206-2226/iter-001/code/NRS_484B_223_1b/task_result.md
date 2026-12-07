# NRS_484B_223_1b — task result

**Final verdict: OK** (8 witnesses, 11 names, composes nothing)

## Gate runs
1. `OK`. This was the first run, made after the rule and witnesses were written. Nothing was changed after it.

## Rule as written
- **Class (d2):** `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- **Applicability (d1 + d3 selection):** there exist lanes `origin` and `target` and a side (left or right) such that:
  - `s` occupies `origin` and `target`.
  - `drv_lane_enters_neighbour_lane s origin target side` holds, with `p.following_heading_tolerance`.
  - `origin`'s marking on that side is one of the painted types (broken, solid, double_solid, solid_broken, dotted).
- **Obligation:** for every pair of lanes and each side, the same whole selection implies:
  - (i) `sig_turn_indicator s side` or `sig_hand_signal s side`, and
  - (ii) the d4 operationalization:
    - Every other road user occupying `target` has `rel_surface_gap s o` ≥ (the larger of the two `kin_speed` values, picked with `Term.cond`) × `p.lane_change_critical_gap`.
    - Every other road user `c` for which `prim_closest_approach_within s c [p.conflict_horizon]` holds has `prim_closest_approach_distance` ≥ `p.conflict_clearance`.

## Choices the node left open
- **Writing the occupancy explicitly:** I wrote `rel_occupies s origin` (the record's "that lane … the lane the vehicle occupies") and `rel_occupies s target` as explicit conjuncts beside the concept call. Both are implied by the concept's contract, so the selection is unchanged. They tie the quantified lanes to the subject.
- **"Below the larger speed × critical gap" is a violation:** so compliance is written as `≥`. Likewise, compliance with the clearance is written as `≥ p.conflict_clearance`.
- **"Other" road users:** they exclude the subject through `.not (.same _ s)`, as the obligation says "other".
- **No narrowings of my own:** I declared none. The record's own narrowings were not restated.

## Witnesses
The planned witnesses are forbid, permit, idle, blind, branch_1 and branch_2. I added two more:
- **`branch_3` (violated):** a slower car is ahead in the target lane. The gap is below the subject's (larger) speed × the critical gap but above the other car's speed × it, so this tests the larger-speed selection.
- **`branch_4` (violated):** a faster car closes from behind in the origin lane while the target lane is empty. This tests the closest-approach part of the standard.

## Why I finished
The gate returned `OK` on the first run. I have no doubts left open, so I wrote no `node_report.json`.
