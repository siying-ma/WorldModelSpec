# NRS_484B_500 — task result

**Final verdict: OK** (16 witnesses, 24 names, composes nothing).

## Gate runs
1. `OK` — first run, on the files as first written. Nothing changed afterwards.

(One stray shell command with extra arguments was refused by the hook before it ran; it was not a gate run.)

## How the rule is written
- Class of `s`: `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- Applicability: `ru_subject s` ∧ ∃ travel region `r` (`rel_occupies s r` ∧ ∃ zone sign `z` (`dev_governs z r` ∧ kind `hazardous_place` ∧ ¬`dev_zone_sign_end z`)).
- Obligation: ¬`drv_motion_at_rest s` (p.halt_speed_tolerance), or one of the excepted halts:
  - (a) ∃ road user `o` ≠ `s`: (`drv_interaction_in_path_ahead s o` ∧ `rel_surface_gap s o` ≤ p.queue_standstill_gap) ∨ (`prim_closest_approach_within s o` ∧ `prim_closest_approach_distance s o` < p.conflict_clearance), both with horizon p.conflict_horizon.
  - (b) ∃ human direction `h` with role `police_officer` and indication `stop` that governs a travel region `s` overlaps.
  - (c) ∃ travel region `c`, intersection `x`: `drv_position_halted_short_of_entrance_mark s c x` (p.halt_speed_tolerance, p.stop_point_tolerance) ∧ (a stop sign governs `c` ∨ a traffic signal governs `c` and shows circular_red, flashing_red or red_arrow(any direction)); or a railway signal or gate whose lights are flashing or whose gate is lowering, down or raising governs a travel region `s` overlaps.
- Purposes: `standingOrParking`, `deviceInstruction`.

## Choices the node left open
- The carrier `c` ranges over the record's `travel_region` kind. The concept itself requires that `c` is a carrier entering `x`.
- I wrote "red_arrow" as the disjunction of its four direction spellings (left, right, straight, u_turn), so any red arrow counts. That is exactly what the record names, so it is not a narrowing.
- I declared no narrowings of my own.

## Witnesses
These are the planned scenes, plus branches that exercise every leaf of the obligation:
- branch_4: a car closing from behind within the conflict horizon.
- branch_5: a police officer directing stop.
- branch_6: a railway device with lights flashing and the gate up.
- branch_7: a railway device with lights dark and the gate down.
- branch_8: a stop sign at the stop line.

## Why I finished
The gate returned `OK`, and I have no open doubt about the node's mapping.
