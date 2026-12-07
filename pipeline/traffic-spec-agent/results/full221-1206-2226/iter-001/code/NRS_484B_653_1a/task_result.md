# NRS_484B_653_1a — task result

**Final verdict: OK** (9 witnesses, 13 names, composes nothing).

## Gate runs
1. (uncounted: files identical to the skeletons) `UNUSED_CLAIM` on every claimed name. This was the untouched skeleton.
2. `OK`: the first run after writing the rule and the witnesses. Nothing changed after it.

## How the rule is written
- Class of `s`: `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- Applicability: `ru_subject s` ∧ ¬`drv_motion_at_rest s (p.halt_speed_tolerance)` ∧ (∃ highway h, `rel_occupies s h` ∨ `asm.on_premises_open_to_public`).
- Obligation: ¬(conflict ∧ `kin_accel_longitudinal s > -p.conflict_response_deceleration`). A conflict is one of:
  - ∃ u ≠ s with (`prim_closest_approach_within s u H` ∧ `prim_closest_approach_distance s u H < p.conflict_clearance`) ∨ `rel_contact s u`;
  - ∃ obstruction o, or ∃ fire_hydrant f, with `st_region_geometry_distance s · ≤ 0` ∧ `rel_contact_structure s ·`.

## Choices the node left open
- **Writing the two primitives:** the distance is conjoined with `within`, because the distance is undefined where there is no approach within the horizon.
- **Contact with a structure:** this is written as `rel_contact_structure`, conjoined with the outline's ground distance from `st.region_geometry` (≤ 0). That is the convention's "the outline from st.region_geometry", and it also ties the region to `s`. The two leaves agree wherever both are observed.
- **Narrowings:** I declared none of my own.
- **`branch_1`:** the trace declares the premises assumption **false** (a private yard). If the assumption were undeclared it would be unknown, and the applicability would then be unknown rather than not_applicable. This is recorded as a doubt in `node_report.json`.
- **Added witnesses, so that every leaf is exercised:**
  - `branch_2`: off the highway, premises declared public → violated.
  - `branch_3`: contact with a car alongside at the same velocity, with no approach → violated.
  - `branch_4`: driving over debris → violated.
  - `branch_5`: touching a fire hydrant's outline → violated.

## Why I finished
The gate returned OK.
