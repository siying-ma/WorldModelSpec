# NRS_484B_450_1a — task result

**Final verdict: OK** (15 witnesses, 23 names, composes nothing; gate note: "reported, not judged: 4 witness(es) not decided with the run's library as the rule-set members").

## Gate runs
1. `WITNESS_FAIL` — `blind` was unknown for `sig_door_open` (read by `drv.motion.standing`) as well as `kin.speed`. Fix: the subject car's doors are observed closed (`doorsOpen := some []`) in every scene.
2. `OK`.

## Rule
- Class: `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- Applicability: `ru_subject s` ∧ some `sidewalk` region that s occupies (s1, s10). s9/s11 are residues (scope none), so nothing is written for them.
- Obligation: ¬(at_rest ∨ standing) ∨ s4 ∨ s5 ∨ s6 ∨ s7. All four exceptions are meets_duty, so each sits beside the duty.
  - s4: some traffic-aggregate user t ≠ s, either (in_path_ahead s t ∧ surface_gap(s,t) ≤ queue_standstill_gap) or (closest_approach_within s t horizon ∧ closest_approach_distance < conflict_clearance).
  - s5: `.requiredBy .halt "s"`.
  - s6: a human_direction device with role police_officer and indication stop that governs a travel region s occupies.
  - s7: a travel region c and an intersection x with halted_short_of_entrance_mark(s,c,x), where c is governed by a stop sign or by a signal showing circular_red / red_arrow(any dir) / flashing_red. Or: a railway signal/gate with lights flashing, or gate lowering or down, governs a travel region s occupies.
- `purposes := [.standingOrParking]`. No narrowings were added.

## Choices the node left open
- `rel_surface_gap` is read without a component, which gives the distance between the bodies.
- I wrote "red_arrow" as the four arrow directions, joined by "or".
- "stop, stand or park" is `at_rest ∨ standing`, so a halt with a door open still counts as a stop.

## Witnesses
These are the planned ones plus branch_3 to branch_9:
- **branch_3** (violated): a pedestrian is in the path ahead but beyond the queue gap.
- **branch_4**: a cyclist approaches head-on (closest-approach limb).
- **branch_5**: a flagger's stop, through a member rule in `setMembers` (s5).
- **branch_6**: a stop sign at the stop line.
- **branch_7**: a circular red signal.
- **branch_8**: railway lights flashing.
- **branch_9**: railway gate down.

`requiredBy` ranges over the one witness member rule: a flagger's stop requires a halt.

## Why I finished
The gate returned OK. One doubt is recorded in node_report.json.
