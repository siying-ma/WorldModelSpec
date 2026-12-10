# NRS_484B_300_1 — task result

## Final verdict
WITNESS_FAIL (1 gate run of 6 used). **The session ended because the node is wrong.** One planned
witness, `no_effect_19_broken`, is a check that no trace can pass (details below).

## Gate runs
1. **WITNESS_FAIL.** The rule built and passed its static checks. The five main witnesses
   (`forbid`, `permit`, `idle`, `blind`, `branch_1`) were not in the failure list, so they reach
   their planned verdicts. Every failure was a `no_effect` check. In this run the `no_effect`
   witnesses were deliberate placeholders, so I could learn what the gate checks. It runs the
   `no_effect` rule on the witness trace and requires:
   - for `_complied`: the rule applies at some observation, and is never violated or unknown;
   - for `_broken`: the rule is violated at some observation where it applies;
   - for a disjoint `_target`: the rule applies at some observation.

   One of these checks can never be met:
   `no_effect 19: in no_effect_19_broken NRS_484B_307_12a is violated at no observation at which it applies`.

## Why the node is wrong
- **Span a2, `no_effect` entry 19** (`NRS_484B_307_12a`, reason `cumulative`). It has the planned
  witness pair `no_effect_19_complied` / `no_effect_19_broken`.
- `NRS_484B_307_12a` is a **permission**. Its contract says: "Obligation: None: a permission (the
  formula tt) … is never violated". The plan's own narrative for `no_effect_19_broken` says the
  same: "A permission is never violated; on the nearest trace … NRS_484B_307_12b is violated".
- The gate's check for a cumulative entry's `_broken` witness requires **the entry's own rule**
  (12a) to be violated at an observation where it applies. 12a's obligation is `tt`, so no trace
  can do that. The violation the narrative puts on 12b does not count, because the entry names
  12a. My files cannot fix this.
- **What planning must change:** entry 19 cannot be a `cumulative` `no_effect` with a `_broken`
  witness. Options for the plan agent:
  - give 12a a classification whose witnesses do not require it to be violated (for example, one
    where the gate checks only that the permission applies and this node is compliant there);
  - or drop the `_broken` witness for this permission;
  - or re-plan the reference so 12a's case is handled another way.

  Entry 20 (`NRS_484B_307_12b`, a real duty) already covers the red-X lane instruction.

## What was written (kept for the next session)
- **Rule** (`NRS_484B_300_1.lean`), written exactly as the node maps it:
  - **Class:** `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
  - **Applicability:** `¬officerDirects ∧ ¬(8c turn_on_red_after_stop ∨ 8d proceed_on_unchanging_red ∨ 9b proceed_on_unchanging_red_arrow)`.
    - `officerDirects` (span a5, lifts_duty) = `∃ device of kind human_direction d, ∃ region of kind travel_region r: dev_human_direction_role(d, police_officer) ∧ dev_governs(d, r) ∧ rel_occupies(s, r)`.
    - The three cases are `.ruleCase` calls with s ↦ s.
  - **Obligation** (spans a6 + a4): `.lawful (.purpose .deviceInstruction) "s"`.
  - No narrowings: I made no reading choice beyond the record's.
- **Witnesses:**
  - The five main witnesses are built on a four-leg intersection.
  - Their `setMembers` is a small stop-sign instruction rule that declares `deviceInstruction`.
  - The `no_effect` witnesses are still placeholders and have to be rebuilt once the plan is fixed.

## Open items the next session will meet (not defects of the node)
- **`no_effect` scenes:** each must make the actual library rule apply and be complied with or
  violated. Many of those rules turn on heading change since entering the intersection, so the
  trace must be sampled at least as densely as `p.heading_since_step_carla_scene_graph` from the
  observation before entry onwards.
- **VACUOUS check:** the gate did not get this far. It will probably require `branch_n` witnesses
  in which each composed case (8c, 8d, 9b) holds and lifts a violated device instruction.

## Choices the node left open
None. Every span is written as the record maps it.

## Why I finished
The node is wrong. The planned witness `no_effect_19_broken` requires a permission
(`NRS_484B_307_12a`) to be violated, which no trace can show, so this node cannot reach `OK`
until planning changes how entry 19 is classified or witnessed.
