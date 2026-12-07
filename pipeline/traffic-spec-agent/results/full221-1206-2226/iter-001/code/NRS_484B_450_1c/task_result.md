# NRS_484B_450_1c — task result

**Final verdict: OK** (gate run 2 of 6).

## Gate runs
1. `WITNESS_FAIL` — `blind` was unknown for `absent_atom:sig_door_open` (drv.motion.standing reads the
   doors) rather than only for the masked `kin.speed`. Fix: the subject's doors are observed closed
   (`doorsOpen := some []`) in every witness.
2. `OK` — 14 witnesses. The gate noted that 3 witnesses are "not decided with the run's library as the
   rule-set members" (reported, not judged): those whose verdict depends on `requiredBy`, which the
   witnesses decide with their own member rule.

## How the rule is written
- Class: `ru_aggregate s DEF-NRS-484A-320::vehicle`. Applicability: `ru_subject s` and s's footprint
  overlaps some region of kind intersection.
- Obligation: not (at_rest ∨ standing) — or any of the four `meets_duty` exceptions:
  - s4: some traffic member t ≠ s either in s's path ahead with surface gap ≤ p.queue_standstill_gap,
    or closing on s within p.conflict_horizon to a centre distance below p.conflict_clearance.
  - s5: `requiredBy .halt "s"`.
  - s6: a police officer's direction, indication stop, governing a travel region s occupies.
  - s7: s halted short of the entrance mark of a carrier c into an intersection x, where c is governed
    by a stop sign or by a signal showing circular_red / red_arrow(any direction) / flashing_red; or a
    railway signal or gate (lights flashing, gate lowering or down) governs a travel region s occupies.
- `purposes := [.standingOrParking]`, which the node declares.

## Choices the node left open
- s2: the prohibited conduct is `at_rest ∨ standing`, as the record names both concepts. Standing
  contains the at-rest halt.
- s4: `rel.surface_gap` is read as the gap's distance, with no component selected.
- s7: red_arrow is tested for every arrow direction.
- No narrowing is declared.

## Witnesses
These cover forbid, permit, idle, blind, the planned branch_1 (queue ahead) and branch_2 (police),
and the two purpose witnesses. I added more branches so every leaf is exercised:
- branch_3: closest approach.
- branch_4: requiredBy, through a member rule requiring a halt at a circular_red signal.
- branch_5: stop sign at the entrance mark.
- branch_6: flashing_red signal at the entrance mark.
- branch_7: railway lights flashing.
- branch_8: railway gate down.

## Doubts (also in node_report.json)
- s7: drv.position.halted_short_of_entrance_mark requires that s's footprint does not overlap the
  intersection x being entered. The rule applies only while s overlaps an intersection, so the
  device limb can hold only where s is in one intersection and short of another's entrance mark
  (branch_5/6 build exactly that).
- s6/s7: device governance is read on a travel region s occupies, the intersection included. The
  dev.governs contract asks that governance of an intersection be read through a carrier entering
  it (st.lane_enters), and st.lane_enters is not claimed.

## Why I finished
The gate returned OK.
