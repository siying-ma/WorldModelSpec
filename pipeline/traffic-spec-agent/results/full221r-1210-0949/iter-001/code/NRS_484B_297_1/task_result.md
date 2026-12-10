# NRS_484B_297_1 — task result

**Final verdict: OK** (7 witnesses, 11 names, composes NRS_484B_297_6_o1, NRS_484B_297_6_o2).

## Gate runs
1. Skeletons unchanged → CHECK_FAIL (no exception composition). This run was not counted.
2. Rule and the five planned witnesses, plus branch_2 (s walking along a roadway with no lanes) → VACUOUS:
   applicability leaf `rel_occupies s nl` (the "occupies no lane" guard) moved no witness. With no lane
   in the scene the lane quantifier is empty, so the leaf could not decide anything there.
   Fix: branch_2 now has s walking along a shoulder that carries a direction, next to the lanes of
   h but on none of them. The old roadway-without-lanes scene stayed as branch_3.
3. → **OK**.

## How the rule is written
- Class: `ru_aggregate s "DEF-NRS-484A-165::pedestrian"`.
- Carrier selection (S5): `c` ranges over `travel_region`. `s` occupies it and it lies on `h`
  (`st_on_way c h`). It counts if it is a lane (`∃ lane kl, same kl c`), or, where `s` occupies no
  lane, a roadway or shoulder (`∃ roadway/shoulder, same … c`). This is how st.travel_region, st.lane,
  st.roadway and st.shoulder are all read as the record describes.
- S3: some `sidewalk` `w` lies on `h` with `st_region_geometry_distance s w ≤ p.sidewalk_reach`.
- Off sidewalk: `s` occupies no `sidewalk`.
- S2: `¬ruleApplies` of o1 and o2 (s ↦ s), in the applicability.
- Obligation: for every highway `h` and travel region `c`, if (carrier selection ∧ sidewalk within
  reach on `h`) then `¬drv_motion_moves_along_carrier s c [p.halt_speed_tolerance,
  p.pedestrian_along_way_tolerance]`. The whole selection of `h` is written again here (rule 3c).
- I declared no narrowings: every choice was already the record's.

## Witnesses
forbid (violated), permit (compliant, crossing at right angles), idle (the only sidewalk of h is
21.5 m away), blind (velocity masked), branch_1 (s steps off the sidewalk next to an impassable section
and walks along the lane, so o1 applies → not applicable), branch_2 (shoulder beside the lanes →
violated), branch_3 (roadway without lanes, carrying a direction → violated).

## Why I finished
The gate returned OK.
