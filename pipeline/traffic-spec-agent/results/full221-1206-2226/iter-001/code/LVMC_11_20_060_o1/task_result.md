# LVMC_11_20_060_o1 — task result

**Final verdict: OK** (7 witnesses, 9 names, composes nothing).

## Gate runs
1. (A first shell call was refused by the hook because it was not the exact gate command; it ran nothing.)
2. `WITNESS_FAIL` — branch_2: the path length grew less than the straight-line distance in the
   turn from (-4,4) to (0,5). Fixed the cumulative path figures (12.5, 14.5, 14.5, 17 m).
3. `VACUOUS` — the obligation's `st_driveway_or_alley_entrance_kind … "alley"` leaf moved no
   witness: the only alley witness (branch_2) was compliant. Added `branch_3` (violated): leaving an
   alley whose privacy is not recorded and entering the sidewalk with no halt.
4. `OK`.

## How the rule is written
- Class: `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- Applicability: `asm.in_business_or_residence_district` ∧ ∃ sidewalk w, ∃ driveway_or_alley_entrance e:
  `drv_position_enters_region s w` ∧ `rel_occupies s e` ∧ (kind alley ∨ kind property ∨ private).
- Obligation: for every sidewalk w and entrance e selected the same way (rule 3c),
  `onceWithin .path p.stop_point_tolerance s (drv_motion_at_rest s [p.halt_speed_tolerance] ∧ ¬ rel_occupies s w)`.

## Choices the node left open
- Quantifier in the obligation: the duty is stated for each selected (w, e) pair (∀ … → …). This
  matches the record's "at that entry". It is not a narrowing.
- The halt is "off w" and is read at any observation in the `.path` window. That window is cut at the
  first observation, as Core defines it. These are the record's own words (obligation text and the
  o1 narrowing), so I declared no narrowing of my own.
- Witness geometry: the entrance polygon covers the apron, the sidewalk crossing and the driveway
  (y 8–30). This lets a car coming from the roadway (branch_2) overlap the entrance when it enters
  the sidewalk. The figures belong to the witness only.

## Why I finished
The gate returned OK. Every claimed name is used, and each leaf moves a decided witness.
