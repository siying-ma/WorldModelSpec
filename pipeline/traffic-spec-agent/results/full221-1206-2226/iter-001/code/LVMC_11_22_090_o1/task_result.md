# LVMC_11_22_090_o1 — task result

**Final verdict: OK** (6 witnesses, composes nothing).

## Gate runs
1. Skeleton, unchanged (not counted): `UNUSED_CLAIM` for every claimed name, as expected.
2. Rule and witnesses written (counted run 1 of 6): **OK**.

## How the rule is written
- Class of `s`: `ru_aggregate s "DEF-NRS-484A-130::motor_vehicle"`.
- Applicability: `ru_subject s ∧ rises (sig_door_open s "traffic")`, which covers s1, s2 and the door side in s4.
- Obligation: `∀u. (ru_aggregate u "DEF-NRS-484A-285::traffic" ∧ ¬ drv_motion_at_rest u p.halt_speed_tolerance) → ¬ (prim_closest_approach_within s u p.door_opening_horizon ∧ prim_closest_approach_distance s u p.door_opening_horizon < p.door_opening_clearance)`. This covers "moving traffic" in s4 and the operationalisation of s5. The two primitives tie `u` to `s`.

## Choices the node left open
- **"Other than s".** I wrote no `same u s` exclusion. Core's `closestApproach` gives `none` when the relative velocity is zero, so `prim_closest_approach_within s s` is false on every trace. The subject can never conflict with itself, and a `same` leaf would never change any witness's verdict. The meaning is the same either way. I recorded this as a doubt in `node_report.json`.
- No narrowings declared.

## Witnesses
- The car is parked at the origin facing east. A door opens at t = 1000 ms. The bicycle rides east at 5 m/s.
- **forbid** (violated): the bicycle is on y = 1.5 m. Its closest approach is 1.4 s ahead, at a centre distance of 1.5 m.
- **permit** (compliant): the car is alone.
- **idle** (not applicable): only the curb-side door opens.
- **blind** (unknown): the forbid trace with `sig.door_open` masked.
- **branch_1** (compliant): the bicycle passes wide, on y = 5 m. This tests the distance bound.
- **branch_2** (compliant): the bicycle has already passed and is riding away, so there is no approach ahead. This tests the `within` leaf.

## Why I finished
The gate returned OK on the first counted run.
