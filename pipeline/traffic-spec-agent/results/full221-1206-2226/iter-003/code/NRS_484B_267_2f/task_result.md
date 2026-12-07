# NRS_484B_267_2f — task result

## Final verdict: VACUOUS (node defect: d1 and d3 are vacuous, and part of t3 with them)

## Gate runs
1. **VACUOUS**: leaves `ru_official_vehicle`, `ru_official_vehicle_kind`, `rel_visible`,
   `sig_hand_signal`, `sig_turn_indicator`.
   Change: I added witness `branch_3` (violated). In it e is an official vehicle of kind
   regulatory_agency and not an emergency vehicle, so it exercises the t2/f0 official-vehicle limb.
2. **VACUOUS**: leaves `rel_visible` (d1), `sig_hand_signal` (d3) and `sig_turn_indicator` (d1)
   remain. No witness can exercise them (see below), so I stopped here: 2 of 6 runs used.

## How the rule is written
- Class of s: `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- Applicability: `existsUser e` with these conjuncts:
  - `¬ same s e`
  - (aggregate `DEF-NRS-484A-020::authorized_emergency_vehicle` ∨ (`ru_official_vehicle` ∧ kind
    `regulatory_agency`))
  - `sig_warning_lamp e red flashing front`
  - t3/d1–d3: `¬ at_rest e` ∨ (`rel_visible s e` ∧ (hand signal ≠ `no_signal` ∨ turn indicator
    left/right))
  - t1/f1: `prim_closest_approach_within s e horizon` ∧ closest-approach distance ≤
    `p.siren_warning_clearance`
  - f1 "approaches … while moving" and f5 "Stops" (lifts_duty, negated): `¬ at_rest e`
  
  The applicability then adds t8 (lifts_duty, negated): ¬ ∃ human_direction device d with role
  police_officer and any indication, governing a travel region that s occupies.
- Obligation (f2/f3): `.rule` 1a ∧ 1b_o1 ∧ 1b_o2 ∧ 1c, each with map `s ↦ s`.
- Choices the node left open:
  - "below p.siren_warning_clearance" is written `.le`, the same as the composed rules of
    subsection 1 ("at most").
  - "any indication" of the officer is written as a disjunction over every `HumanIndication`
    spelling.

## Why I finished: the node is wrong (spans t3, d1, d2, d3 against f1 and f5)
The record's applicability conjoins:
- "e is moving or preparing to move": `¬at_rest e ∨ P`, where P is the d1/d3 indications;
- "e approaches s while moving" (f1): `¬at_rest e`;
- "not applicable where e has stopped" (f5, lifts_duty): `¬at_rest e`.

In the three-valued logic, `(¬A ∨ P) ∧ ¬A ≡ ¬A` on every value of A and P. So the
preparing-to-move limb can never change a verdict, whatever the witnesses are. The gate reports
its leaves (`rel.visible`, `sig.hand_signal`, `sig.turn_indicator`) as VACUOUS. I cannot fix this
with witnesses, and the rules forbid deleting the claimed atoms.

What the plan agent must change:
- Item (f) presupposes that the vehicle either approaches (f1) or stops (f5). Under the record's
  reading of f1 (moving) and f5 (at rest), the "preparing to move" definition (d1 to d3) has no
  effect on this node.
- The plan should either:
  - drop the d1/d3 elements, and the preparing-to-move half of t3, from this node, recorded as a
    residue or no_effect: the words are satisfied by the movement f1 requires;
  - or re-map f1/f5 so that a vehicle preparing to move but not yet moving can engage (f)(1),
    for example by not reading f1's "approaches" as requiring motion. The applicability must then
    still exclude a stopped vehicle that shows no indication, as f5 requires.

The remaining leaves are exercised by the witnesses:
- forbid, permit, idle, blind: as planned.
- branch_1: e at rest, so the node is not applicable.
- branch_2: an officer directing traffic, so the node is not applicable.
- branch_3: e is an official vehicle of a regulatory agency, so the rule is violated.
