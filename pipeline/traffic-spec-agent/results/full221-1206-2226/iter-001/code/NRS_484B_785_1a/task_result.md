# NRS_484B_785_1a — task result

## Final verdict
**OK** (gate run 1 of 6): 9 witnesses, 11 names, composes nothing.

## Gate runs
1. `OK` — first run, on the files as first written. No changes after it.

## What was written
- Class of `s`: `ru_aggregate s "DEF-NRS-484B-018::electric_scooter"`.
- Applicability (the record's): moving (`not drv_motion_at_rest s p.halt_speed_tolerance`) ∧
  footprint overlaps a `roadway` or a `bicycle_lane_or_path` region (`rel_occupies`, one quantifier
  per kind) ∧ `kin_speed s ≤ Units.mph 15` ∧ ¬(`asm.local_micromobility_ordinance` ∧ some
  `regulatory_sign` d with `dev_regulatory_sign_code d bicycle_ebike_escooter_prohibited`,
  `prim_conditions_hold d s`, governing (`dev_governs`) some `travel_region` g that s occupies).
  The p1 exception is `lifts_duty`, so it is negated in the applicability.
- Obligation `tt`, `permission := true`, one `permits` case `operate_within_speed`, `shown` = the
  scooter moving, `when := tt` (the case's situation is the whole applicability).
- p3 is a `definition` composition: no call. Its words are carried by the p1 element's atoms.

## Choices the node left open
None beyond the record's mapping, so no narrowings were declared. Implementation details: the
anchoring of the exception's sign runs d → (dev_governs) g → (rel_occupies) s. The `kin.speed` claim
is used both directly (p7) and through `drv.motion.at_rest` (p5).

## Witnesses
permit (roadway, 4 m/s, compliant), idle (roadway, 10 m/s, n/a), blind (speed masked, unknown),
branch_1 (bicycle lane, assumption declared, unconditional prohibition sign governing the lane: n/a),
plus added leaf tests, all compliant: branch_2 (bicycle lane, no sign), branch_3 (assumption declared
false), branch_4 (sign conditions not holding: weekends only, Monday), branch_5 (sign code
`bicycles_prohibited`), branch_6 (sign governs the lane, scooter on the roadway).

## Why I finished
The gate returned OK on the first run. No doubt about the record's mapping is left open, so I did not
write `node_report.json`.
