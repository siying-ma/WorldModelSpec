# NRS_484B_450_1d — task result

**Final verdict: OK** (gate run 2 of 6).

## Gate runs
1. `WITNESS_FAIL` — `blind`: the hydrant was a point structure with no boundary, which the adapter
   cannot produce where occupancy is observed. Fix: the blind hydrant is the same bounded region as
   in `forbid`; the manifest's mask of `st.region_geometry` alone makes the distance unknown.
2. `OK` — 20 witnesses, 32 names, composes nothing. Note from the gate: "reported, not judged: 5
   witness(es) not decided with the run's library as the rule-set members" (the `requiredBy` limb
   of s5 read over the run's library instead of the witnesses' `setMembers`).

## How the rule is written
- Class of `s`: `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- Applicability: `ru_subject s` ∧ ((hydrant within 15 ft ∧ parallel parking permitted) ∨
  (hydrant within 20 ft ∧ angle parking permitted ∧ asm.local_ordinance_greater_hydrant_distance)).
  - Hydrant distance: `existsRegion fire_hydrant f`, `st_region_geometry_distance s f ≤ Units.feet 15/20`.
  - Parallel permitted: no regulatory sign of code no_parking/no_standing/no_stopping, whose
    conditions hold for `s`, governs a travel region `s` occupies; no curb zone of kind
    no_parking/no_stopping/fire_lane is occupied; angle parking not permitted.
  - Angle permitted: `s` occupies a parking space governed (`dev_governs_parking_space`) by an
    angle_parking sign whose conditions hold, or whose `angle_marking` is true.
- Obligation: (¬at_rest ∧ ¬standing, p.halt_speed_tolerance) ∨ s4 ∨ s5 ∨ s6 ∨ s7 (all `meets_duty`):
  - s4: some other traffic member `t` in `s`'s path ahead with surface gap ≤ p.queue_standstill_gap,
    or approaching within p.conflict_horizon to closest-approach distance < p.conflict_clearance.
  - s5: `requiredBy .halt "s"`.
  - s6: a police_officer human direction with indication stop governing a travel region `s` occupies.
  - s7: `drv_position_halted_short_of_entrance_mark s c x` for an occupied travel region `c` and an
    intersection `x`, with a stop sign or a signal head showing circular_red, red_arrow(left|right|
    straight|u_turn) or flashing_red governing `c`; or a railway signal/gate (lights flashing, gate
    lowering or down) governing an occupied travel region.
- `purposes := [.standingOrParking]` (the node's purpose).

## Choices the node left open
- `ru_subject s` is conjoined into the applicability (s1 element), not the class.
- "red_arrow of any direction" is written as the four `red_arrow(<dir>)` spellings.
- No narrowing declared: every span is written as the record maps it.
- Witnesses: `requiredBy` ranges over one member rule (halt where a flagger's stop direction
  governs the occupied travel region), so s5 is decided in every witness and exercised by
  `branch_10`. Added branches 5–14 to exercise each leaf: prohibiting sign (5), fire-lane curb (6),
  angle_parking sign (7), ¬angle in the 15 ft limb (8), closest approach (9), requiredBy (10), stop
  sign (11), red signal (12), railway lights (13), railway gate (14).

## Why I finished
The gate returned OK. A doubt about the s5 rule-set reading over the run's library is recorded
in `node_report.json`.
