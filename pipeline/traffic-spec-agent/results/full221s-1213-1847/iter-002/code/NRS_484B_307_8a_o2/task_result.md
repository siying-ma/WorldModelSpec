# NRS_484B_307_8a_o2 — task result

**Final verdict: OK** (16 witnesses; composes NRS_484B_307_8c, NRS_484B_307_8d)

## Gate runs

1. (skeleton, uncounted) CHECK_FAIL: the 8c and 8d exceptions were not read. Expected, since nothing was written yet.
2. (skeleton, uncounted) Same as run 1. I triggered this by mistake while trying to read a Core file.
3. WITNESS_FAIL: `branch_2` gave violated. 8d's case `proceed_after_two_cycles` did not hold: in the trace the red was already on and s was already at rest at the first observation. **Change:** s now arrives under yellow and comes to rest as its head turns red. After that the cross-approach head rises to green six times, and then s proceeds.
4. WITNESS_FAIL: `branch_2` gave unknown, with reasons `sampling_gap:heading_since` and `assumption_missing:asm.no_turn_prohibiting_device`. 8d reads a heading change and an assumption. **Change:** branch_2 now samples every 50 ms, observes the motorcycle's yaw rate (zero) and declares `asm.no_turn_prohibiting_device = true`.
5. BUILD_FAIL: I wrote `some 0` for a `Q` value, which doesn't build. **Change:** it is now `Units.degrees 0`.
6. VACUOUS: no witness exercised the obligation's leaf "every head governing c" (`dev_governs e c`). **Change:** added `branch_10`. In it s straddles lane 10 (red alone) and lane 13 (green). The stop line marks only lane 13, and s crosses it. The result is compliant only because lane 13, under green, is not a selected carrier.
7. **OK**.

## How the rule is written

- **Class (s4):** `ru_aggregate` for `DEF-NRS-484A-285::traffic` and for `DEF-NRS-484A-320::vehicle`.
- **Applicability (s2, s5):**
  - s occupies a carrier c that enters an intersection x (`rel_occupies`, `st_lane_enters`).
  - At least one traffic signal head governs c, and every head that governs c shows `circular_red` and none of the head's other states.
  - Carriers are taken the way the `st.lane_enters` contract says: lanes first. A travel region of another kind counts only when no lane s occupies enters x.
  - Neither `ruleCase NRS_484B_307_8c turn_on_red` nor `ruleCase NRS_484B_307_8d proceed_after_two_cycles` holds.
- **Obligation (s9):**
  - It repeats the whole carrier selection, so it refers to the same carriers as the applicability.
  - For each selected carrier, s must not pass the carrier's stopping place. The stopping place is the stop line recorded as marking c; if no stop line marks c, the crosswalk recorded as marking c; if neither, x itself.
  - "Passing" means s's footprint enters that place (`drv_position_enters_region`). For x, it must also have occupied c at the observation before. I wrote that last part as "does not enter c at this observation": the selection already puts s on c now, so the two say the same thing, and this way it goes through the claimed concept instead of copying its rising edge.
  - Because the duty quantifies over every selected carrier, it is owed through each one.
- **Purposes:** `[.deviceInstruction]`. The skeleton left this out; the node declares it.

## Choices the node left open

- **"No other state":** I listed every other spelling of the head's state enumeration: all arrows in all four directions, plus `dark` and `unknown`.
- **A head must exist:** "every head governing c" would be true by default if no head governed c, so I also require that some head governs c ("the signal" assumes there is one). Without this, `purpose_device_instruction_off` would not come out not_applicable.
- **No narrowings declared:** both choices above are on s2, which is a trigger span and can't be narrowed. I recorded them as doubts in `node_report.json`.

## Witnesses

- **Planned:** forbid, permit, idle, blind, branch_1, branch_2, and the two purpose witnesses.
- **Added:**
  - branch_3: the carrier is a roadway segment rather than a lane (violated).
  - branch_4: the lane-first guard in the applicability (not applicable).
  - branch_5: the stopping place is the crosswalk (violated).
  - branch_6: the stopping place is the intersection itself (violated).
  - branch_7: "no stop line marks c" is tested (compliant).
  - branch_8: "no crosswalk marks c" is tested (compliant).
  - branch_9: the lane-first guard in the obligation (compliant).
  - branch_10: "every head governing c" in the obligation (compliant).
- **branch_1 and branch_2** speak only at their crossing instants, set with `window`. Getting the 8d case to hold needed 50 ms sampling, an observed yaw rate and the assumption `asm.no_turn_prohibiting_device`. These are what 8d reads; this rule reads none of them.

## Why I finished

The gate returned OK on run 7.
