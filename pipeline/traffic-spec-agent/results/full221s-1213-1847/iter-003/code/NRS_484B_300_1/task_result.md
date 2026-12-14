# NRS_484B_300_1 — task result

## Final verdict

**WITNESS_FAIL** (gate run 3 of 6 counted). The only defect left is in the node record, not the
files:

```
no_effect 20: in no_effect_20_broken `NRS_484B_307_12a` is violated at no observation at which it applies to the road users the entry maps
```

All other witnesses pass: every node verdict, and every `no_effect` evaluation of the 307 rules beside
the node. That covers forbid, permit, idle, blind, branch_1 (8c turn_on_red holds, NA), the no_effect
pairs 1–19 and 21, and branches 2–8.

## The node is wrong: `no_effect` entry 20 (span t2, NRS_484B_307_12a, reason `cumulative`)

- NRS_484B_307_12a is a **permission**. Its contract says: "Obligation: None: a permission (the
  formula tt) … is never violated." The plan's own narrative for `no_effect_20_broken` says the same:
  "as a permission it is never violated".
- A `cumulative` entry gives a complied/broken pair, and the gate requires the composed rule to be
  violated in the broken witness. A rule whose obligation is `tt` cannot be violated on any trace, so
  this pair cannot be satisfied whatever the scene. The `no_effect_20_broken` trace does what the
  narrative asks: s drives in lane 1 under a green down arrow ahead, 12a applies, and s enters the
  intersection on a red alone. The node is violated there, as planned, but 12a cannot be.
- **What the plan must change:** take NRS_484B_307_12a out of the `cumulative` `no_effect` entries, or
  give it a reason whose witnesses do not need a violation of 12a. 12a states what a green down arrow
  allows and constrains nothing. A permission is also outside `lawful`'s scope ("drawn from the run's
  rules that are no surrogate and no permission"), so it can neither relieve nor break the duty
  stated here. Its words in t2 have no effect on this node's verdict, and it needs no "broken"
  witness. If an entry is still wanted, `no_effect_20_complied` (12a applies, the node is compliant)
  already shows that. The rule itself does not change.

## Gate runs

1. (uncounted, skeleton) CHECK_FAIL: the three exception compositions were not read yet.
2. Counted run 1: BUILD_FAIL. A helper rename in the witness file lost a space (`fixture"…"`).
   Fixed.
3. Counted run 2: WITNESS_FAIL on the real rules beside the node:
   - 4a_o1, 5a_o1, 7a_o1 and 9a_o1 (heading change since entry) failed in both witnesses of each
     pair. This was consistent with the 0.1 s sampling exceeding the run's
     `p.heading_since_step_carla_scene_graph`. I redrew the turns and the straight run at 0.05 s, with
     a yaw rate of ±100 °/s over 18 steps of 5°.
   - 8e broken: signal head 100 also governs the intersection, which lies on the cross highway. The
     8e "no red on the cross road" test plausibly read that as unknown. In the 8e traces the head
     now governs only the two approach lanes.
   - 12a broken: the permission defect above.
4. Counted run 3: WITNESS_FAIL, 12a broken only.

## How the rule is written (no narrowings declared)

- **t3:** the binder class is `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- **t6** (`lifts_duty`): negated in the applicability. It is some `human_direction` device with
  role `police_officer` that governs (`dev_governs`) a `travel_region` that s occupies
  (`rel_occupies`). The record says the indication is shown by the direction's presence, so no
  indication value is required.
- **t2:** `.not (.ruleCase …)` for each of three cases, all with s ↦ s, conjoined into the
  applicability:
  - NRS_484B_307_8c `turn_on_red`
  - NRS_484B_307_8d `proceed_after_two_cycles`
  - NRS_484B_307_9b `proceed_after_two_cycles`
- **t4 + t5:** the obligation is: if some travel region s occupies is governed by a device of the
  nine kinds the element names, then `lawful (purpose deviceInstruction) "s"`. With no such device
  the duty is met, as the record's obligation states.

## Choices in the witnesses (test fixtures, not readings)

- The rules `lawful` ranges over are small `setMembers` fixtures, each declaring
  `deviceInstruction`:
  - steady red
  - red X
  - yield within 15 m
  - no straight exit under a lone turn arrow, no turning exit under a lone straight arrow
  - no driveway cut-through under red
  - one per remaining device kind: stop, yield, speed limit, do_not_enter, HOV zone, railway gate,
    temporary closure
- The signal head governs the approach lanes and the intersection. This keeps "a device governs a
  region s occupies" true while s is inside the junction.
- I added `branch_2`…`branch_8`, one per device kind not reached by the planned scenes. In each, that
  kind is the only device governing s's lane.

## Why I finished

The files pass everything except a check that no scene can satisfy: the plan requires a permission
rule (NRS_484B_307_12a) to be violated in `no_effect_20_broken`. That is a blueprint defect for the
plan agent to fix (no_effect entry 20, span t2). It cannot be repaired in Lean, so I ended the
session with 3 counted gate runs left instead of spending them.
