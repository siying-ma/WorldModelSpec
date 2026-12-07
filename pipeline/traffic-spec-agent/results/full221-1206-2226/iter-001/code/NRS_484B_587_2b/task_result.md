# NRS_484B_587_2b — task result

**Final verdict: OK** (12 witnesses, 18 names, composes nothing)

## Gate runs
0. (uncounted, skeleton) UNUSED_CLAIM — every claimed name unused, as expected.
1. OK — rule formulas and 12 witnesses written.
2. OK — only the rule header comment documenting the spans changed.

## Rule
- Class: `ru_aggregate(s, DEF-NRS-484A-320::vehicle)`.
- Applicability: `ru_subject(s)` ∧ ∃ controlled_access region `ca` with `rel_occupies(s, ca)` ∧ ¬`fact.emergency_at_hand(s)` (s1 lifts_duty).
- Obligation = duty ∨ exception (meets_duty spans are next to the duty):
  - duty: ∀ lane origin, ∀ lane target, ¬(exactly one of the two is `st_ramp_lane` ∧ (crossing on left ∨ crossing on right)), where crossing on d = `drv_lane_enters_neighbour_lane(s, origin, target, d)[p.following_heading_tolerance]` ∧ `st_lane_adjacency(origin, d, target)` ∧ `rel_occupies(s, origin)` ∧ origin's d-side `st_lane_marking` is solid/white or double_solid/white.
  - exception: listed vehicle (AEV aggregate ∨ permit fact ∨ (official vehicle ∧ kind incident_management/coroner) ∨ tow_car aggregate ∨ (bus aggregate ∧ transit bus)) ∧ ∃ shoulder `sh` (occupied, paved, ∃ regulatory sign `g` with code shoulder_use_permitted, `dev_governs(g, sh)`, `prim_conditions_hold(g, s)`).

## Choices the node left open
- The side d ∈ {left, right} is written as two disjuncts, because literals cannot be quantified.
- A "marked traffic lane" is read as a `lane` that is not `st_ramp_lane`. The record's words say "exactly one of origin and target is a ramp lane", and that is how it is written.
- s11's "controlled-access highway" is not repeated inside the exception. The applicability already requires it, no claimed relation ties the shoulder to that region, and the repeated leaf would be vacuous. I recorded this as a doubt in `node_report.json`.
- I declared no narrowings.

## Witnesses
forbid (violated), permit (compliant: broken white), idle (N/A: no controlled-access region), blind (unknown: markings masked), branch_1 (N/A: emergency declared). I added these:
- branch_2–6 (compliant): AEV, permit holder, incident-management vehicle, tow car, and transit bus. Each is a wide body that crosses while it overlaps the signed paved shoulder.
- branch_7 (violated): exit direction, through lane → exit lane across the right marking.
- branch_8 (violated): an unlisted car on the signed shoulder.

## Why I finished
The gate returned OK. One doubt is left for review and is in `node_report.json`.
