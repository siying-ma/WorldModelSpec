# NRS_484B_587_2a — task result

**Final verdict: OK** (15 witnesses, 18 names, composes nothing). 3 of 6 gate runs used.

## Gate runs
1. **VACUOUS**: four leaves did no work:
   - the ramp-lane quantifier (`rel_occupies s rl`, its markings). It was redundant because a `lane` quantifier already covers ramp lanes.
   - `ru_official_vehicle_kind`: no witness had an official vehicle of an unlisted kind.
   - `rel_occupies s sh2` in the "every shoulder overlapped" antecedent.

   Fixes:
   - Split s7's two limbs: a marked traffic lane is a `lane` that is not `st_ramp_lane`; a marked entrance or exit lane is a `ramp_lane`. Together they still cover every marked lane.
   - Added `branch_5`: a car in a marked ramp lane, compliant.
   - Added `branch_6`: a car in an unmarked lane, violated.
   - Added `branch_7`: a utility official vehicle on the signed shoulder, violated.
   - Added `branch_8`: a transit bus straddling the signed shoulder and an unsigned shoulder, violated.
   - Earlier I had already added `branch_3` (an ordinary car on the signed shoulder, violated) and `branch_4` (a car straddling the lane and the median, violated).
2. **VACUOUS**: the ramp lane's marking variants were still unexercised, because it was marked on both sides, so turning off one variant changed nothing. I made the ramp lane marked on its left side only.
3. **OK**.

## Choices the node left open
- **s4 (driving):** written only in the obligation, as `drv_motion_at_rest s` with `p.halt_speed_tolerance`. If I had put "not at rest" in the applicability, the halt witness would come out not applicable instead of compliant.
- **s3:** `ru_subject s` in the applicability.
- **s7, "marked":** a painted type (broken, solid, double_solid, solid_broken, dotted) on the left or right side. It is read through `st_lane_marking [l, side, type]`, which takes any colour.
- **s7, the two lane limbs:** a lane that is not a ramp lane, or a ramp lane. Their union is every marked lane, so nothing is excluded.
- **Subsection 3 exception (s2, s9–s19):** all of the following must hold:
  - s is a listed vehicle;
  - s overlaps some shoulder;
  - every shoulder s overlaps is paved and governed by a regulatory `shoulder_use_permitted` sign whose conditions hold for s;
  - s overlaps no median.

  I required at least one overlapped shoulder so that a listed vehicle off any shoulder (for example in an unmarked area) is not exempted by an empty "every". The controlled-access part of s11 comes from the applicability; it is not restated in the exception.
- **Case `outside_marked_lane`:** `shown` is at rest; `when` is outside a marked lane and not the exception.
- No narrowings declared.

## Why I finished
The gate returned OK. The remaining doubts are recorded in `node_report.json`.
