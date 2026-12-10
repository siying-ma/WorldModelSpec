# NRS_484B_307_9a_o2 — task result

**Final verdict: OK** (7 witnesses, 15 names, composes NRS_484B_307_9b)

## Gate runs
1. (uncounted, skeletons unchanged) `CHECK_FAIL`: no formula read `NRS_484B_307_9b`'s case as an exception. That was expected, since the skeleton held only placeholders. I then wrote the rule and the witnesses.
2. `OK`.

## How the rule is written
- **s1**: the class requires membership of both the traffic and the vehicle aggregates.
- **t1 + c1** (the applicability) is one formula over an intersection x:
  `since (occupies s x) (facing(x) ∧ (enters_region s x ∨ ¬ occupies s x))`.
  - `facing(x)` means s overlaps a travel region c that enters x, and a traffic signal head h governing c shows circular_red together with a green_arrow pointing left, right or u_turn.
  - When s is outside x, this reduces to the approach limb.
  - When s is inside x, it is the within limb: at its latest entry, or at the observation just before it, s was on such a carrier.
  - "Other than an intersection" is decided by the scene, not written out. An intersection carries no `st_lane_enters` record. A head that governs only a carrier does not govern x. So c = x is never selected.
- **o1, c2–c5, l1, l2** (the obligation) selects x again with the same whole selection. Then, for every other road user u, if u is in conflict with s, s must be at rest (`drv_motion_at_rest`) or decelerating by at least `p.conflict_response_deceleration`. A road user u counts when either:
  - u is a pedestrian within a crosswalk that marks the entrance of a travel region entering x, and the first assumption holds; or
  - u is traffic within x, and the second assumption holds.

  Which thresholds apply depends on u:
  - The pedestrian horizon and clearance apply when u is of the pedestrian aggregate.
  - The general horizon and clearance apply otherwise.

  These are two separate limbs because a primitive's horizon must be a constant term.
- **r1**: `NRS_484B_307_9b` case `proceed_on_unchanging_red_arrow` is written as `.or <duty> (.ruleCase …)` in the obligation.
  - The record's obligation says the case "meets the duty".
  - The gate's check asks only that the case's holding can only remove a violation.
  - In this position, a case that cannot be decided does not make a witness unknown where the yield is shown anyway.
- No narrowings were declared.

## Witnesses
| Witness | Expected | What it shows |
|---|---|---|
| `forbid` | violated | Conflict with a pedestrian during the approach |
| `permit` | compliant | s brakes at 3 m/s², then halts while the pedestrian is still in conflict, exercising both ways to yield |
| `idle` | not applicable | Circular red alone |
| `blind` | unknown | `dev.traffic_signal` masked |
| `branch_1` | compliant | Motorcycle waits through two green phases of the crossing road, then brakes at 2 m/s² for a pedestrian |
| `branch_2` | violated | Motorcycle never stops; it conflicts with a pedestrian on the far crosswalk while fully inside x. The carrier is selected through the observation before the entry, and the 9b case is false |
| `branch_3` | violated | The arrow lights exactly as s enters x; the conflict is with a car crossing x. This exercises the entry-observation path and the traffic limb |

## Why I finished
The gate returned OK.

One point is not settled: in `branch_1` I could not confirm that the 9b case actually holds, because I may not read 9b's formulas. That witness is compliant whether or not the case holds, because s yields.
