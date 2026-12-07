# LVMC_11_38_120_B — task result

**Final verdict: OK** (`6 witnesses, 6 names, composes nothing`)

## Gate runs
1. OK — first run, on the rule and witnesses as first written. Nothing changed afterwards.

## The rule
- Class of `s` (r5): `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- Applicability: `¬ drv_motion_at_rest(s; p.halt_speed_tolerance)` (r6) ∧ (`env_darkness` (r7/r9) ∨ `env_visibility < 500 ft` (r9/r10)), with the literal written as `Units.feet 500`.
- Obligation (r3, borrowing r2): (`sig_headlamp s low_beam` ∨ `sig_headlamp s high_beam`) ∧ `sig_position_lamp s`.
- Abstraction `equipment_specification_of_observed_use` is kept as the skeleton had it. There are no narrowings, compositions, assumptions or facts.

## Choices the node left open
- The words say "not clearly discernible at a distance of at least five hundred feet". I wrote this as visibility strictly below 500 ft, so visibility of exactly 500 ft does not trigger the duty. The record's own phrase is "below the literal five hundred feet", so I added no narrowing.
- The period after sunset (r7) and the "any other time" clause (r9/r10) are joined by `or`, as the record's applicability states.

## Witnesses
There is one motor vehicle, moving east at 10 m/s over 3 observations (standing still in branch_2). The environment is stated in every scene: either darkness with 1000 m visibility, daylight with 1000 m visibility, or daylight with 50 m of fog.
- forbid: dark, headlamp off, tail lamp lit → violated.
- permit: dark, low beam on, tail lamp lit → compliant.
- idle: daylight, visibility 1000 m, lamps off → not applicable.
- blind: dark, headlamp masked, tail lamp lit → unknown.
- branch_1: daylight fog at 50 m, low beam on, tail lamp off → violated.
- branch_2: dark, speed 0, lamps off → not applicable.

## Why I finished
The gate returned OK, and I have no doubt about whether the record's mapping is faithful.
