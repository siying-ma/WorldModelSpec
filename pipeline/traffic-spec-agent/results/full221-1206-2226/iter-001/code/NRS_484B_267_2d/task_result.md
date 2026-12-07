# NRS_484B_267_2d — task result

## Final verdict
`VACUOUS` (gate run 1 of 6). The node is wrong; the session ends here to report it.

## Gate runs
1. **VACUOUS**. Every other check passed: build, static check, anchoring, declarations, claims and
   all 10 witnesses, including the planned forbid/permit/idle/blind/branch_1/branch_2. The flagged
   leaves, in both applicability and obligation:
   - `rel_visible s e`
   - `sig_hand_signal e no_signal`
   - `sig_turn_indicator e left|right`

   Nothing changed after this run: the defect is in the record, and no witness can exercise these
   leaves (see below).

## Why the node is wrong
The record's applicability (and the x1 element) states:

> e is moving (not drv.motion.at_rest e) or preparing to move (rel.visible s e and (hand signal ≠
> no_signal or turn indicator left/right)); **and**, by item (d), e is moving (not
> drv.motion.at_rest e) in the same direction of travel as s.

Logically this is `(¬rest(e) ∨ P) ∧ ¬rest(e) ∧ same_dir(s,e)`, which reduces to
`¬rest(e) ∧ same_dir(s,e)`. The "preparing to move" disjunct P (spans d1 and d3, atoms
`rel.visible`, `sig.hand_signal`, `sig.turn_indicator`) can never decide the verdict, under any
trace or in three-valued logic. Item (d) applies only when the emergency vehicle "is moving in the
same direction of travel", so for subsection 2(d) the definition of "preparing to move" in
subsection 4 does no work. The gate's adequacy check catches this as VACUOUS. Per the procedure, I
did not delete the claimed atoms.

**What the plan must change** (one of these):
- Drop the "preparing to move" reading from this node: record d1/d3 (and the t3 words "or
  preparing to move") as residues, because item (d)'s condition "is moving" subsumes them. Then
  remove the claims of `rel.visible`, `sig.hand_signal` and `sig.turn_indicator`, plus the d1/d3
  elements. t3 and x1 then both reduce to `not drv.motion.at_rest e`.
- Or, if the plan reads item (d) differently (for example, "moving in the same direction" covering
  a vehicle preparing to move that way), restate x1 so that the disjunct is not absorbed. I see no
  basis for that in the words.

## Choices the node left open
- "giving any indication" (t8): written as a disjunction over every `HumanIndication` spelling
  (stop, proceed, slow, turn(left|right|straight|u_turn)).
- `ru.official_vehicle` of kind regulatory_agency: written as the class atom `ru_official_vehicle`
  together with the attribute `ru_official_vehicle_kind e regulatory_agency`.
- The obligation restates the applicability's whole selection of e and quantifies over every such
  e, as the record's "For every such e" says. The police-officer exception concerns the subject,
  not e, so it stays in the applicability alone.
- No narrowings were added.

## Observation for the re-plan (not the cause of the failure)
t1's "approaching" is read through `prim.closest_approach_within`. Once s's centre has passed e's
centre, the two recede, so the rule stops applying. As a result:
- abreast driving is judged only during the first half of the side-by-side phase;
- an overtaking is caught at the observation where it completes only if e is still closing on s
  there.

The branch_2 witness therefore has s ease off to 10 m/s after pulling ahead. With s faster than e
at that observation, the overtaking would go unjudged. The planner may want to revisit whether
"upon approaching" should end the duty at that point.

## Why I finished
The gate's only objection is a defect of the node's mapping (the d1/d3 leaves are logically dead
under x1). The procedure says to report this case, not to delete the atoms or work around it.
