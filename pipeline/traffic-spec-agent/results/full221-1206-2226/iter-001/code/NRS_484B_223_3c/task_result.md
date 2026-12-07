# NRS_484B_223_3c — task result

**Final verdict: OK** (6 witnesses, 7 names, composes nothing).

## Gate runs
1. Skeleton baseline (uncounted, files identical to the skeletons): `UNUSED_CLAIM` for every claimed name, as expected.
2. Rule and witnesses written: **OK**. Nothing changed after it.

## The rule
- Class of `s`: `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- Applicability (g1, g5): the subject occupies some centre turn lane (`existsRegion centre_turn_lane`, `rel_occupies`);
  `drv_motion_heading_change_since_entry_into_kind(s, centre_turn_lane; p.heading_since_step_carla_scene_graph) ≥ p.turn_heading_min`;
  and `since (¬ rises onCTL) (rises onCTL ∧ ∀ lane l, (occupies s l ∧ ¬ st_centre_turn_lane l) → ¬ drv_motion_moves_along_carrier(s, l; p.halt_speed_tolerance, p.following_heading_tolerance))`.
- Obligation (g4, g6): `distanceWhile s (onCTL ∧ turn made ∧ ¬∃ lane l, occupies s l ∧ ¬ st_centre_turn_lane l) ≤ 50 ft` (`Units.feet 50`).
- "A lane that is no centre turn lane" is written as a `lane` quantifier (which covers the centre turn lanes, a refinement) with the class atom `st_centre_turn_lane` negated.

## Choices the node left open
None beyond the record's own reading; no narrowing declared.

## Witnesses
East–west highway: eastbound lane 1 (y 0–4 m), centre turn lane 2 (y 4–8 m), westbound lane 3 (y 8–12 m), a driveway on the south side. The car is 4 m × 1.8 m, scenes every 50 ms (the step parameter), 0.25 m per scene, headings exact unit vectors, yaw rates carrying each heading step (zero where heading is unchanged, as the trace lint requires).
- `forbid`: driveway → north across lane 1 → left turn in the centre lane → 30 m west → merge into lane 3: ≈ 33.5 m counted (> 15.24 m). Violated.
- `permit`: same, 2 m west before moving over: ≈ 5.75 m counted until the body touches lane 3; it then rides the line 20 m before completing the merge (this also exercises the "not merged" leaf). Compliant.
- `idle`: car in lane 1 throughout. Not applicable.
- `blind`: forbid with `kin.path_length` masked. Unknown.
- `branch_1` (planned): drifts from lane 1 into the centre lane along the highway (cos 0.96 ≥ 0.9 at entry), turns left out of it: not applicable (exercises `moves_along_carrier`).
- `branch_2` (added): crosses the highway straight from the driveway with no turn: not applicable (exercises the heading-threshold leaf of the applicability).

## Why I finished
The gate returned OK on the first counted run. One doubt about the record's reading of g5 is in `node_report.json`.
