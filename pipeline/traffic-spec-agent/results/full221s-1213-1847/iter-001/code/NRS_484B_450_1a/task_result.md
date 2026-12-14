# NRS_484B_450_1a — task result

**Final verdict: OK** (gate run 2 of 6). The rule file's header comment changed after that run; the formulas did not.

## Gate runs
1. **CHECK_FAIL**: `st_lane_enters` read its carrier `c` (taken from `travel_region`) without the lane-first guard. I added `laneFirst` (`st_lane c ∨ ¬∃ lane k. rel_occupies s k ∧ st_lane_enters k i`), as the gate prescribed. I also added witness `branch_11`, where a roadway segment is the approach carrier and the subject occupies a lane that enters another intersection, so the guard's inner leaves change a verdict.
2. **OK**: "17 witnesses, 24 names, composes nothing; reported, not judged: 7 witness(es) not decided with the run's library as the rule-set members". The witnesses are judged with their own `setMembers`. With the run's library as `requiredBy`'s range, 7 of them are left undecided. This is expected: the run's library may declare no `requires .halt` case, and `requiredBy` is then unknown.

## Rule
- Class: `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- Applicability: `ru_subject s` ∧ s on a sidewalk ∧ ¬h5 ∧ ¬h6 ∧ ¬h7 ∧ ¬h8, every exception lifts_duty as `exception_kinds` records.
- h5: some other road user of `DEF-NRS-484A-285::traffic` is either
  - in s's path ahead (`drv_interaction_in_path_ahead`) with the surface-gap distance ≤ `p.queue_standstill_gap`, or
  - approaching s (`prim_closest_approach_within`) with a closest-approach distance < `p.conflict_clearance`, both within `p.conflict_horizon`.
- h6: `requiredBy .halt "s"`.
- h7: a police officer's `stop` direction governing a travel region s occupies.
- h8: a stop sign, or a head showing circular_red, red_arrow (any direction) or flashing_red, governing an approach carrier s occupies into an intersection. s's body must be within `p.stop_point_tolerance` of the stop line or crosswalk recorded as marking that carrier, or of the intersection where none is recorded.
- Obligation: `¬ drv_motion_at_rest(s; p.halt_speed_tolerance)`.
- `purposes := [.standingOrParking]`, which the skeleton omitted.

## Choices the node left open
- The surface gap is read as the distance: the 2-argument `rel_surface_gap`.
- "Within p.stop_point_tolerance short of" the mark is read as the ground distance from the body to the mark ≤ tolerance. Which side of the mark s is on is not distinguished; no atom the node claims states it.
- "A red arrow" is written as the four `red_arrow(dir)` spellings in one disjunction.
- `dev.governs` is read on the carrier only, not on the intersection itself, as the applicability states.
- No narrowing is declared.

## Witnesses
- forbid, permit, idle, blind and the two purpose witnesses use a driveway across a sidewalk.
- Branches:
  - 1–3: h5's path-ahead limb, its approach limb, and a pedestrian standing beyond the gap (violated).
  - 4: h6, through a flagger-stop member rule.
  - 5: h7.
  - 6–8: h8 through a stop line, a crosswalk under circular red, and the intersection with no mark.
  - 9–10: a stop line or crosswalk set back more than the tolerance behind s, so no exception holds (violated).
  - 11: the lane-first guard.
- Every witness names the member rule in `setMembers`.

## Doubt
`st_lane` (st.lane) is not among the node's claimed atoms, but the gate's CHECK_FAIL required the lane-first guard that reads it. I recorded this in `node_report.json`.

## Why I finished
The gate returned OK.
