# NRS_484B_283_1d4_o1 — task result

## Final verdict

`UNANCHORED_VARIABLE` (1 gate run). **The node is wrong**, so the session ends here and the defect goes back to planning.

## Gate runs

1. `UNANCHORED_VARIABLE`. The applicability's quantified device `h` and crosswalk `c` share no atom with the binder `s`, either directly or through each other. The obligation passed the anchoring check, because `drv.position.enters_region(s, c)` ties `c`, and `c` ties `h` through `dev_governs_crossing`. After this run nothing changed: the remaining fixes would misstate the record (see below).

## What was written

Rule file:
- **Class of `s`:** `ru_aggregate(s, "DEF-NRS-484A-165::pedestrian")` (s8).
- **Applicability:** `∃ device h : pedestrian_signal. ∃ region c : crosswalk. dev_governs_crossing(h, c) ∧ dev_pedestrian_signal_state(h, dont_walk_steady)`. This is s4 + s7, exactly as the record's `applicability` states them.
- **Obligation:** `∀ h : pedestrian_signal. ∀ c : crosswalk. (dev_governs_crossing(h, c) ∧ state(h, dont_walk_steady)) → ¬drv_position_enters_region(s, c)` (s9). s12 (meets_duty) is the record's residue: continuing across is not an entry.
- **Purposes:** `purposes := [.deviceInstruction]`, as the record declares.

The witness file is still the harness skeleton.

## Why the node is wrong

The span is **s4/s7, the applicability**. As the record states it ("at the observation some pedestrian signal head h directing crossing on a crosswalk c (dev.governs_crossing(h, c)) shows dont_walk_steady"), it ranges over every head and crosswalk in the scene. Nothing relates them to the pedestrian `s`. The gate's anchoring rule (3b) refuses this.

None of the record's claimed atoms puts `c` in relation to `s` in the applicability:
- `rel.occupies` and `drv.position.enters_region` are claimed only for s9, the obligation.
- I can't add a relation between `s` and `c` to the applicability on my own:
  - It would narrow or strengthen a condition span (s4/s7), which hard rule 2 forbids.
  - Every candidate changes the planned verdicts:
    - "`s` occupies `c`" makes `permit` (s waits on the sidewalk) not applicable instead of compliant.
    - "`s` is off `c` or enters it" makes `branch_1` not applicable instead of compliant, and in effect turns the meets_duty exception s12 into a lifts_duty one.
- A tautological tie, such as `rel_occupies(s,c) ∨ ¬rel_occupies(s,c)`, would get past the check while stating nothing. I did not write one.

## What the plan agent must change

The applicability must select the crosswalk `c` (and through it the head `h`) relative to the subject `s`, using a claimed anchoring relation. It must also adjust the scenarios to match. For example:

- **(a)** Tie `c` to `s` in the applicability with `rel.occupies`: "some head directing crossing on a crosswalk c that s's footprint overlaps (rel.occupies) shows dont_walk_steady". The obligation stays `¬enters_region(s, c)` over that same selection. `permit` then becomes a scene where s is already on `c` (or `not_applicable` for waiting on the sidewalk), and `branch_1` stays compliant.
- **(b)** Claim a relation that places the pedestrian at the crossing (for example `st.region_geometry` distance to `c` within a parameter, or the sidewalk/crosswalk adjacency the reading supports). Use it in the applicability so that a pedestrian waiting at the kerb of `c` is engaged, and `permit` can stay compliant.

Either way, the choice between these readings of "in place" relative to the pedestrian is the planner's to make and record, not the coder's.

## Choices left open

None were taken. The rule file states the record's formulas verbatim.

## Why I finished

The node's applicability can't be written as the record states it and still pass the anchoring rule. Anchoring it needs a relation between the subject and the crosswalk that the record doesn't state for the condition spans. Supplying one would narrow a condition span or change planned verdicts, so this is a node defect to report, not something to repair in Lean.
