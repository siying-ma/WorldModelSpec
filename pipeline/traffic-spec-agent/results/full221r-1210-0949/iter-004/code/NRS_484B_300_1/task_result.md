# NRS_484B_300_1 — task result

**Final verdict: OK** (gate run 3 of 6; two earlier runs on the unchanged skeletons were not counted).

## Gate runs

| run | verdict | what changed after it |
|---|---|---|
| skeleton (uncounted, ×2) | CHECK_FAIL: the three exception compositions not read | wrote the rule and all witnesses |
| 1 | WITNESS_FAIL: `no_effect_17_broken`: `NRS_484B_307_8e` is never violated | re-sampled the cut-through at 0.5 s, routed it through a driveway entrance (region 24), and added a second spelling of the assumption id |
| 2 | WITNESS_FAIL: `within_city_limits` is not a well-formed assumption id | dropped that spelling (kept `asm.within_city_limits`); in both 8e witnesses head 50 now governs lanes 10 and 11 only, not the junction X, which also lies on the cross street's highway and showed red |
| 3 | OK | — |

The gate's OK output carries one note: "reported, not judged: 9 witness(es) not decided with the run's library as the rule-set members". Those witnesses pass against the members the witness file declares. Re-evaluated with the run's library as the `lawful` scope, nine of them do not get a decided verdict. Which nine the gate does not say.

## The rule

- **Class (l2):** `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- **Applicability:** four parts, all required.
  - **l5/l6:** `officialDevice`. Some travel region `s` occupies (`existsRegion travel_region`, `rel_occupies`) is governed (`dev_governs`) by a traffic signal head, a pedestrian signal head or a regulatory sign. There is one disjunct per device kind, written as `existsDevice` of that kind. This follows the record's observable reading of "official … placed in accordance with the chapters".
  - **l4 (lifts_duty, negated):** no device of kind `human_direction` with `dev_human_direction_role … police_officer` governs a travel region `s` occupies.
  - **l1:** `.not (.ruleCase …)` for `NRS_484B_307_8d` / `proceed_after_two_cycles`, `NRS_484B_307_9b` / `proceed_after_two_cycles` and `NRS_484B_307_12a` / `drive_in_green_arrow_lane`, each with map `{s ↦ s}`.
- **Obligation (l3):** `.lawful (.purpose .deviceInstruction) "s"`.
- No narrowings of my own, no params, no literals. `purposes` stays `[]`, as in the record.

## Choices the node left open

- **Where l6 goes.** The record's applicability text ("s … at any observation") does not mention the device condition, but the element claims its atoms and the harness skeleton lists l5/l6 under the applicability. I conjoined it there. As a result, a lane control signal, stop sign, yield sign or speed-limit sign alone does not engage the rule (`branch_4`). This is recorded as a doubt in `node_report.json`.
- **The members `lawful` ranges over in each witness.** These are small rules of the witness file's own, all declaring `deviceInstruction`:
  - `W_yield`: at rest, braking, or on no collision course.
  - `W_redStop`: no entry to the junction from a lane under a red.
  - `W_redX`: at rest under a red X.
  - `W_leftPath` / `W_straightPath`: keep to the arrow's path.
  - `W_onHighway`: stay on the highway.

  The no_effect witnesses were built so that the library's target rule reaches the expected verdict. The gate checked all 21 no_effect entries against the library rules and they hold.
- **Branch witnesses** (added for leaf coverage):
  - `branch_1`: the 12a lane-use case holds, so the rule does not apply even though a member is broken.
  - `branch_2`: a regulatory sign is the only official device.
  - `branch_3`: a pedestrian head is the only official device.
  - `branch_4`: there is no official device, only a lane control signal, and the rule does not apply.
- **`permit`.** A green down arrow ahead of `s` makes the 12a case hold, which would make the rule not applicable. So `s` passes under the gantry: the first instant is not applicable, and later instants are compliant.

## Why I finished

The gate returned OK, and I found no defect in the node. Two doubts remain about the record's reading; they are in `node_report.json`.
