# NRS_484B_477_1a — task result

**Final verdict: OK** (gate run 1 of 6: `OK — 16 witnesses, 25 names, composes nothing`).

## Gate runs
1. `OK`: first submission; nothing was changed after it.

## How the rule is written
- Class of `s`: `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- Applicability: `ru_subject s` ∧ s occupies some `alley` (s5) ∧ `asm.in_business_district` (s6) ∧ ¬`asm.local_ordinance_on_alley_halting` (s1, lifts_duty).
- Obligation: ¬(at_rest ∨ standing), **or** expeditious loading (at_rest ∧ `sig_door_open s` ∧ ¬`holdsFor .time p.commercial_loading_dwell_time s at_rest`) (s7/s8, meets_duty), **or** one of these exceptions to "stop":
  - **Conflict:** some other road user approaches s within `p.conflict_horizon`, with a closest-approach distance below `p.conflict_clearance`; or it lies in s's path ahead with a surface gap of at most `p.queue_standstill_gap`.
  - **Police:** a police officer's stop direction governs a travel region that s occupies.
  - **Stop sign or signal:** s is halted short of the entrance mark of a carrier c that it occupies, leading into intersection x. c is governed by a stop sign, or by a signal showing circular_red, red_arrow (any of the four directions), flashing_red or circular_yellow.
  - **Railway:** a railway signal or gate governs a travel region that s occupies, with flashing lights or the gate lowering or down.
- `purposes := [.standingOrParking]`, as the node declares.

## Choices the node left open
- **"Stop, stand or park":** written as `at_rest ∨ standing`. Standing implies at rest, so this is the same as the record's "s is not at rest". The `drv.motion.standing` claim is used without changing what the formula means.
- **Door open:** read on either side (`sig_door_open [s]`, with no side argument), since the record names no side.
- **`ru_subject`:** placed in the applicability rather than in the class, because the class elements list only the aggregate.
- **Carrier kind for the stop sign / signal limb:** written as `travel_region`, the kind `dev.governs` admits. I added `rel_occupies s c` explicitly so the formula states the approach anchor.
- **Narrowings:** none declared.

## Witnesses
The 9 planned scenarios plus branches 4–10:
- **branch_4:** conflict by closest approach.
- **branch_5:** a queued car in s's path ahead.
- **branch_6:** a police officer directing stop.
- **branch_7:** a stop sign at the stop line.
- **branch_8:** a red signal at the stop line.
- **branch_9:** railway lights flashing.
- **branch_10:** railway gate down.

The loading witnesses are sampled every 60 s: 5 minutes for `permit`, 24 minutes for `branch_1`.

## Why I finished
The gate returned `OK` on the first run. I have no open doubts about how the node is mapped.
