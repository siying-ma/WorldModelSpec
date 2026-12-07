# LVMC_11_40_100_o2 — task result

**Final verdict: OK** (gate run 1 of 6: `OK — 10 witnesses, 8 names, composes nothing`).

## Gate runs
1. OK — first run, on the rule and witnesses as described below. Nothing changed after it.

## How the rule is written
- Class of `s` (s1): `ru_aggregate s` for each of the three admitted ids (bicycle, electric bicycle, electric scooter), joined by `or`.
- Applicability: (s2) some region of kind `roadway` that `s` occupies (`rel_occupies`), and (s7–s9) some road user `v` that `s` passes (`drv_interaction_passes_alongside s v` with p.following_heading_tolerance and p.halt_speed_tolerance), where `v` is a vehicle (`ru_aggregate v DEF-NRS-484A-320::vehicle`) and is either standing (`drv_motion_standing v`) or proceeding in the same direction (`not drv_motion_at_rest v` and `rel_same_direction s v`).
- Obligation (s5/s6, surrogate): for every road user `v` selected in the same way, the lateral component of `rel_surface_gap s v` is ≥ p.bicycle_passing_clearance. The obligation repeats the applicability's full selection of `v`.

## Choices the node left open
- None that needed a narrowing. s9 is written as the element maps it, so `rel_same_direction` appears explicitly even though `passes_alongside` already reads the same alignment with the same tolerance.

## Witnesses
The scenes have a roadway of y ∈ [0, 10] m with a shoulder below it, and a car 1.8 m wide centred on y = 1.0. The planned scenarios are forbid, permit, idle, blind and branch_1. I added these:
- branch_2: an e-scooter passes a slower car closely (violated)
- branch_3: an e-bike passes a standing car with clearance (compliant)
- branch_4: a bicycle passes a slower bicycle, which is not a vehicle (not applicable)
- branch_5: a bicycle on the shoulder passes a car closely (not applicable)
- branch_6: a bicycle is behind a standing car and not yet abreast of it (not applicable)

## Why I finished
The gate returned OK on the first run and no doubt about the node's mapping is left open.
