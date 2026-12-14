# Plan — iteration 3 (returned laws NRS-484B-250-1, NRS-484B-250-2, NRS-484B-257-2)

All three laws came back without an attempt counted. Each was returned only because a node it refers
to was revised (NRS_484B_250_4_o2 now d0bca45774a3; NRS_484B_257_1_o1 now d5ef3493ddb1). Following
rule 11, I checked every reference against the records as they stand now. I kept every mapping the
revision does not touch.

## NRS_484B_250_1

**Decision:** re-emitted unchanged, apart from the wording of the o2 `no_effect` reason.

**Reason:** the current NRS_484B_250_4_o2 applies at an entry through an approach governed by an
uncovered, inoperative signal head. This node applies only where no uncovered head, stop sign or
yield sign governs x or an approach into it (subsection 5). The `disjoint` disposition of all three
subsection-4 nodes on g5 therefore still holds.

**Reversal signal:** a revision of subsection 4's nodes that engages at an intersection with no
uncovered head, for example a covered or removed head.

## NRS_484B_250_2

**Decision:** re-emitted unchanged, with the same `no_effect` reasoning as NRS_484B_250_1.

**Reason:** "At approximately the same time" stays operationalized by `p.simultaneous_entry_time`,
which is now in the parameter catalogue.

**Reversal signal:** the same as for NRS_484B_250_1.

## NRS_484B_257_2_o1

**Decision:** the reference span t06 ("in compliance with the manner prescribed in subsection 1")
now disposes of both subsection-1 nodes as `no_effect`, reason `disjoint`. It no longer composes
NRS_484B_257_1_o1 `as: compliance`.

**Reason:** the current NRS_484B_257_1_o1 applies only where some highway is the way with priority
at x. This node applies only where none is, so 257_1_o1 is never engaged in this node's domain. A
compliance composition would then be satisfied throughout (a composed rule counts as complied with
where it is not engaged). That would add a constant leaf and check nothing.
- I first tried a `definition` reference. The validator refused it, because the words require
  compliance with that rule.
- The `disjoint` disposition is true and does not depend on any reading.
- The manner that the words take from subsection 1 is stated in full in this node's own obligation:
  - the place: a pavement stop line, else the near crosswalk, else the carrier's entrance end;
  - the act: a halt under a stop sign, or slowing or a halt under a yield sign;
  - the history bound of rule 4c.

The t05 justification quotes those subsection-1 words. The `no_effect_1_*` and `no_effect_2_*`
scenarios are planned.

The referring span is t06; the defining words are 257-1's place list and "After having stopped or,
in the event of a yield sign, slowed or stopped". Their qualifications (the order of places, and
slowed-or-stopped for a yield sign) are kept unchanged from iteration 1. Only the carrier changed:
the content no longer comes through a vacuous composition but is stated in the node.

**Reversal signal:** a revision of NRS_484B_257_1_o1 that drops its through-highway condition. It
would then engage here, and t06 should compose it `as: compliance`.

## NRS_484B_257_2_o2

**Decision:** re-emitted exactly as the iteration-2 repair, which the validator accepted.

**Reason:** that repair answers the earlier VACUOUS gate result. Occupancy of x continuing since the
approach replaces the entry-event leaf. This node was held back only because its sibling was
returned. It now validates against the t06 `no_effect` dispositions that o1 carries.

**Reversal signal:** a repeated vacuity report on the `since` reading.

## For the operator

- NRS_484B_257_2_o1: the subsection-1 reference is now disposed of as `no_effect` (`disjoint`)
  rather than composed `as: compliance`. The composed node can never engage where this node does,
  because the two depend on opposite through-highway conditions. The borrowed manner is carried in
  the node's own obligation.
- No gaps, no new concepts, no new parameters and no law-local aggregates (`aggregates.jsonl` is
  empty).
