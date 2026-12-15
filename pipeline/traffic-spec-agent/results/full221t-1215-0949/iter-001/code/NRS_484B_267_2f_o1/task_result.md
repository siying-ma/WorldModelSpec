# NRS_484B_267_2f_o1 — task result

## Final verdict: VACUOUS. The node is wrong; the session ends here and sends it back to planning.

## Gate runs
1. **VACUOUS** (run 1 of 6). Leaves that no witness moves:
   - applicability leaf 7: `rel_visible [s, e]`
   - applicability leaf 8: `sig_turn_indicator [e, left|right]`
   - applicability leaf 10: `sig_hand_signal [e, no_signal]`

   The gate reported nothing else. The build, the checks, anchoring, declarations and all 8
   witnesses (forbid, permit, idle, blind, branch_1 to branch_4) gave no complaint. I made no
   further runs because no witness can fix this (see below).

## How the rule is written (as the record maps it)
- Class of s: `ru_aggregate s DEF-NRS-484A-320::vehicle`.
- Applicability: some road user e other than s that meets all of the following:
  - It is of the authorized emergency vehicle aggregate, or it is a `ru_official_vehicle` with kind `regulatory_agency`.
  - It shows `sig_warning_lamp` red, flashing, front.
  - `prim_closest_approach_within s e (horizon)` holds, and `prim_closest_approach_distance` is below the clearance.
  - **t3/t16–t18**: it is moving (`not drv_motion_at_rest e`) **or** preparing to move. Preparing to move means `rel_visible s e` and either a turn indicator left/right or a hand signal other than `no_signal`.
  - **t10**: `not drv_motion_at_rest e` **and** `rel_bearing e s ahead`.

  The police exception (t8, `lifts_duty`) is negated: some `travel_region` that s occupies is governed by a `human_direction` device whose role is `police_officer`.
- Obligation: `ru_subject s` together with `.rule` compliance with NRS_484B_267_1a, _1b_o1, _1b_o2 and _1c, each mapped s ↦ s.
- I declared no narrowings of my own.

## Why the node is wrong
The record says t10 ("(1) Approaches the driver's vehicle") requires **e not at rest**
(`drv.motion.at_rest` negated). The applicability text also conjoins it with t3.

So wherever the applicability can hold, e is moving, and the "moving" limb of t3 is already true. The
"preparing to move" limb (t16 `rel.visible` and `sig.turn_indicator`, t18 `sig.hand_signal`)
therefore can never decide the applicability on any trace:
- If e is at rest, t10 fails whatever e signals.
- If e moves, t3 holds whatever e signals.

The node claims these three atoms, so rule 3 requires the rule to use them. But no witness can
exercise them, so the gate's adequacy check is bound to return VACUOUS. The procedure says not to
delete a claimed atom and to report the mapping instead.

## What the plan agent must change
Under the record's reading of t10, (f)(1) only applies to a moving e. That makes t3's "or preparing
to move" and its definition in t16–t18 no-ops for this node. The plan should do one of these:
- **Option (a):** stop claiming `rel.visible`, `sig.turn_indicator` and `sig.hand_signal` for
  t16/t18 in this node. Carry t16–t18 (and the "preparing to move" limb of t3) as residues: they
  are subsumed by "Approaches", which the node reads as e's own motion. t3/t17's "moving" can stay
  as `not drv.motion.at_rest`.
- **Option (b):** if the plan holds that "approaches" does not require e to be moving, re-map t10
  without the `drv.motion.at_rest` conjunct. Then a signalling but stationary e could count, and
  the preparing-to-move limb would do work.

Option (a) matches the words: a vehicle that "approaches" is moving.

## Choices the node left open
None beyond the record's mapping. I grouped "visible ∧ (indicator ∨ hand signal)" as the record's
applicability text states it. I wrote "s lies ahead of e along e's heading" as
`rel_bearing [e, s, "ahead"]`, which Core defines as a positive longitudinal component.

## Why I finished
The gate's only finding is the VACUOUS leaves. Under the record's own conjunction of t3 and t10,
those leaves cannot be exercised by any trace, so further gate runs cannot reach OK without
breaking rule 3 (using every claimed name). The defect is in the node, so I'm returning it for
planning.
