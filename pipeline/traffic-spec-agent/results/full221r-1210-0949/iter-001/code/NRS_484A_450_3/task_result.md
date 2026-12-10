# NRS_484A_450_3 — task result

**Final verdict: OK** (18 witnesses, composes nothing). Gate runs used: 3 of 6.

## Gate runs
1. **VACUOUS**: applicability leaves 7, 8 and 18 (the crosswalk and intersection-edge branches of the approach-start mark inside the conflict search) and obligation leaves 3 and 4 (the "no occupied lane enters x" guard on non-lane carriers). Only the rule's witnesses changed after this run: I added `branch_9` (crosswalk) and `branch_10` (no mark), where the conflict happens only before the approach start (not_applicable), and `branch_11`, where the lane and the roadway beneath it are both governed and the car halts at the lane's stop line (compliant).
2. **VACUOUS**: obligation leaves 3 and 4 again. In `branch_11` the roadway's own approach start came after the only conflict, so the guard could not matter. I retimed the cross car so the conflict falls after the halt, inside the roadway's search window.
3. **OK**.

## How the rule is written
- **e1**: `ru_aggregate s DEF-NRS-484A-320::vehicle`.
- **e2**:
  - x is an intersection that s enters (`drv_position_enters_region`).
  - c is a `travel_region` that s occupies and that enters x (`st_lane_enters c x`). It must be a lane (some `lane` region is c via `same`), or no occupied lane may enter x.
  - A `yield_sign` must govern c (`dev_governs`).
  - All of this is read at the observation before the entry, using `atPrevious φ := rises (¬φ ∨ rel_occupies s x)`. At an entry observation this equals φ at the previous observation, because the second disjunct is true now and false then.
- **e3** (operationalization): at some observation of the searched approach, s is off x and some other member u of `DEF-NRS-484A-285::traffic` satisfies `prim_closest_approach_within s u p.conflict_horizon` with `prim_closest_approach_distance < p.conflict_clearance`.
- **e4**: places are checked in the record's order:
  1. The crosswalk recorded as marking c: s off it, short of it along c, within `p.stop_point_tolerance` of it.
  2. Where no crosswalk marks c, a pavement stop line marking c: s not past it (offset ≥ 0) and within the tolerance.
  3. Where neither exists, x itself: s off x, short of it, within the tolerance.

  The halt is `drv_motion_at_rest`.
- **Search** (`since`): runs back from the observation before the entry. It stops at the later of:
  - the approach start (s on c, offset > 0 and distance > tolerance to the governing mark, using the same place order), or
  - s's previous entry into x.

  Both end points are included, and the recording's start counts as false. The same search bounds the conflict.
- **Obligation**: repeats the whole selection of x and c, and the halt is owed through every selected carrier (`forallRegion`).
- `purposes := [.deviceInstruction]`. No narrowings were declared.

## Choices the node left open
- **Previous-observation reading**: the language has no "previous" operator, so I built one from `rises` (`atPrevious`).
- **Entry observation excluded from the halt search**: the search starts at the observation before the entry. The entry observation itself can't hold a halt at place (3), because s is in x there. It could only hold one at a crosswalk or stop line while overlapping x.
- **The x branch**: where neither mark exists, "short of it" is offset > 0 along c.

## Why I finished
The gate returned OK. One doubt about form is in `node_report.json`.
