# NRS_484B_300_1 — task result

## Final verdict

`WITNESS_FAIL`, on one check only:

```
no_effect 19: in no_effect_19_broken `NRS_484B_307_12a` is violated at no observation at which it applies to the road users the entry maps
```

No witness can pass this check. The node is wrong (see below).

## The rule as written

- Binder `s`, class `ru_aggregate s "DEF-NRS-484A-320::vehicle"` (a3).
- Applicability:
  - a5 (lifts_duty), negated: there is no device of kind `human_direction` whose `dev_human_direction_role` is `police_officer` (any indication) and that governs (`dev_governs`) a `travel_region` that s's footprint overlaps (`rel_occupies`).
  - a2: three exceptions, each written as `.not (.ruleCase …)` with s ↦ s:
    - `NRS_484B_307_8c` / `turn_on_red_after_stop`
    - `NRS_484B_307_8d` / `proceed_on_unchanging_red`
    - `NRS_484B_307_9b` / `proceed_on_unchanging_red_arrow`
- Obligation (a4 + a6): `.lawful (.purpose .deviceInstruction) "s"`.
- No narrowings, purposes or cases. The node declares none, and the record left no choice open.

## Gate runs (3 of 6 used)

1. `WITNESS_FAIL`. I ran this by accident on the harness skeleton witnesses. The rule itself had no static defects. The output showed what the no_effect checks require:
   - **Complied witness:** the library rule applies and is never violated or unknown.
   - **Broken witness:** the library rule is violated at some observation where it applies.
   - **Overlap:** this rule applies at some observation where the library rule does.
   - **Target / node witnesses:** in `_target` the library rule applies and this rule does not; in `_node` this rule applies.

   **Change:** I wrote all witnesses on one four-leg intersection map plus a lane-control map. Each witness lists its own set members:
   - `w_stop_sign_halt`: a stop-sign instruction.
   - `w_red_no_entry`: a steady red's instruction.
   - `w_<library id>`: a member whose obligation is `.rule <library id>`, so this rule's verdict follows the no_effect rule's verdict.

   I also added `branch_2/3/4` so each `ruleCase` exception lifts a duty in some witness.
2. `WITNESS_FAIL`, two causes:
   - The witnesses that read a heading change since entry (4a_o1, 5a_o1, 7a_o1, 9a_o1, 8a_o1 complied, branch_2) were `unknown [sampling_gap:heading_since]`: a 0.1 s sampling exceeds the reviewed step `p.heading_since_step_carla_scene_graph`.
   - The 12a check, as in the final run.

   **Change:** I resampled those traces at 10 ms, with yaw rates of ±1000°/s (still 10° per sample, 90° per turn).
3. `WITNESS_FAIL`. Only the 12a check remains. Every planned witness and every added branch now reaches its expected verdict, including:
   - `blind` (unknown only for `dev.human_direction`);
   - `branch_1` (the officer lifts the duty);
   - `branch_2/3/4`: the 8c, 8d and 9b cases each lift a red-entry duty.

## Choices left open and what I chose

- **Set members.** The witnesses are not allowed to read the library, so `lawful` ranges over small rules written in the witness file. For each no_effect pair, the member is "compliance with that library rule". The pedestrian `_target`/`_node` witnesses and the stop-sign scenes use a stop-sign member that I wrote.
- **Assumption spellings.** I declared these with the `asm.` prefix in every yield and signal scene, and the gate accepted them:
  - `asm.lawful_presence_in_intersection_or_adjacent_crosswalk`
  - `asm.lawful_presence_in_adjacent_crosswalk`
  - `asm.lawful_use_of_intersection`
  - `asm.within_city_limits`
- **Lane count on lane 10.** Lane 10 is given count 2 (not the rightmost lane) except in `no_effect_12_complied`/`branch_2`. This keeps the 8c case decidedly false wherever s waits at a red without turning right.

## Why I finished — the node is wrong

**Span a2, `no_effect` entry 19: `NRS_484B_307_12a`, reason `cumulative`, witnesses `no_effect_19_complied` / `no_effect_19_broken`.**

- **What the check needs:** the cumulative check requires `no_effect_19_broken` to show 12a *violated* at an observation where it applies.
- **Why it can't hold:** 12a is a permission. Its record says "Obligation: None: a permission (the formula tt). The node declares the case drive_in_green_arrow_lane and is never violated."
- **The plan's own narrative says so too:** "A permission is never violated. On the nearest trace: … NRS_484B_307_12b … is violated".
- **What the witness does:** I built that nearest trace. s moves from the green-arrow lane into the red-X lane and keeps moving, so 12b is violated and this rule is violated. 12a is still never violated, so the check fails on every possible trace.
- **12a has no effect on this rule anyway:** `lawful` never ranges over a permission (`RuleSet.lawfulMembers` excludes `permission` rules), so 12a cannot change this rule's verdict.

**What the plan agent must change:** stop listing 12a as a `cumulative` no_effect entry that needs a `_broken` witness. Either:
- drop the entry: the rule-set operator already excludes permissions, and the record's `why` ("it permits no departure from any device instruction") says the same; or
- re-file it under whatever no_effect form the gate provides for a permission, one that needs no violated witness.

Nothing else in the node needs changing. The rule and the other 47 witnesses pass every check the gate has reached so far. Because the gate stops at `WITNESS_FAIL`, the stages after it (e.g. `VACUOUS`) have not run yet.
