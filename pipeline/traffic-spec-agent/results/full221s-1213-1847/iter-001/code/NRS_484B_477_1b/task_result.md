# NRS_484B_477_1b — task result

**Final verdict: OK** (18 witnesses, 30 names, composes nothing). Used 3 of 6 gate runs.

## Gate runs
1. **CHECK_FAIL**: the device exception's carrier (ranged over `travel_region`, taken from `s`'s occupancy) had no lane-first guard. Fix: added `st_lane carrier ∨ ¬∃ lane l. rel_occupies s l ∧ st_lane_enters l junction`, as the gate asked.
2. **VACUOUS**: the guard's two inner leaves moved no witness. Fix: added `branch_12` (violated). In it, `s` is on lane 20, which enters intersection 30 and has no recorded mark, so it fails the stop-point tolerance. The alley surface is also recorded as roadway 13, an approach segment with a stop line 2.75 m ahead of `s`. The guard makes the lane decide, so the roadway beneath it is not an approach carrier.
3. **OK**.

## How the rule is written
- **Class:** `ru_aggregate s DEF-NRS-484A-320::vehicle`.
- **Applicability:**
  - `ru_subject s`
  - `s` occupies an alley
  - `¬asm.in_business_district` (span c0)
  - `¬asm.local_alley_ordinance` (span e0, lifts_duty)
  - the width left is below 10 ft on **both** sides. "The larger of the two sides below the literal" is the same as each side below it.
- **What makes one side below 10 ft** (any one is enough):
  - **Road edge:** an edge on that side (signed `prim_region_lateral_offset`) with offset minus half `s`'s width below the literal. This is written doubled (`2·offset − width < 2·10 ft`) so that no number other than the literal enters the rule.
  - **Another road user:** a member of the traffic aggregate, at rest, abreast (`rel_longitudinal_overlap > 0`), on that side (`rel_bearing` "y" sign), with `rel_surface_gap` "lateral" below the literal.
  - **Obstruction:** see the doubt on c1 below.
  - A side with no edge and no abreast body is not short.
- **Obligation:** `¬at_rest s`, or one of the exceptions in DEF-NRS-484A-260:
  - **Queue or conflict:** another road user of the traffic aggregate is in `s`'s path ahead within `p.queue_standstill_gap` (surface-gap distance), or approaches within `p.conflict_horizon` to a closest-approach distance below `p.conflict_clearance`.
  - **Police officer:** a `police_officer` directing `stop` governs a travel region `s` occupies.
  - **Stop sign or signal:** a stop sign, or a signal showing circular_red / red_arrow(any) / flashing_red / circular_yellow, governs the approach carrier or the intersection itself. `s` does not occupy the intersection, and is within `p.stop_point_tolerance` of a stop line or crosswalk recorded as marking that carrier. Where none is recorded (decided through `forallRegion`), it is within that tolerance of the intersection.
- `purposes := [.standingOrParking]`, as the record declares (the skeleton left this out).
- No narrowings were declared.

## Choices left open, and doubts (in `node_report.json`)
- **c1, obstruction "abreast":** the record maps "abreast" to `rel.longitudinal_overlap`, `rel.bearing` and `rel.surface_gap`, but these take only two road users, and an obstruction is a region. I wrote it with c1's claimed region atoms instead:
  - lateral offset of the side's sign;
  - `st_region_geometry_distance < 10 ft`;
  - abreast as `2·distance + width ≤ 2·|offset|`.

  The planner should consider re-mapping this limb.
- **o1, lane guard:** the gate-required guard reads `st.lane`, which o1 does not claim. The gate accepted it.

## Witnesses
| Witness | Expected | What it exercises |
|---|---|---|
| forbid, purpose_halt | violated | both edges are 1.6 m from the body in the 5 m alley |
| permit, purpose_move | compliant | `s` drives through at 3 m/s |
| idle | not applicable | wide alley, `s` against the right edge, 10 m free on the left |
| blind | unknown | geometry masked |
| branch_1 | violated | right edge, plus a car abreast on the left |
| branch_2 | not applicable | business district declared |
| branch_3 | violated | obstruction on the left, car on the right |
| branch_4 | violated | left edge, obstruction on the right |
| branch_5 | compliant | queue ahead |
| branch_6 | compliant | conflict |
| branch_7 | compliant | police officer |
| branch_8 | compliant | stop sign on the carrier, stop line |
| branch_9 | compliant | red signal on the intersection, crosswalk |
| branch_10 | compliant | stop sign on the intersection, no recorded marks, distance to the intersection |
| branch_11 | compliant | yellow signal on the carrier, stop line |
| branch_12 | violated | lane-first guard |

## Why I finished
The gate returned OK. The two doubts above can't be settled in the code session, so they are recorded in `node_report.json` for review.
