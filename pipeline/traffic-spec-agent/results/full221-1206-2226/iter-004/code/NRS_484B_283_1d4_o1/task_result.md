# NRS_484B_283_1d4_o1 — task result

## Final verdict: OK

## Gate runs
1. (uncounted, skeletons) `DECLARATION_MISMATCH`: `purposes [] ≠ ['device_instruction']`. Added
   `purposes := [.deviceInstruction]`.
2. `WITNESS_FAIL`: the witness scenes were still empty skeletons, so none had track 1. The no_effect
   checks also showed what the gate wants. In each `_complied` witness the composed rule must apply and
   be complied with. In each `_broken` witness it must be violated. In both, this rule must apply at
   the same observation as the composed rule. I wrote the rule's formulas before this run.
3. `OK`, after writing all 28 witnesses.

## The rule
- Class: `ru_aggregate s "DEF-NRS-484A-165::pedestrian"`.
- Applicability: `∃ h : pedestrian_signal, ∃ c : crosswalk`, where `dev_governs_crossing h c`,
  `dev_pedestrian_signal_state h dont_walk_steady` and
  `st_region_geometry_distance s c ≤ p.pedestrian_vicinity_reach` all hold.
- Obligation: `∀ h, ∀ c` with that same selection, `¬ drv_position_enters_region s c`.
- s12 (`meets_duty`) is the record's residue with scope none, so no disjunct is written for it.
- No narrowings: the node left no reading open.

## Choices in the witnesses
- In the narratives of `no_effect_1` to `no_effect_8`, the composed rule's activity comes "earlier"
  and the wait at the kerb comes "later". The gate requires both rules to apply at the same
  observation, so each scene puts the composed rule's activity within 5 m of c while h is steady, and
  s never enters c. For example, s is on the roadway at x = 6, 1.7 m from c, or in the intersection
  next to c.
- `no_effect_5_broken` departs from its narrative. The narrative has s walking a diagonal path outside
  the diagonal crossing under walk, but per its contract NRS_484B_287_1e does not apply there. So in
  this witness s enters the marked diagonal crossing w while its own head h2 shows
  `dont_walk_flashing`. That breaks 287_1e and leaves this rule untouched, because h2 is not steady
  and h is not h2.
- `no_effect_6` to `no_effect_8` give s the class `pedestrian_with_white_cane_or_guide_animal` as well
  as `pedestrian`.
- The values of the other rules' parameters (conflict horizon and clearance, encounter reach, halt
  tolerance, angle tolerances, immediate-stop window) were not visible to me. The scenes use wide
  margins: closest approach at most about 1.9 s ahead and about 0 m apart, body gaps of 0.25–0.6 m,
  speeds of at least 1 m/s when moving, a walking direction about 46° from every lane, and a 10 s
  trace for the stop window. The gate accepted all of them.

## Why I finished
The gate returned OK, and no doubt about the node's mapping remains: every claimed atom and concept
is written as the record states it.
