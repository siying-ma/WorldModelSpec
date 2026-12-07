# NRS_484B_440_1_o3 — task result

**Final verdict: OK** (gate run 1 of 6: `OK — 16 witnesses, 27 names, composes nothing`).

## Gate runs
1. `OK` — first submission of the rule and 16 witnesses; nothing changed after it.

(One mistaken shell call — the gate command with extra arguments — was refused by the hook before running; it was not a gate run.)

## How the rule is written
- Class: `ru_subject s ∧ ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- Applicability: `¬asm.in_business_or_residence_district` ∧ s occupies a highway h and a roadway r with `st_on_way r h` ∧ ¬(disabled exception).
- Disabled exception (s13–s16, lifts_duty): `ru_disabled s` ∧ the same paved-part selection ∧ `¬holdsFor .time p.disabled_vehicle_removal_time s (drv_motion_at_rest s)` (the operationalization).
- Obligation: `(at_rest s ∧ ¬excusedHalt) → ∀ highway h, ∀ roadway r, (occ s h ∧ occ s r ∧ on_way r h) → st_sight_distance r ≥ 200 ft`.
- excusedHalt (the stop definition's exception, as the record lists it): another road user in s's path ahead with surface gap ≤ p.queue_standstill_gap, or approaching within p.conflict_horizon to a closest-approach distance < p.conflict_clearance; a police officer's stop direction governing a travel region s occupies; `drv_position_halted_short_of_entrance_mark s c x` with c governed by a stop sign or a signal showing circular_red / red_arrow(any) / flashing_red; a railway signal or gate (lights flashing, or gate lowering/down) governing a travel region s occupies.
- `purposes := [.standingOrParking]` added from the node's `purposes`.

## Choices the node left open
- st.sight_distance is a region attribute: read at the roadway s occupies on the highway s occupies (the applicability's selection re-written in the obligation, every such roadway).
- "active" railway device: lights flashing, or gate lowering or down (bell not read).
- "red_arrow": any direction.
- The device's governance is read on the carrier c (not on the intersection itself).
- No narrowings declared.

## Witnesses
forbid, permit, idle, blind, branch_1, the two purpose controls as planned; branch_2 (queued vehicle ahead), branch_3 (vehicle approaching from behind), branch_4 (police stop), branch_5 (stop sign at stop line), branch_6 (red signal), branch_7 (rail lights flashing), branch_8 (rail gate down) — all compliant; branch_9 (disabled, temporary: not applicable); branch_10 (disabled at rest 3660 s: violated).

## Why I finished
The gate returned `OK` on the first run.
