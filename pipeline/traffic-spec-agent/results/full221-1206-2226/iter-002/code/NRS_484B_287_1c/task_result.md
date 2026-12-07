# NRS_484B_287_1c — task result

**Final verdict: OK** (16 witnesses; composes NRS_484B_290_o1; no_effect entries for o2 and o3 checked).

## Gate runs
1. Skeleton, unchanged (not counted): CHECK_FAIL — the o1 exception composition was missing. Expected, since nothing had been written yet.
2. Rule and witnesses written: **OK**. Nothing was changed after this run.

## How the rule is written
- **Class (r4):** `ru_aggregate s "DEF-NRS-484A-165::pedestrian"`.
- **Applicability (r2, r3, r1):**
  - s overlaps no intersection.
  - Every crosswalk s overlaps is marked (`st_crosswalk_marked`).
  - s overlaps some lane c, and c lies on a highway h (`st_on_way`).
  - Two intersections lie on h: x1 with `prim_region_offset_along(s, x1, c) > 0` and x2 with an offset `< 0`. No intersection y on h has an offset strictly between theirs.
  - Devices are in operation at both x1 and x2. At each, that means one of:
    - `stop_go_signal_operating(x)`, or
    - some travel region r with `st_lane_enters(r, x)` that is a `yield_controlled_carrier`, or
    - some traffic signal head showing `flashing_yellow` that `dev_governs` x, or governs such an entering travel region.
  - Finally `¬∃ v. ruleApplies NRS_484B_290_o1 {p ↦ s, s ↦ v}`.
- **Obligation (r5, r6 meets_duty):** `(∃ roadway occupied → ∃ lane l occupied ∧ moves_along_carrier(s, l; p.halt_speed_tolerance, p.pedestrian_along_way_tolerance)) ∨ ∃ crosswalk occupied and marked`.

## Choices left open
- **Unmarked crosswalk:** I read the crosswalk's "marked" attribute through `st_crosswalk_marked`, which is the attribute accessor of the claimed `st.crosswalk`.
- **Adjacency:** "No intersection between" is written as a strict comparison of offsets. x1 and x2 themselves therefore don't exclude each other.
- **Narrowings:** I added none. Each span is written as the record maps it.

## Witnesses
The 10 planned witnesses each give their planned verdict. I added six more to exercise individual leaves:

| Witness | What it shows | Expected |
|---|---|---|
| branch_3 | stop signs on the entering lanes | violated |
| branch_4 | flashing-yellow heads governing the intersections directly | violated |
| branch_5 | flashing-yellow heads governing the entering lanes | violated |
| branch_6 | pedestrian in an unmarked crosswalk at the intersection edge | not_applicable |
| branch_7 | pedestrian's body overlapping an intersection | not_applicable |
| branch_8 | an intersection with no device lies between the pedestrian and the signalised one behind | not_applicable |

One simplification: **no_effect_2_target** reuses the scene of branch_2, a vehicle approaching a blind pedestrian. The narrative describes a vehicle that "halted … moves on", and the scene does not show that sequence. NRS_484B_290_o3's applicability is word for word o1's, so the scene only needs o3 to apply, and the gate confirmed that it does.

## Why I finished
The gate returned OK on the first counted run, and no doubt about the node's mapping remained open.
