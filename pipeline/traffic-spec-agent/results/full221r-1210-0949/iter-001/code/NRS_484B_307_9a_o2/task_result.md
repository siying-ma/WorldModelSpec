# NRS_484B_307_9a_o2 — task result

**Final verdict: OK** (12 witnesses, 16 names, composes nothing).

## Gate runs
1. Skeleton, not counted: `DECLARATION_MISMATCH` because `purposes [] ≠ ['device_instruction']`.
2. Skeleton again, not counted: I ran it by mistake and got the same result.
3. Rule and witnesses written, with `purposes := [.deviceInstruction]` added: **OK**.

## How the rule is written
- **Class (j3):** `ru_aggregate s traffic` and `ru_aggregate s vehicle`.
- **Signal (j1):** some device of the `traffic_signal` kind governs carrier c (`dev_governs`) and shows `circular_red` and a `green_arrow(dir)`. All four directions are listed as disjuncts.
- **Approach (j4):** a `travel_region` c that s occupies and that enters x (`st_lane_enters`), with the signal above. The carrier must be a lane, or, where it is not, no lane s occupies may enter x. "Is a lane" is written as a lane quantifier that names c itself (`.same k c`), because no Boolean `st_lane` atom is available.
- **Selection of x (j4/j5):** one of two things holds.
  - s approaches under the arrow and does not overlap x.
  - `since (occ s x) (enters_region s x ∧ approach-under-arrow)`. `since` includes the present observation, so the entry observation counts. At that observation s's footprint overlaps both the carrier and x.
- **Applicability:** some intersection satisfies the selection.
- **Obligation (j7–j11):** `forallRegion intersection x (selected x → …)`, which writes the whole selection again (rule 3c). For every o other than s, o is a target if either:
  - o is a pedestrian occupying a crosswalk that `st_entrance_of` records as marking a travel region entering x; or
  - o is traffic occupying x.

  For each target, the following must not hold together:
  - a conflict: closest approach within the horizon at a centre distance below the clearance. The pedestrian-crossing parameters apply when o is of the pedestrian aggregate, the general ones otherwise.
  - s is not yielding: it is neither at rest (`drv_motion_at_rest`) nor has `kin_accel_longitudinal ≤ −p.conflict_response_deceleration`.
- **Narrowings:** none. Every choice follows the record.

## Witnesses
- **Planned:** forbid, permit, idle, blind, branch_1, and the purpose on/off pair. The purpose pair is the forbid trace with and without the head.
- **Added:**
  - branch_2 (violated): approach in a lane, conflict with a pedestrian in the near crosswalk.
  - branch_3 (violated): approach on a roadway segment with no lane entering x.
  - branch_4 (violated): entry from the roadway, conflict with a car inside the intersection.
  - branch_5 (not applicable): the head governs only the roadway under an occupied lane that enters x, so the roadway is not an approach carrier.
  - branch_6 (not applicable): s entered under circular green and the arrow comes on while it straddles the lane and the intersection.

## Open doubt (in node_report.json)
- **j1:** "a steady red with a green turn arrow". The record says "a green_arrow", so `green_arrow(straight)` also triggers the rule, although a straight arrow is arguably not a turn arrow.

## Why I finished
The gate returned OK. The node maps every span to claimed names, and I found no defect in the node.
