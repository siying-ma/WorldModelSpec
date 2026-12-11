# Plan — iteration 3

## NRS-484B-257-2

The law came back for one reason only. `NRS_484B_257_2_o1` was planned against version 9cd1695146bb of `NRS_484B_257_1_o1`, and that record has since been revised (it is now d2f6586a29f2). This plan re-plans `NRS_484B_257_2_o1` against the record as it stands now.

`NRS_484B_257_2_o2` is already accepted. It is left out of this plan and is not re-planned or re-coded.

### `NRS_484B_257_2_o1` — stop, or yield, before entering the intersection

**Decision: keep the iteration-1 record, with one witness added.**
- The return reason was a version mismatch, not a fault in the mapping.
- The words show nothing wrong in the record.
- I checked it against the current `NRS_484B_257_1_o1`:
  - Its subject is still the single binder `s`, a vehicle.
  - Its applicability now also requires that some highway has priority at x (`drv.road.priority_way_at`) and that the approach does not lie on that highway.

**Why the composition still holds.** The composition on h4 (`as: compliance`, `s ↦ s`) still type-checks. Because of the narrower applicability, it works out as follows:
- **Through highway present:** where `NRS_484B_257_1_o1` applies, its verdict is required.
- **No through highway:** where it does not apply, it counts as complied with. The stop that subsection 2 requires "although not a part of a through highway" is still enforced, because this node states the borrowed manner of subsection 1 (stop line, then crosswalk, then entrance end) in full in its own obligation.

**Rest of the record.**
- `NRS_484B_257_1_o2` (the yield after stopping) remains a `cumulative` `no_effect` on h4, because subsection 2 states its own later yield.
- h7 ("although not a part of a through highway") remains a residue of scope `none`: it concedes, it does not restrict.
- h1 lifts the duty: either a police officer's direction governs, or a stop-and-go signal is operating at x.

**Added witness.** `branch_2` (`not_applicable`) shows that the police-officer branch of the exception lifts the duty.

**What would reverse this decision:**
- `NRS_484B_257_1_o1` is revised again so that its subject or its place changes; or
- a gate witness shows that composing for compliance turns a verdict this node decides on its own into the other verdict when no through highway is present.

**The referring span and the defining span.** h4 ("in the manner prescribed in subsection 1") refers to the place and act set out in the first sentence of subsection 1.
- The place and act are carried twice: by the elements of h3, which restate them, and by the composition with `NRS_484B_257_1_o1`.
- Every qualification is kept: the event (entry into x), the place order, the act (stopping at a stop sign; slowing or stopping at a yield sign), and the carrier-bound marks.
- Nothing changed compared with the iteration-1 record.

## For the operator

- There are no new gaps, parameters, facts or aggregates.
- If `NRS_484B_257_1_o1` is revised again before this node is coded, this node will be returned once more for the same version reason. Its content does not depend on the details of that record beyond its single binder `s`.
