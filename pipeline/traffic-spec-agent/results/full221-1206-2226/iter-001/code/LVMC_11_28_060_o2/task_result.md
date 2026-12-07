# LVMC_11_28_060_o2 — task result

**Final verdict: OK** (gate run 1 of 6: "OK — 7 witnesses, 2 names, composes nothing").

## Gate runs
1. OK. No changes were needed after this run.

## Rule
- Class of `s`: `ru_aggregate s "DEF-NRS-484A-320::vehicle"` (s4).
- Applicability: `¬(ru_aggregate s "DEF-NRS-484A-020::authorized_emergency_vehicle" ∧ (fact.emergency_call_response s ∨ fact.pursuit_of_violator s))`. These are s8, s11 and s12, which lift the duty, written negated in the applicability. s6 is the node's residue.
- Obligation: `¬ sig_siren s` (s3, s5, with the node's own observable reading of "use").

## Choices the node left open
None. I added no narrowings.

## Witnesses
- forbid, permit, idle and blind follow the narratives. The idle witness is a bicycle with its siren/bell field set true; the bicycle is not in the vehicle aggregate.
- branch_1 and branch_2 follow the plan.
- I added **branch_3** (not applicable): a police car in pursuit, with the emergency-call fact false and the pursuit fact true. It exercises the `fact.pursuit_of_violator` leaf, which no planned witness reached.

## Why I finished
The gate returned OK on the first run, and no doubt about the node's mapping remains.
