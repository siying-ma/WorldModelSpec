# NRS_484B_450_1c — task result

**Final verdict: OK** (15 witnesses, 22 names, composes nothing; "reported, not judged: 1 witness(es) not decided with the run's library as the rule-set members").

## Gate runs
1. Skeleton, unchanged (not counted): DECLARATION_MISMATCH — purposes `[]` and rule-set operators `[]` differed from the node. I added `purposes := [.standingOrParking]` and `.requiredBy .halt "s"`.
2. Full rule and witnesses: **OK**.

## Rule as written
- Class: `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- Applicability: `ru_subject s` ∧ ∃ intersection `i`, `rel_occupies s i` (s2, s11).
- Obligation: ¬`drv_motion_at_rest s` (p.halt_speed_tolerance), or one of four `meets_duty` exceptions:
  - s5: ∃ road user `o` that is not `s`, in `DEF-NRS-484A-285::traffic`, and either (`drv_interaction_in_path_ahead s o` ∧ `rel_surface_gap s o` ≤ p.queue_standstill_gap) or (`prim_closest_approach_within` ∧ `prim_closest_approach_distance` < p.conflict_clearance, both over p.conflict_horizon).
  - s6: `.requiredBy .halt "s"`.
  - s7: ∃ human direction, role police_officer, indication stop, that governs a travel region `s` occupies.
  - s8: ∃ travel region `c` that `s` occupies, governed by a stop sign or by a signal showing circular_red / red_arrow / flashing_red, where `s` overlaps neither the intersection `c` enters nor a crosswalk marking `c`'s entrance, and `s`'s body is within p.stop_point_tolerance of a stop line or crosswalk marking `c`'s entrance, or of the intersection `c` enters.

## Choices the node left open
- **"red_arrow" without a direction**: written as the four spellings `red_arrow(left|right|straight|u_turn)`. They are one enumeration, so they count as one leaf.
- **rel.surface_gap**: read as the distance, using the two-argument measure. The record names no component.
- No narrowings were declared.

## Witnesses
These are the planned ones: forbid, permit, idle, blind (kin.speed masked), branch_1 (oncoming car, closest approach), branch_2 (police stop), and the purpose pair.

I added:
- branch_3: red signal + stop line.
- branch_4: stop sign + crosswalk.
- branch_5: flashing red + edge of the entered intersection.
- branch_6: queued behind a car in the path ahead.
- branch_7: flagger stop; a small set-member rule requires the halt (s6).
- branch_8: violated — halted inside the intersection the governed lane enters.
- branch_9: violated — standing on the entrance crosswalk.

## Why I finished
The gate returned OK. I wrote one doubt about s8 in `node_report.json`.
