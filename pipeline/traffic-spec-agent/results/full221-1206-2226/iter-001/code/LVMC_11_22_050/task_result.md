# LVMC_11_22_050 — task result

## Final verdict

`UNCLAIMED_ATOM` (`st_lane`). **The node is wrong**: span `e1` does not claim the atom its own reading needs.

## Gate runs

1. `UNCLAIMED_ATOM st_lane`. The rule writes e1's exit limb ("a lane m that such a ramp lane l
   leads into (st.lane_connectivity l m)") as
   `.existsRegion (.lit "lane") "m" (.and (st_lane_connectivity l m) (rel_occupies s m))`.
   The gate counts the quantifier kind `lane` as the atom `st.lane`, and the node does not claim it.
   I made no change after this run (see below).

## What was written

- Class of `s`: `ru_subject s ∧ ru_aggregate s "DEF-NRS-484A-320::vehicle"` (s1, o1).
- Applicability: `∃ a : controlled_access. drv_position_enters_region s a ∨ drv_position_leaves_region s a` (o1).
- Obligation (e1 is `meets_duty`, so it sits beside the duty): `∀ a : controlled_access. ¬(enters ∨ leaves) ∨
  (enters ∧ ∃ l : ramp_lane. st_on_way l a ∧ rel_occupies s l) ∨
  (leaves ∧ ∃ l : ramp_lane. st_on_way l a ∧ (rel_occupies s l ∨ ∃ m : lane. st_lane_connectivity l m ∧ rel_occupies s m))`.
- Six witnesses are built for forbid, permit, idle, blind, branch_1 and branch_2. The gate has not
  evaluated them yet because it stopped at the claim check.

## Choices left open

- The successor lane `m` is quantified over the kind `lane`. This is the only spelling that covers
  "a lane" (the street lane an off-ramp leads into) without narrowing it. Every other spelling is
  also an atom (`st.travel_region`, …), and `ramp_lane` would wrongly limit the exit to lanes that
  are themselves ramp lanes.

## Why I finished

A region quantifier needs a kind spelling, and every kind spelling is an `st.*` atom. The node
claims only `st.controlled_access` and `st.ramp_lane` as kinds. So the words "or a lane m that such
a ramp lane l leads into" in e1 can't be written with the claimed names. That rules out
`no_atom`, because `st.lane` exists and carries the words. Writing the limb with `ramp_lane`
instead would narrow an exception span, which rule 2 forbids. This is a mapping defect of the
node, not something the rule can repair.

## What the plan agent must change

In span **e1**, add `st.lane` to the element's atoms. It is the kind of the lane `m` that the ramp
lane leads into (`st.lane_connectivity l m`) and that the subject's footprint overlaps at an exit.
No other change is needed. The rule and witness files above should then go through as written.
