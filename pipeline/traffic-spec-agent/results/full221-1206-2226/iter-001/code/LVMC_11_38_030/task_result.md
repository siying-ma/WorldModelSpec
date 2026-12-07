# LVMC_11_38_030 — task result

**Final verdict: OK** (8 witnesses, 5 names, composes nothing)

## Gate runs
1. Skeleton unchanged (not counted): `DECLARATION_MISMATCH` — case `ridden_on_sidewalk` missing. Then I wrote the rule, its case and all the witnesses.
2. `OK`.

## The rule
- Class of `s` (f1, f2): `ru_aggregate s "DEF-NRS-484A-135::motorcycle"` ∨ `ru_moped s`.
- Applicability (f5): `.asm "asm.within_city_limits"`, which is the record's applicability (class + assumption).
- Obligation (f3, f4): `onSidewalk → drv_motion_at_rest s [p.halt_speed_tolerance]`, where
  `onSidewalk := ∃ w : sidewalk. st_sidewalk w ∧ rel_occupies s w`. The record places the sidewalk condition in the
  obligation ("At every observation at which the subject's footprint overlaps a sidewalk …"), so an observation
  off every sidewalk is compliant, which the `permit` witness expects.
- Case `ridden_on_sidewalk` (requires halt): `when := onSidewalk`, `shown := atRest`.
- No narrowings: every span is written as the record maps it.

## Choices the node left open
- **`idle` subject.** The narrative calls for a passenger car (`ru.motor_vehicle`). In the run's reading, `motor_vehicle` is
  *unresolved* under `DEF-NRS-484A-135::motorcycle`. A road user carrying only that class therefore makes the class
  formula unknown, not false, and the verdict could not be `not_applicable`. I used a stand-up electric scooter instead.
  It is not listed under that aggregate, so the class formula is false, and it is not a moped. The element's justification
  also excludes it explicitly (LVMC 11.02.083). I recorded this as a doubt in `node_report.json`.
- **Extra witness `branch_1`** (not_applicable): a motorcycle rides along a sidewalk with `asm.within_city_limits` declared
  false. This exercises the assumption leaf directly.
- Geometry: a roadway with a sidewalk beside it. The subject's footprint lies wholly inside one of the two regions, so
  occupancy comes from the polygons. Speeds are 5 m/s (riding), 0.5 m/s (creeping) and 0 m/s (standing), against a
  tolerance of 0.1 m/s.

## Why I finished
The gate returned `OK` on the first counted run.
