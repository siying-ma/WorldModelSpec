# LVMC_11_30_070_B — task result

**Final verdict: OK** (7 witnesses, 6 names, composes nothing)

## Gate runs
1. `OK`. This was the first run, with the rule and witnesses written below. Nothing changed after it.

## Rule as written
- Class of `s`: `ru_aggregate s "DEF-NRS-484A-165::pedestrian"` (e1).
- Applicability: `asm.in_business_district` (e4) ∧ s occupies some roadway ∧ for every lane s occupies, s does **not** satisfy `drv_motion_moves_along_carrier s l [p.halt_speed_tolerance, p.pedestrian_along_way_tolerance]` (e2, crossing as the record reads it).
- Obligation: s occupies some crosswalk (e3, `meets_duty`). The duty (not to cross) is already the applicability, so the obligation is the exception alone. `st_crosswalk_marked` is not read because both forms of crosswalk are allowed, as the record states.

## Choices the node left open
- I put the lane quantifier beside the roadway quantifier as a conjunct, not nested inside it. The record says "each st.lane it occupies" and does not tie the lane to the roadway. Each lane is anchored by s's own occupancy of it.
- I declared no narrowings of my own.

## Witnesses
- **forbid** (violated): s crosses the northbound lane eastward, mid-block, and is in no crosswalk.
- **permit** (compliant): s crosses in the unmarked crosswalk on the intersection approach.
- **idle** (not applicable): s walks on the sidewalk.
- **blind** (unknown): the same trace as forbid, with `rel.occupies` masked.
- **branch_1** (not applicable): the trace declares no business district.
- **branch_2** (not applicable): s walks north along the lane, so it is not crossing. This exercises the moves-along-carrier leaf.
- **branch_3** (not applicable): s is a bicycle. This exercises the class leaf.

## Why I finished
The gate returned OK. I found no defect in the node and have no doubt to record.
