# NRS_484B_440_1_o2 — task result

**Final verdict: OK** (9 witnesses, 14 names, composes nothing). 2 of 6 gate runs used.

## Gate runs
1. `DECLARATION_MISMATCH`: `purposes [] ≠ the node's ['standing_or_parking']`. The skeleton left out
   the node's purpose. I added `purposes := [.standingOrParking]`, which the node declares.
2. `OK`.

## How the rule is written
- Class: `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- Applicability is a conjunction of:
  - `ru_subject s` (a4)
  - `drv_motion_standing s [p.halt_speed_tolerance]` (a11, "a standing vehicle")
  - `¬asm.in_business_or_residence_district` (a3)
  - a highway `h` that s occupies (a2), and on it a roadway `r` (`st_on_way r h`) that s also occupies (a8)
  - the negated a16/a17 exception: `ru_disabled s` while s occupies a roadway lying on a highway (with its own quantifiers `h2`, `r2`).
- Obligation:
  - **Selection repeated (rule 3c):** the obligation repeats the applicability's whole selection of `h` and `r`.
  - **Condition:** the left side or the right side is clear.
  - **Edges:** a side is clear when every road edge `e` on `h` on that side (sign of `prim_region_lateral_offset`) has `2·|offset| − width ≥ 2·p.free_passage_width`. This is "offset less half the width ≥ W" doubled, so no bare literal `2` is needed.
  - **Other road users:** every other road user `o` on that side must have `rel_surface_gap s o "lateral" ≥ p.free_passage_width`. Here "on that side" means abreast of s (`rel_longitudinal_overlap s o > 0`) and on that side of it (`rel_bearing s o "left"/"right"`).

## Choices left open
- I declared no narrowings. Doubling the edge comparison gives the same result as the original. I measure a right-side edge offset by its magnitude (`abs`), as the record says ("magnitudes compared").
- I added one witness: `branch_3`, which is violated. In it, the left edge is 0.3 m away and the right edge is far, but a vehicle stands abreast on the right with a 1.0 m gap. Without it, no witness would test the right-side road-user clause.
- The `blind` witness states occupancy explicitly. Otherwise the masked `kin.extent` could not affect it.

## Why I finished
The gate returned OK, and no doubt is left about how the node maps its spans. One harness issue: the skeleton left out the node's `purposes`, which caused the first DECLARATION_MISMATCH.
