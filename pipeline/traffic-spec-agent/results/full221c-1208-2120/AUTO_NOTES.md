# Feedback from iteration 2

`NRS_484B_560_7b_o1`: revised by a repair session; validated beside this iteration's plan, and coded again if it passes
`LVMC_11_52_130_A13`: the repair session withdrew it — the vocabulary lacks atom `A relation between a road user and a control device: the ground distance from a road user's body outline (placed by its position, heading and extent) to the location of a device (its head or sign face), in m, unknown where either is unobserved. h8 'Within thirty feet of any official traffic control signal or device' singles out every device of the scene by its nearness to the subject's vehicle, whatever regions the device governs. The only way the vocabulary ties a quantified device to the subject is dev.governs on a region the subject occupies or is near; a distance computed by hand from dev.position and kin.position/kin.heading/kin.extent is not accepted as tying the device to the subject (gate UNANCHORED_VARIABLE on the device variable, four runs). No relation atom carries the device-to-road-user distance the words state.` for span h8; gap G19 filed, law blocked
`NRS_484B_267_2d`: revised by a repair session; validated beside this iteration's plan, and coded again if it passes
`LVMC_11_30_130_o2`: the repaired record kept a defect; the law is returned to the planner — LVMC_11_30_130_o2: span b5 (standard) is carried by 2 entries, must be exactly one — words that need two carriers need another cut of the text: a repair withdraws the record as a plan defect (`kind: "plan"`)
`NRS_484B_307_9a_o2`: revised by a repair session; validated beside this iteration's plan, and coded again if it passes
`NRS_484B_270_1`: the repair session withdrew it — the vocabulary lacks operator `an operator stating that a road user other than the subject (the rider b) complies with every rule engaged for it, when some rule in that set reads a declared intention: Rule.check refuses `lawful` naming any road user but the subject whenever a rule of its set reads a declared intention, and the scope 'every' (the only scope that matches the unqualified word 'lawfully') contains such rules; a narrower scope (subject_class on the bicycle, electric bicycle or electric scooter aggregates) would drop the rules that bind riders through other aggregates (traffic, the LVMC cycle aggregates, rules read as_class vehicle) and may itself contain the intention-reading rule NRS_484B_777_1 ('when preparing to turn left'), so it would narrow the condition` for span f5; gap G20 filed, law blocked
`NRS_484B_307_7a_o1`: the repaired record kept a defect; the law is returned to the planner — NRS_484B_307_7a_o1: span st1 (standard) is carried by 2 entries, must be exactly one — words that need two carriers need another cut of the text: a repair withdraws the record as a plan defect (`kind: "plan"`)
`NRS_484B_300_1`: not coded, composes or calls `NRS_484B_307_7a_o1` (unpublished), `NRS_484B_307_9a_o2` (unpublished), not usable for building; kept for the next iteration, no attempt counted
`NRS_484B_560_7b_o1`: gate OK — 7 witnesses, 5 names, composes nothing; reported, not judged: 2 witness(es) not decided with the run's library as the rule-set members
`LVMC_11_30_130_o2`: gate OK — 6 witnesses, 8 names, composes nothing
`NRS_484B_267_2d`: gate OK — 7 witnesses, 15 names, composes nothing
`NRS_484B_307_7a_o1`: gate OK — 10 witnesses, 15 names, composes nothing
`NRS_484B_307_9a_o2`: gate OK — 7 witnesses, 15 names, composes NRS_484B_307_9b
`NRS-484B-267-2d` span d6 borrows from `DEF-NRS-484A-480-3` the words “Every authorized emergency vehicle must be equipped with at least one flashing red warning lamp visible from the front”
`NRS-484B-307-9a` span r1 composes accepted `NRS_484B_307_9b` (as: exception)

## Laws by state

- blocked: 4
- planned: 256

## Concepts by state

- accepted: 1

## Nodes held for a later iteration, and why (no attempt counted)

- `NRS_484B_300_1` held: composes or calls `NRS_484B_307_7a_o1` (unpublished), `NRS_484B_307_9a_o2` (unpublished), not usable for building

## Gaps filed this iteration

- G19 (atom) on `(13) Within thirty feet of any official traffic control signal or device` — LVMC-11-52-130-A13
- G20 (operator) on `lawfully` — NRS-484B-270-1
