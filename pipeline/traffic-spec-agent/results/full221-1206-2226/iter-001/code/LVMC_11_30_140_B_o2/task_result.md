# LVMC_11_30_140_B_o2 — task result

**Final verdict: OK** (6 witnesses, composes nothing).

## Gate runs
1. Skeleton (uncounted): `UNUSED_CLAIM` — every claimed name unused, as expected before writing.
2. Rule and witnesses written: `OK`.

## How the rule is written
- Class of `s` (b2, b4): `ru_aggregate s "DEF-NRS-484A-165::pedestrian" ∨ ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- Applicability: `(pedestrian ∧ ¬blind s) ∨ vehicle` (b3 only on the pedestrian limb), and
  `∃p. blind p ∧ p ≠ s ∧ (conflict(s,p) ∨ rel_contact s p)`. Here conflict(s,p) means
  `prim_closest_approach_within s p [horizon] ∧ prim_closest_approach_distance s p [horizon] < clearance`.
- Obligation: `rises (¬ drv_motion_at_rest s [p.halt_speed_tolerance]) → ∀p. (blind p ∧ p ≠ s) → ¬contact ∧ ¬conflict`.
- No narrowings declared; the record's residue and surrogate flag are kept as they were.

## Choices the node left open
- **Anchoring p in the applicability.** The record's applicability says only that a blind p "is in the
  scene". Under hard rule 3b, a bare `∃p` is not anchored to the subject. I tied p to `s` with the
  law's own trigger, "approaches (b5) or comes in contact with (b6)": the b5 operationalization or
  `rel_contact`. The skeleton also puts b6 in the applicability. This choice changes only where the
  rule reads not_applicable versus compliant. The violation set is the same as the record's
  obligation gives: the subject moves off while in contact or conflict with a blind person. It is
  logged as a doubt in `node_report.json`.
- **"Proceeding"** is written as `rises (¬at_rest)`: not at rest at this observation and at rest at
  the previous one.

## Witnesses
forbid (violated), permit (compliant), idle (not applicable), blind (unknown, with the blind-class
atom masked and also listed in p's `unobservedClasses`), branch_1 (violated: contact while the centres
move apart, so the contact leaf alone decides it), and an extra branch_2 (not applicable: the subject
pedestrian is itself blind, which exercises b3).

## Why I finished
The gate returned OK on the first counted run.
