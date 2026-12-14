# NRS_484D_220_1 — task result

**Final verdict: OK** (gate run 1 of 6: `OK — 8 witnesses, 11 names, composes nothing`).

## Gate runs
1. OK. Nothing changed after it.

## Rule as written
- Class of `s`: `ru_aggregate s "DEF-NRS-484A-130::motor_vehicle"`.
- Applicability: the borrowed times (h1/h2) are joined by `or`:
  - (a) `env_darkness`;
  - (b) `env_visibility < p.lamps_required_discernment_distance`;
  - (c) some `regulatory_sign` device `d` whose code is `lamps_on`, with `prim_conditions_hold d s`, that governs (`dev_governs`) a `travel_region` `r` that `s` occupies (`rel_occupies`). `r` is anchored to `s` through `rel_occupies`, and `d` through `dev_governs` to `r`.

  The times are conjoined with the negated h5 exception (lifts_duty): `not (ru_aggregate s DEF-NRS-484A-320::vehicle ∧ drv_motion_standing s [p.halt_speed_tolerance])`.
- Obligation: `sig_headlamp s low_beam ∨ sig_headlamp s high_beam`.

## Choices
- I made no narrowings of my own. The comparison in (b) is strict ("below"), as the record's applicability states it.

## Witnesses
These are the planned ones: forbid (violated), permit (compliant), idle (not_applicable, daylight with 2000 m visibility and no device), blind (unknown, `sig.headlamp` masked) and branch_1 (not_applicable, the car stands at night with its doors observed closed). I added four of my own:
- branch_2 (violated): daylight fog with 50 m visibility, to test limb (b).
- branch_3 (violated): clear daylight with an unconditional lamps_on sign governing the lane, to test limb (c).
- branch_4 (compliant): high beam.

## Why I finished
The gate returned OK on the first run. No doubts remain open.
