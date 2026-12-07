# LVMC_11_22_100 — task result

## Final verdict: OK

## Gate runs
1. `OK` — 12 witnesses, 11 names, composes nothing. First run; nothing changed after it.

## Rule as written
- Class of `s`: `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- Applicability: `ru_subject s ∧ ∃ r : travel_region, rel_occupies s r ∧ (G_ttc(r) ∨ G_flagger(r) ∨ G_closure(r)) ∧ ¬ fact.paving_or_repair_work_on_region(s, r)`, where
  - `G_ttc(r)` = some `temporary_traffic_control` device d with `dev_governs d r` (s5, and the temporary warning sign of s6);
  - `G_flagger(r)` = some `human_direction` device d with `dev_governs d r` and `dev_human_direction_indication d stop` (s6);
  - `G_closure(r)` = some `regulatory_sign` device d with `dev_governs d r` and `dev_regulatory_sign_code d closed_to_traffic` (s6/s7).
- Obligation: `drv_motion_at_rest s` with `p.halt_speed_tolerance`.
- Case `on_marked_pavement`: requires halt, `shown` = the obligation, `when` = `tt` (the record's situation is the applicability itself).
- Purpose: `deviceInstruction`.

## Choices the node left open
- s8 (lifts_duty) is placed inside the region selection, negated for the same `r`: the fact's subjects are the road user and the region, so the exception speaks of the region the rule selects. The obligation names no region, so nothing is repeated there (rule 3c).
- The s6 sign limb is not a separate disjunct: it is read as the temporary-traffic-control disjunct (shared with s5) or the closed_to_traffic regulatory-sign disjunct (shared with s7), as the element maps it.
- I declared no narrowings of my own.

## Witnesses
One eastbound lane (region 10); subject track 1 moving at 10 m/s (drive), 1 m/s (creep) or 0 m/s (halt), with the halt tolerance at 0.1 m/s. The devices are barricades, a flagger showing stop and a closed_to_traffic sign, each recorded as governing lane 10. The paving-work fact is declared false, except in `branch_1`, where it is declared true. In `blind` the barricades' governance is unobserved and `dev.governs` is masked.

## Why I finished
The gate returned OK on the first run, and no doubt about the node's mapping was left open.
