# NRS_484B_117_1 — task result

**Final verdict: OK** (gate run 1 of 6: `OK — 9 witnesses, 7 names, composes nothing`).

## Gate runs
1. `OK` — first submission; nothing changed after it.

## The rule
- Class of `s`: `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- Applicability: `∃ p : sidewalk. rel_occupies s p` ∧ `¬ ∃ e : driveway_or_alley_entrance. rel_occupies s e ∧ (st_driveway_or_alley_entrance_kind e alley ∨ st_driveway_or_alley_entrance_private e)`. This is the s4 `lifts_duty` exception, negated.
- Obligation: `drv_motion_at_rest s [p.halt_speed_tolerance]`.
- Case `within_sidewalk_area` (requires halt): `shown` is the obligation, and `when` is `tt` because the case's situation is the applicability itself.

## Choices the node left open
- None that I count as a narrowing. The exception stays in the applicability only, because the obligation quantifies over no region (rule 3c). The kind `alley` limb and the `private` limb are both written as the record states them.

## Witnesses
- The scene has a roadway at y ∈ [0, 5] and a sidewalk at y ∈ [5, 8]. The car has half-extents 2.25 × 0.9 × 0.75 m.
- The sidewalk scenes (forbid, permit, blind, halt, drive and creep) put the car at y = 6.5 with speeds of 5, 0, 5 (masked), 0, 5 and 1 m/s.
- In idle the car is on the roadway at y = 2.5.
- In branch_1 and branch_2 the car crosses northward through an entrance at x ∈ [-3, 3] on the sidewalk. In branch_1 the entrance is a private driveway; in branch_2 it is a public alley.

## Why I finished
The gate returned `OK`, and no doubt about the node's mapping remains open, so I wrote no `node_report.json`.
