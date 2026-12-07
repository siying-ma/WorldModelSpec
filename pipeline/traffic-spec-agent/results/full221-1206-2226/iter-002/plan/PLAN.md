# Plan — iteration 2

## NRS-484B-267-2f (returned)

**`NRS_484B_267_2f`** (was `NRS_484B_267_2f_o1`). The law came back because `NRS_484B_267_2f_o2` composed `NRS_484B_607_1a`–`_1d`, and no such nodes exist. NRS 484B.607 is not in this run's corpus: it is in no law state, not in the library, and its text is not supplied. So the duty of item (f)(2), "proceed as required pursuant to NRS 484B.607", cannot be expressed here. The validator confirms this. When that obligation was carried only by a residue, it failed with "the obligation itself is a residue — not expressible". When the (2) words were left as `sibling` with no owning node, it returned them as unowned spans.

Following rule 11, the (f)(2) duty is neither weakened nor replaced by something else. The law is now one node, built on the (f)(1) obligation. That node is kept exactly as validated in iteration 1: the same spans and atoms, composing `NRS_484B_267_1a`, `_1b_o1`, `_1b_o2` and `_1c` as compliance. Two spans change:
- **`(2) Stops` (f5)** becomes a `lifts_duty` exception, read through `drv.motion.at_rest` of the emergency vehicle (DEF-NRS-484A-255, "complete cessation from movement"). Once that vehicle has stopped, (f)(1) does not govern; (f)(2) does. This changes no verdict, because the applicability already requires the vehicle to be moving. A `branch_1` scenario (vehicle at rest → not_applicable) records it.
- **`proceed as required pursuant to NRS 484B.607 [...]`** (f6) becomes a `reference` span carried by a residue. The residue states that the (f)(2) duty is not captured because its law is outside the corpus.

Because there is now a single obligation, the node id follows rule 6: `NRS_484B_267_2f`. No other record composes the old `_o1` id.

*What would reverse this:* if NRS 484B.607's lines enter the corpus, plan them. Then restore a separate `_o2` node composing `NRS_484B_607_1a`–`_1d` as compliance, using the iteration-1 record (applicability: the vehicle stops after an approach under lamp). Rename this node back to `_o1` and make f5/f6 its siblings again.

## NRS-484D-215-1

**`NRS_484D_215_1_o2`** (oncoming vehicle within 500 feet → low beam). The gate failed with BARE_LITERAL. The formula used 1,000 feet, a figure from the words borrowed from NRS 484D.100(1)(b), but declared only this law's own 500 feet. A figure is declared as a literal only on a span of this law whose text contains it. The validator refuses `1,000 feet` on the reference span, and the gate says any other magnitude belongs to the reading. So the borrowed distance is now the proposed parameter `p.lamps_required_discernment_distance` (304.8 m, the borrowed 1,000 feet in metres). Its convention names its source. The visibility test reads `env.visibility` below that parameter.

The repaired record from iteration 2 had been returned for a missing `why` on the definition reference. That `why` is present: only the time qualifiers are borrowed, and the lamp-display duty need not hold. As the validator asked, the `blind` scenario now masks `kin.velocity` beside `rel.oncoming`, so Core cannot recompute the oncoming relation. A `branch_3` scenario exercises the fog/visibility time. Everything else is unchanged.

*What would reverse this:* the operator approving borrowed statutory figures as literals on the reference span. The parameter would then become that literal.

**`NRS_484D_215_1_o1`** (beam reveals persons and vehicles at a safe distance; stopping-sight-distance operationalization). It was validated but never coded, because it waits on `_o2` through the exception composition `reads: rule`. It reads the same borrowed 1,000 feet, so it gets the same change: the parameter replaces the bare figure. A `branch_4` scenario (fog, headlamps off → violated) exercises it. The mappings, the operationalization and the composition of `_o2` as the exception for "subject to the following requirements and limitations" are kept.

*What would reverse this:* the same as for `_o2`.

## For the operator

- **NRS-484B-267-2f, item (f)(2):** the duty "proceed as required pursuant to NRS 484B.607" is not expressible, because NRS 484B.607 (lines NRS-484B-607-1a–1d) is outside this run's corpus. It is recorded as a residue on the node. Any verdict of `NRS_484B_267_2f` covers item (f)(1) only. To cover (f)(2), add NRS 484B.607 to the corpus.
- **`p.lamps_required_discernment_distance`** (proposed, 304.8 m): this value is a statutory figure (1,000 feet) borrowed from NRS 484D.100(1)(b), not an engineering convention. Review it as fixed by that text and do not tune it. If borrowed figures should be literals, the literal rule needs a way to declare a figure on the reference span that borrows it.
