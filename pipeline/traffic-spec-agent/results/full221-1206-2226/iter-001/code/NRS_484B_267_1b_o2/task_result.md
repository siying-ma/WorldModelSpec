# NRS_484B_267_1b_o2 — task result

**Final verdict: OK** (gate run 1 of 6: `OK — 14 witnesses, 22 names, composes nothing`).
After that run I changed only the rule file's header comment, to describe the reading. The
formulas did not change.

## Gate runs
1. `OK`. The rule and the witnesses were written in one pass. Afterwards only the header comment
   changed.

## Choices the node left open
- **p6 indications**: "proceed, slow or turn" is written as a disjunction over `proceed`, `slow` and
  `turn(left|right|straight|u_turn)`. All of these test one enumeration, so they count as one leaf.
- **Where b8/b10 go**: the skeleton's comment lists the shoulder-use signage under the
  applicability. The record's `applicability` and `obligation` texts put it in the obligation, and
  the planned `branch_1` (no sign) expects `compliant`, not `not_applicable`. I followed the record:
  the signage is part of the violation condition.
- **'drive to'**: the record says the approach "has held at every observation since an observation at
  which it held and s's footprint did not overlap z". This is written as
  `.since (approach e) (approach e ∧ ¬rel_occupies s z)`. Inside the obligation `e` is quantified
  again, using the applicability's whole selection of the approaching vehicle (rule 3c).
- **Halt exceptions (DEF-NRS-484A-260)**: the conflict exception ranges over every road user u ≠ s
  in the traffic aggregate, the emergency vehicle included, as the record states. The witnesses keep
  e's closest approach to the halted s at 3.25 m: beyond the 2.5 m conflict clearance and within the
  5 m siren clearance.
- I declared no narrowings.

## Witnesses
forbid (violated), permit, idle, blind (`dev.governs` masked), plus these branches:
- branch_1: no sign
- branch_2: s already halted before the approach
- branch_3: officer indicates proceed → not_applicable
- branch_4: officer indicates stop → compliant
- branch_5: stop sign → compliant
- branch_6: red signal → compliant
- branch_7: conflict with another car on the shoulder → compliant
- branch_8: unpaved shoulder → compliant
- branch_9: shoulder on no highway → compliant
- branch_10: official vehicle of a regulatory agency approaching → violated

## Why I finished
The gate returned OK on the first run, and I found no defect in the node.
