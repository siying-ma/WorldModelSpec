# NRS_484B_307_5a_o2 — task result

## Final verdict: OK

## Gate runs
1. **OK**: 9 witnesses, 14 names, composes nothing. The gate also said: "reported, not judged: 3 witness(es) not decided with the run's library as the rule-set members". This is informational. The `lawful` leaf ranges over each witness's own `setMembers`. Against the run's library instead, three witnesses don't reach a decided verdict. No edits followed this run.

## How the rule is written
- **Class of `s`** (b2/b5): `ru_aggregate s DEF-NRS-484A-285::traffic` ∧ `ru_aggregate s DEF-NRS-484A-320::vehicle`.
- **Applicability** (b1, b3, b11): ∃ traffic-signal head `h`, ∃ intersection `x`, ∃ travel region `c` such that:
  - `h` shows `green_arrow(straight)` and none of the other 22 states of the dev.traffic_signal contract ("alone").
  - `dev_governs h c` and `st_lane_enters c x`.
  - `since (rel_occupies s x) (rel_occupies s c)`: the subject is on `c`, or has been in `x` at every observation since it was last on `c`.
- **Obligation** (b6–b10): the subject grants precedence, or no qualifying road user exists for any such selection.
  - Granting precedence is `drv_motion_at_rest s [p.halt_speed_tolerance]` ∨ `kin_accel_longitudinal s ≤ −p.conflict_response_deceleration`.
  - The selection of `h`, `x` and `c` is written in full a second time (rule 3c).
  - The road user `o` is not `s`, and is either:
    - a vehicle aggregate member with `prim_closest_approach_within` over p.conflict_horizon and a distance below p.conflict_clearance, or
    - a pedestrian aggregate member under the p.pedestrian_crossing_conflict_* pair.
  - `o` is in `x`, or in a crosswalk the source records as marking the entrance (`st_entrance_of`) of a travel region `a` that enters `x`.
  - `lawful (purpose deviceInstruction) o` holds.
- `purposes := [.deviceInstruction]` is added, because the node declares that purpose. The skeleton did not have it.
- No narrowings, operationalizations, residues or compositions.

## Choices the node left open
- **"alone"**: I negated every other state the dev.traffic_signal contract lists, including `dark` and `unknown`. So a head that reports `unknown` alongside the straight arrow makes the rule not applicable rather than unknown.
- **purpose_device_instruction_off**: the narrative says "the head beside c governs only the neighbouring lane". Core's `purposeControls` for `deviceInstruction` requires the second witness to hold no device at all. So `_off` uses the same scenes as `_on` with the device list empty, and the verdict is still not_applicable.
- **Rule-set members**: every witness passes one small device-instruction rule to `lawful`: a road user on a travel region governed by a head showing circular_red is to be at rest. The road users the subject must yield to are not on such a region, so they are lawful.
- **Added branches** to make every leaf do work:
  - `branch_2` (violated): the car has already entered `x` from `c` when the conflict starts, which exercises the `since` limb.
  - `branch_3` (compliant): the car stands at rest while a pedestrian's approach conflicts with it, which exercises `drv_motion_at_rest`.

## Why I finished
The gate returned OK. One doubt is left open on b1 ("alone" and the `unknown` state) and is recorded in `node_report.json`.
