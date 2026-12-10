# NRS_484B_560_7b_o1 — task result

## Final verdict

`UNUSED_CLAIM` (`dev_governs`, `st_travel_region`). The session ends with a **node defect** (span c3). The rule writes the record's
applicability and obligation exactly. The c3 element claims atoms that the record's own obligation
leaves to the rule-set operator, so this rule cannot write them without copying content that
belongs to the member rules.

## Gate runs

1. (uncounted, skeleton) `DECLARATION_MISMATCH`: rule-set operators [] ≠ ['#lawful:purpose:device_instruction']. Expected, because nothing was written yet.
2. (uncounted, skeleton, re-run by mistake) same verdict.
3. (counted, 1 of 6) `UNUSED_CLAIM`: `dev_governs`, `st_travel_region`. This came after I wrote the rule and seven witnesses.
   I stopped here.

## What is written

- c2 class: `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- c6 applicability: `existsRegion railway_crossing r (st_railway_crossing_kind r railroad ∧
  (rel_occupies s r ∨ st_region_geometry_distance s r ≤ p.crossing_queue_reach))`.
- c3/c4 obligation: `lawful (purpose deviceInstruction) s`. This is the record's `obligation` and its `rule_sets` entry, word for word.
- Witnesses: forbid, permit, idle, blind, branch_1 as planned, plus branch_2 (the occupancy limb alone:
  the body outline is unrecorded and the occupancy is stated) and branch_3 (the queue-reach limb alone: the stop sign is run 14 m
  short of the track). `setMembers` holds a small stop-sign rule that declares the device-instruction purpose.
  The gate stopped at `UNUSED_CLAIM`, so it never judged these witnesses.
- No narrowings were added.

## The node defect (span c3)

The c3 element claims `dev.governs`, `rel.occupies` and `st.travel_region`. Its justification says these
atoms describe how a device's instruction reaches s: through the travel regions the device governs that s's footprint overlaps.
It then says that whether s complies is read through the device-instruction rules (the rule-set operator on c4).
The record's `obligation` is the unconditioned `lawful(purpose deviceInstruction, s)`. Its own c3 narrowing says
"the devices whose instructions are read are those the device-instruction rules engaged for s ...; a device
governing s there that no such rule reads is not judged". The governance relation is therefore the
member rules' content (each of them reads which region its device governs), not this rule's.

The only way this rule can use `dev_governs` and `st_travel_region` is to add a guard to the obligation, such as
`(∃ device d of some kind, ∃ travel region t, rel_occupies s t ∧ dev_governs d t) → lawful(...)`. That guard has three problems:

- It **inlines member-rule content** (who a device governs). Rule 6 says to report that rather than copy it.
- It **changes the duty** the record states. A member rule can be violated at an instant when s occupies no
  governed travel region; for example, a stop-sign rule is judged once s has left the governed approach lane and is on the
  crossing or the departure lane. The guard would turn that violation into compliance, but the record's obligation
  has no such condition.
- It needs an **enumeration of every device kind**. A device quantifier takes a spelling, and no kind covers all
  devices. The plan does not state that enumeration.

**What the plan must change:** in the c3 element, drop `dev.governs` and `st.travel_region`, and drop
`rel.occupies` there too, because c6 already claims it. Leave c3 carried by the rule-set operator alone (`rule_sets` on c4,
`lawful` scope `purpose device_instruction`), as the record's obligation and narrowing already read it.
If the plan really means a governance condition on the duty, it must state it in the obligation, with the
device kinds it ranges over. As written, the record's own c3 narrowing rules that out.

## Choices left open

- I wrote "at the crossing" (c6) as occupancy or a ground distance within `p.crossing_queue_reach`, as the
  element states, with the kind `railroad` read through `st_railway_crossing_kind`. That required no choice of my own.

## Why I finished

The node is wrong on span c3. It claims atoms that the record's obligation leaves to the rule-set operator.
Using them would mean inlining member-rule content and narrowing the duty, which the instructions forbid.
Rule 6 says to report such a mapping, and the procedure says to stop when the node and the blueprint disagree.
I used one counted gate run.
