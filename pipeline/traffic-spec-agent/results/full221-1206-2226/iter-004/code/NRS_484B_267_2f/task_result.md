# NRS_484B_267_2f — task result

**Final verdict: OK** (1 gate run of 6).

## Gate runs
1. `OK` — 13 witnesses, 13 names; composes NRS_484B_267_1a, _1b_o1, _1b_o2, _1c. Nothing changed after it.

## How the rule is written
- Class of `s`: `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- Applicability: there is some road user `e` with `not (same e s)`, such that:
  - `e` is `ru_aggregate e "DEF-NRS-484A-020::authorized_emergency_vehicle"`, or both `ru_official_vehicle e` and `ru_official_vehicle_kind e regulatory_agency` hold;
  - `e` shows `sig_warning_lamp e red flashing front`;
  - `e` is moving: `not (drv_motion_at_rest e)` with `p.halt_speed_tolerance`. This one leaf carries t3, f1 and f5, as the record says;
  - `s` and `e` approach each other: `prim_closest_approach_within s e` (`p.siren_warning_horizon`) holds, and `prim_closest_approach_distance s e` is at most `p.siren_warning_clearance`.

  This whole condition is conjoined with the t8 exception, negated: no `human_direction` device (also checked with the `dev_human_direction` atom) of role `police_officer` gives an indication **and** governs (`dev_governs`) a `travel_region` (`st_travel_region`) that `s` occupies (`rel_occupies`).
- Obligation: the four compliance compositions `.rule "NRS_484B_267_1a" / "_1b_o1" / "_1b_o2" / "_1c"`, each with `s ↦ s`, joined by "and".
- No narrowings were declared.

## Choices the node left open
- **t8, "giving any indication":** I wrote this as a disjunction over every `HumanIndication` value: stop, proceed, slow, and turn(left / right / straight / u_turn). If an officer's indication is not observed, the exception is unknown rather than taken to hold. This is recorded as a doubt in `node_report.json`.
- **Witnesses:** no witness scene builds a highway region. The rules of subsection 1 that need one (`1b_o1`, and through it `1c`'s position check) are therefore not engaged in them. I chose this because the values of their own parameters (`p.pull_over_time`, `p.pull_over_edge_offset`, `p.conflict_horizon`, …) are not in this task's reading. As a result:
  - `forbid` is violated through `1a`: `s` is not at rest and the conflict approach is 1–3 s away at distance 0.
  - `permit` is compliant because `s` stays at rest at the right side of its lane while the ambulance passes 4 m to its left.

  The pull-over position itself is not exercised by these witnesses (also noted as a doubt).
- **Added branches beyond the plan:**
  - `branch_3` (violated): an official vehicle of a regulatory agency.
  - `branch_4` (not applicable): an official utility vehicle.
  - `branch_5` (not applicable): a police officer directs `s`'s lane.
  - `branch_6` (violated): the officer directs only the other lane.
  - `branch_7` (not applicable): the closest approach is 8 m, more than the clearance.
  - `branch_8` (not applicable): `e` is slower than `s`, so they never close.
  - `branch_9` (violated): a flagger directs `s`'s lane, and a flagger is not a law enforcement officer.

## Why I finished
The gate returned `OK` on the first run. The remaining doubts are in `node_report.json`.
