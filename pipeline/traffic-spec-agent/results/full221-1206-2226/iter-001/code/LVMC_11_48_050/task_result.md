# LVMC_11_48_050 — task result

**Final verdict: OK** (9 witnesses, 9 names, composes nothing)

## Gate runs
1. OK — first run, on the rule and witnesses as described below. No changes after.

## How the rule is written
- Class of `s`: `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- e2: `ru_unladen_mass s > 8000 lb` (`Units.pounds 8000`, kilogram unit), strict for "in excess of".
- e4: `∃ h:highway. rel_occupies s h`.
- e4b / e6 / e7: the three declared assumptions.
- e5 (lifts_duty, negated in applicability): `¬ ∃ r:travel_region. rel_occupies s r ∧ ∃ d:regulatory_sign. dev_governs d r ∧ dev_regulatory_sign_code d truck_route`.
- e8 (lifts_duty, negated in applicability): `¬ fact.special_movement_permit [s]`.
- e3 obligation: `drv_motion_at_rest s p.halt_speed_tolerance`.
- Case `heavy_vehicle_on_residence_street_at_night`: requires halt, `when := tt` (its situation is the full applicability), `shown :=` the obligation.

## Choices left open
None beyond the record; no narrowings of my own. In the witnesses, every base scene has a
`no_parking` regulatory sign governing the lane so the sign-code leaf is decided (and exercised by
`branch_1`, where the code is `truck_route`). Blind leaves the unladen mass unrecorded and masks
`ru.unladen_mass`.

## Why I finished
The gate returned OK on the first run; no doubt remains open.
