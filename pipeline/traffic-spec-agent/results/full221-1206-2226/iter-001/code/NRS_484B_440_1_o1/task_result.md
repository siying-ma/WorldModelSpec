# NRS_484B_440_1_o1 — task result

**Final verdict: OK** (18 witnesses, 29 names, composes nothing)

## Gate runs
1. `DECLARATION_MISMATCH` — `purposes [] ≠ ['standing_or_parking']`. Added `purposes := [.standingOrParking]` to the rule (and replaced `k` arithmetic with `Int.ofNat k` in the witnesses as a precaution).
2. `OK`.

## How the rule is written
- Class: `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- Applicability: `ru_subject s` ∧ ¬asm.in_business_or_residence_district ∧ ∃ highway h (s occupies h ∧ ∃ roadway r (s occupies r ∧ r on h) ∧ ∃ shoulder sh (sh on h ∧ distance(s, sh) ≤ p.offroad_refuge_reach)) ∧ ¬(ru_disabled s ∧ s occupies a roadway lying on a highway ∧ ¬holdsFor(time, p.disabled_vehicle_removal_time, at_rest s)).
- Obligation: ¬(at_rest s ∨ standing s) ∨ the stop definition's exceptions:
  (a) another road user t is in s's path ahead with surface gap ≤ p.queue_standstill_gap, or approaches s within p.conflict_horizon to a closest distance < p.conflict_clearance;
  (b) a police officer's `stop` direction governs a travel region s occupies;
  (c) s is halted short of the entrance mark of an approach carrier c into an intersection x, where c is governed by a stop sign or by a signal head showing circular_red, flashing_red or red_arrow (any direction); or a railway signal/gate with lights flashing or gate lowering/down governs a travel region s occupies.

## Choices the node left open
- "red_arrow": written for every arrow direction (left, right, straight, u_turn). No narrowing declared.
- s14's highway is not required to be the same highway h as in s1/s7. The record maps it only as "a roadway lying on a highway".

## Witnesses
These are the planned ones (forbid, permit, idle, blind, branch_1–3, purpose pair) plus:
- branch_4: conflict from behind (compliant)
- branch_5: police officer (compliant)
- branch_6: stop sign at the stop line (compliant)
- branch_7: red signal at the stop line (compliant)
- branch_8: railway lights flashing (compliant)
- branch_9: railway gate down (compliant)
- branch_10: disabled for 80 min, so the stay is no longer temporary (violated)
- branch_11: a road user passes 4 m to the side, no conflict (violated)
- branch_12: a road user is ahead with a 10 m gap, not a queue (violated)

## Doubt (also in node_report.json)
s4 claims both `drv.motion.at_rest` and `drv.motion.standing`. Standing implies at rest, so in the disjunction the standing leaf never decides a verdict. The gate accepted it.

## Why I finished
The gate returned OK.
