# NRS_484B_227_1_o2 — task result

## Final verdict: OK

## Gate runs
1. `OK` — 9 witnesses, 8 names, composes nothing. No changes after it.

## How the rule is written
- Class (f1): `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- Applicability (f2): some `highway` region `h` that s occupies, with some `median_or_divider`
  region `d` lying on it (`st_on_way d h`).
- Obligation (f5 + f6 meets_duty): for every highway `h` s occupies and every median or divider `d`
  lying on `h` that s occupies: `drv_motion_at_rest s p.halt_speed_tolerance`, or `d`'s opening
  attribute holds, or s occupies some `intersection`. The applicability's selection of `h` and `d` is
  written again in the obligation (rule 3c); the exception is carried per region `d`.
- Case `within_dividing_section` (requires halt): s occupies a highway and a median on it whose
  opening does not hold, and occupies no intersection; `shown` is s at rest.

## Choices
- No narrowings of my own: every span is written as the record maps it. The intersection of f6 is
  any intersection s occupies, as the record states (not tied to the highway by `st_on_way`, which f6
  does not claim).
- Witnesses: highway 10 (x 0..200, y -20..20), median 20 (y -1..1) on it, opening false except in
  `branch_1`; `branch_2` (added, compliant) adds intersection 30 across the median to exercise the
  intersection leaf. The car crosses the median northward at x = 50 at 6 m/s, 0.8 m/s or at rest;
  `permit` drives east at y = 5, clear of the median; `idle` has no median; `blind` masks `kin.speed`.

## Why I finished
The gate returned `OK` on the first run.
