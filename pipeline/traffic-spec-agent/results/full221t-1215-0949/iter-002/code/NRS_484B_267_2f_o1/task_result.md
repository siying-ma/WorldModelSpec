# NRS_484B_267_2f_o1 — task result

**Final verdict: OK** (13 witnesses; composes NRS_484B_267_1a, _1b_o1, _1b_o2, _1c).

## Gate runs
1. `OK` — first full write of rule and witnesses.
2. `OK` — after adding the per-span "how written" notes to the rule header (comment only).

## The rule
- Class of s: `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- Applicability: some road user e ≠ s that is of the authorized-emergency-vehicle aggregate, or a
  `ru_official_vehicle` of kind `regulatory_agency` (t2/t9); shows a lit red, flashing, front-facing
  `sig_warning_lamp` (t5/t6); approaches s within `p.siren_warning_horizon` to a closest-approach
  centre distance below `p.siren_warning_clearance` (t1); is not at rest (`drv_motion_at_rest`,
  `p.halt_speed_tolerance`; t3/t10/t17); and has s ahead along its heading (`rel_bearing e s ahead`; t10).
  The t8 exception is negated: no `human_direction` device of role police_officer governs a
  `travel_region` that s occupies.
- Obligation: `ru_subject s` ∧ `.rule` of the four subsection 1 rules, each with s ↦ s (t11, t12).

## Choices the node left open
- t3, t10 and t17 all map to "e not at rest". I wrote that conjunct only once, because the record
  says these spans are the same fact.
- t11 claims `ru.subject`. The only place it fits is as a conjunct of the obligation, so that's
  where it goes.
- No narrowings of my own.

## Witnesses
These are the planned forbid, permit, idle, blind, branch_1 and branch_2, plus some extra branch
witnesses. Each extra one changes a single leaf:
- branch_3: s is not ahead of e (bearing).
- branch_4: e is an official vehicle of a regulatory agency (violated).
- branch_5: a police officer's direction applies.
- branch_6: the closest approach is above the clearance.
- branch_7: the closest approach is beyond the horizon.
- branch_8: e shows a blue lamp.
- branch_9: e is an official vehicle of a kind other than regulatory agency.

branch_1 has e at rest on the shoulder, facing s, so that the only thing failing is e's motion.

## Why I finished
The gate returned OK. I left two doubts for review in `node_report.json`:
- the `ru.subject` conjunct on t11;
- the t8 exception reads the officer's role only, while the composed subsection 1 rules also need
  a proceed/turn indication. No witness drives 1b_o1, 1b_o2 or 1c to a violation, and the gate
  accepted that.
