# NRS_484B_290_o3 — task result

**Final verdict: OK** (6 witnesses, 10 names, composes nothing).

## Gate runs
1. (uncounted, skeleton files unchanged — run by mistake before editing) UNUSED_CLAIM on every claimed name, as expected for the skeleton.
2. (uncounted, same, run by mistake) same result.
3. (counted, 1 of 6) **OK** — after writing the rule and the six witnesses below.

## The rule as written
- Classes: `s` — `ru_aggregate s "DEF-NRS-484A-320::vehicle"`; `p` — `ru_pedestrian_with_white_cane_or_guide_animal p`.
- Applicability: `∃ h : highway. rel_occupies p h` ∧ (`prim_closest_approach_within s p [horizon]` ∨ `rel_surface_gap s p < reach`).
- Obligation: `¬ rel_contact s p` ∧ (`rises (¬ drv_motion_at_rest s [halt tolerance])` → ¬(`drv_interaction_in_path_ahead s p` ∧ gap < reach) ∧ ¬(`prim_closest_approach_within` ∧ `prim_closest_approach_distance < clearance`)).

## Choices the node left open
- "Proceeding" is written as `rises (not at_rest)`: not at rest here and at rest at the observation before, which is exactly the record's wording. No other choice was needed, so no narrowing is declared.
- The surface gap is read as the distance (`rel_surface_gap` with two arguments), as the contract says a read without a component is.

## Witnesses
forbid (violated, decided by the path check), permit (compliant), idle (not applicable: the vehicle is moving away and the gap is more than 27 m), blind (unknown: the forbid trace with the four masked atoms, conflict check decidedly false), branch_1 (violated by contact while moving), branch_2 (added: violated only by the conflict check, with the pedestrian out of the path).

## Why I finished
The gate returned OK on the first counted run. No doubt about the node's mapping remains, so I wrote no `node_report.json`.
