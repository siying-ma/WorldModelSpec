# LVMC_11_40_070 — task result

## Final verdict: OK

## Gate runs
1. **OK** — on the first run: 11 witnesses, 11 names, composes nothing. The gate also said: "reported, not judged: 7 witness(es) not decided with the run's library as the rule-set members." The witnesses pass with their own `setMembers`. With the run's actual library as the members, 7 of them do not reach a decided verdict. I take this to mean the library has no vehicle rule with purpose `device_instruction` yet, or none that decides these scenes. It does not affect this node's verdict.

## How the rule is written
- **Class (d1–d3):** `s` is in any one of the three admitted aggregates, each written as `ru_aggregate` with the aggregate id.
- **Applicability (d5, lifts_duty, negated):** the rule does not apply where a `human_direction` device with role `police_officer` governs a travel region that `s` occupies. The indication itself is not read, as the record says.
- **Obligation (d4 + d6):** if a device of one of the five claimed kinds governs a travel region `s` occupies, then `lawful (asClassPurpose "DEF-NRS-484A-320::vehicle" deviceInstruction) "s"` must hold. The five kinds are traffic_signal, lane_control_signal, stop_sign, yield_sign and regulatory_sign. The device kinds appear only as quantifier kinds.
- `purposes := [.deviceInstruction]`, as the node lists it. I added no narrowings.

## Choices the node left open
- **How the d4 device atoms combine with the d6 rule-set operator.** I made a device governing the subject's travel region the antecedent of an implication, with `lawful(...)` as the consequent.
  - Why: with every device removed, `purpose_device_instruction_off` must be compliant, so the device condition cannot be a conjunct of the duty or part of the applicability.
- **The set members in the witnesses.** Each witness gets five small vehicle rules with purpose `device_instruction`, one per device kind:
  - stop sign: halt within 3 s before entering;
  - traffic signal: no entry on circular red;
  - yield sign: at most 3 m/s on entry;
  - regulatory sign: no travel on a lane a `do_not_enter` sign governs;
  - lane-control signal: no travel on a lane under a red X.
- **Extra witnesses.** I added `branch_2`–`branch_5` (all violated) so that each device-kind disjunct is exercised.

## Why I finished
The gate returned OK. I wrote one interpretive doubt to `node_report.json`.
