# NRS_484B_270_1 — task result

## Final verdict: OK

## Gate runs
1. **OK** — 8 witnesses, 5 names, composes nothing. After it only the rule file's header comment
   was extended (description of how each span is written); no formula changed.
2. **OK** — same result, on the final files.

## Rule as written
- Class of `s`: `ru_aggregate s "DEF-NRS-484A-130::motor_vehicle"`.
- Applicability: `.tt`. The record's applicability is the subject's class alone; its obligation
  places the S6 rider condition inside the rider quantifier ("With no such road user in the scene
  the duty is met"), which the `permit` witness (compliant, no rider) requires.
- Obligation: `∀ r. (r ≠ s ∧ (bicycle ∨ electric_bicycle ∨ electric_scooter aggregate of r) ∧ ¬at_rest r)
  → ¬(¬at_rest s ∧ accel_long s > −p.conflict_response_deceleration ∧ closest_approach_within s r h
  ∧ closest_approach_distance s r h < p.conflict_clearance)`.

## Choices the node left open
- Order of the conflict conjuncts: `within` is placed before the distance comparison, so the
  undefined distance (no approach within the horizon) is masked by a decided false `within`.
- The same horizon parameter (`p.conflict_horizon`) is passed to both primitives.
- No narrowing declared: everything is written as the record maps it.

## Witnesses
forbid (bicycle, violated), permit (no rider, compliant), idle (s a bicycle, not applicable),
blind (accel masked, unknown), branch_1 (s decelerates at 3 m/s², compliant), branch_2 (bicycle at
rest, compliant), plus branch_3 (electric bicycle rider, violated) and branch_4 (electric scooter
rider, violated) so that each aggregate disjunct moves a decided witness.

## Why I finished
The gate returned OK on the first run; the node maps cleanly to the surface and no doubt remains.
