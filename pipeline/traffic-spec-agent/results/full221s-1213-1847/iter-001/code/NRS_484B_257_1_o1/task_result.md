# NRS_484B_257_1_o1 — task result

**Final verdict: OK** (13 witnesses, 23 names, composes nothing, 1 narrowing declared by the coder).

## Gate runs

1. **VACUOUS**: two obligation leaves never changed a verdict: `rel_occupies s ln` and `st_lane_enters ln x`. These are the lane-first guard of the carrier selection ("a roadway … only where s occupies no lane entering x"). The guard only matters on a non-lane carrier, and the one witness on such a carrier (branch_3) was compliant, so flipping the guard could not change its verdict. **Change:** added `branch_8` (violated): a one-way roadway carrier, with s overlapping a lane that enters no intersection, and s running the stop line.
2. **OK**.

## How the rule is written

- **Class (s05):** `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- **Applicability:**
  - s enters an intersection x (`drv_position_enters_region`).
  - No stop-and-go signal operates for x (s02, negated).
  - Some highway h has priority at x (`drv_road_priority_way_at x h`).
  - At the observation before the entry, s occupied a travel region c that enters x and is governed by a stop or yield sign. c is taken lanes first: a non-lane c counts only if s occupies no lane entering x. "c is a lane" is written as `∃ cl : lane, same cl c`.
  - Not (s is traffic ∧ a police officer's direction governs a travel region s occupies) (s01, negated).
- **"At the observation before the entry":** the language has no `prev` operator, and `since` includes the current observation. I wrote it as `rises (enters s x ∨ ¬φ)`. At an entry observation the disjunction holds, and at the observation before it `enters s x` is false. So the formula is exactly φ at the observation before.
- **Obligation:** written for every intersection x selected as above (with s02 repeated as part of x's selection) and every carrier c, at the observation before the entry. It is `since (¬bound) (motion ∧ atPlace)`:
  - **motion:** `drv_motion_at_rest` with p.halt_speed_tolerance. Where a yield sign governs c and no stop sign does, a deceleration below −p.deceleration_resolution also counts.
  - **atPlace:** checked in the order the words give:
    - a pavement stop line recorded as marking c;
    - else, where c's marks hold no such line, a crosswalk marking c, with the body not overlapping it;
    - else, where they hold neither, x itself, with the body not overlapping it.

    Each place also requires the body within p.stop_point_tolerance (`st_region_geometry_distance`) and the reference point not past the place (`prim_region_offset_along` ≥ 0 along c).
  - **bound:** an entry of s into x, or s on c outside the place's stopping zone upstream (offset > 0 and distance > tolerance).
  - If the search reaches the recording's first observation without finding the act, the verdict is violated.

## Choices the node left open

- **Narrowing declared (s06):** the approach start ("s, on a carrier the place marks, is outside the stopping zone upstream") is read on c, the carrier the duty is owed through. s standing on another carrier that the same mark marks does not end the search for c.
- **Act at the entry itself:** the search starts at the observation before the entry, so an act at the entry observation does not count. The act is due before the event.

## Witnesses

- **Planned:** forbid, permit, idle, blind, branch_1, branch_2, history_boundary.
- **Added:**
  - branch_3: roadway carrier, compliant.
  - branch_4: x's edge as the place, because only a sign-indicated stop line marks c and the crosswalk marks another lane; compliant.
  - branch_5, branch_6, branch_7: re-approach after an earlier act, one each for the stop line, the crosswalk/yield and x's edge; all violated. These exercise the approach-start bound.
  - branch_8: roadway carrier, violated.

## Why I finished

The gate returned OK on the second run. One doubt remains about the form the gate accepted; it is recorded in `node_report.json`.
