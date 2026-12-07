# NRS_484D_165_3 — task result

**Final verdict: OK** (gate run 1 of 6: "OK — 7 witnesses, 10 names, composes nothing").

## Gate runs
1. OK. This was the first run, with the rule and witnesses written as described below. Nothing changed after it.

## The rule
- Class of `s`: `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- Applicability is the conjunction of three parts:
  - c3: `drv_motion_at_rest s [p.halt_speed_tolerance]`.
  - c4: a highway region `h`, and a region `r` of kind `roadway` or `shoulder`, such that `rel_occupies s r` and `st_on_way r h` both hold. The two kinds are written as two disjuncts with the same relations.
  - c6 with c8: `env_darkness` or `env_visibility < Units.feet 1000`.
- Obligation (c10/c11): `sig_position_lamp s`.
- c5 is left as the record's residue. The record's abstraction `equipment_specification_of_observed_use` stays as the harness wrote it.

## Choices left open
None that needed a narrowing. I wrote the record's mapping as it stands. Following the record's reasoning, time (c) (an official traffic-control device) is not read.

## Witnesses
The scene is a highway region (10) holding a roadway (11) and a shoulder (12); both lie on the highway (`ways`). The subject is a motor vehicle at rest. The scenarios:
- **forbid:** night on the roadway, lamps unlit.
- **permit:** the same scene with the lamps lit.
- **idle:** daylight in clear air.
- **blind:** darkness unobserved, visibility 5000 m.
- **branch_1:** daylight with a `lamps_on` sign governing the roadway.
- **branch_2:** fog (visibility 50 m) with the vehicle wholly on the shoulder, lamps unlit.
- **branch_3:** night with the vehicle moving at 15 m/s.

## Why I finished
The gate returned OK on the first run. I have no open doubt about the node, so I wrote no `node_report.json`.
