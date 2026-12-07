# NRS_484B_557_o1: task result

**Final verdict: OK** (5 witnesses, 12 names, composes nothing)

## Gate runs
1. Baseline on the untouched skeletons. Result: `UNUSED_CLAIM`. This run was not counted against the budget, because the files were identical to the skeletons.
2. With the rule and the witnesses written. Result: **OK**. Nothing changed after this run.

## How the rule is written
- **Class (x4):** `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- **Applicability (x1–x3):** s occupies some `travel_region` c that a `stop_sign` governs. Some `railway_crossing` r of kind `railroad` lies on a `highway` that c also lies on (`st_on_way` for both). r is ahead of s along c (`prim_region_offset_along > 0`). The helper `approach c r` holds this selection for one c and one r. The obligation uses the whole selection again.
- **Obligation (x5),** written for every crossing r and every carrier c, so the duty is owed through each carrier:
  - **Event:** s is within 15 ft of r now (`st_region_geometry_distance < 15 ft`). At the previous observation it was at least 15 ft away and `approach c r` held. This is written as `inside ∧ rises(inside ∨ ¬approach)`.
  - **Act:** `drv_motion_at_rest(p.halt_speed_tolerance)` ∧ `approach c r` ∧ distance between 15 ft and 50 ft.
  - **Search end:** the approach start (`approach c r` with distance over 50 ft), or an earlier occurrence of the event.
  - **Verdict at the event:** the search has to start from the observation before the event, and the language has no "previous observation" operator. I read that observation through `rises`:
    - At the event, `found = (¬end) S act` is decided false and `missed = (¬act) S end` is decided true.
    - So `rises ¬found` equals `found` at the previous observation, and `¬rises missed` equals `missed` there.
    - The result is `rises ¬found ∨ definedWhen(¬rises missed, ff)`. It is compliant where the act is found, violated where the search end is reached first, and unknown only where the search runs back to the first observation.
- I used only the two literals 15 ft and 50 ft (`Units.feet`) and zero. I declared no narrowings.

## Choices the node left open
- **Where the event goes:** it is the antecedent of the obligation, not part of the applicability. That keeps the regions (rule 3c) and the per-carrier quantifier in one formula. A consequence is that an instant inside the applicability with no event reads compliant (see `node_report.json`).
- **"Previous occurrence of the event"** is counted per carrier: it is the event through the same carrier c.

## Witnesses
- **Setup:** one lane running east, a railroad crossing at x ∈ [0, 6], and a stop sign that governs the lane. There are 9 observations, 1 s apart. The car starts 98 m from the crossing.
- **forbid:** the car never stops. Result: violated.
- **permit:** the car is at rest 9 m (≈29.5 ft) from the crossing for two observations, then crosses. Result: compliant.
- **idle:** the stop sign governs nothing. Result: not applicable.
- **blind:** same as permit with `kin.speed` masked. Result: unknown.
- **branch_1:** the car is at rest 2.4 m (≈7.9 ft) from the crossing, then crosses. Result: violated.

## Why I finished
The gate returned OK on the first counted run. I left one doubt for review in `node_report.json`.
