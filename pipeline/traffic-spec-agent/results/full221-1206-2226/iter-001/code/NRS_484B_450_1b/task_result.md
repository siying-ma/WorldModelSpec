# NRS_484B_450_1b — task result

**Final verdict: OK** (21 witnesses; the gate notes "7 witness(es) not decided with the run's library as the rule-set members", reported, not judged).

## Gate runs
1. `WITNESS_FAIL` — `blind` was unknown because of `absent_atom:sig_door_open` (read by `drv.motion.standing`), not because of the masked `kin.speed`. Fix: the subject's doors are now observed closed (`doorsOpen := some []`) in every scene.
2. `OK`.

## How the rule is written
- Class: `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- Applicability: `ru_subject s` (s1), and some `driveway_or_alley_entrance` d of kind driveway, private_road or property (alley left out, as the record says). Either s's footprint overlaps d, or s occupies a `travel_region` c with `prim_region_gap_along s d c = 0` and `st_region_geometry_distance s d ≤ p.curbside_frontage_reach`.
- Obligation: `¬(at_rest ∨ standing)` (s2, both with `p.halt_speed_tolerance`), or one of the meets_duty exceptions:
  - s4: some other road user t in the traffic aggregate, either in s's path ahead (`drv_interaction_in_path_ahead`) with surface gap ≤ `p.queue_standstill_gap`, or approaching s (`prim_closest_approach_within`, `p.conflict_horizon`) to a closest-approach distance < `p.conflict_clearance`.
  - s5: `requiredBy .halt "s"`.
  - s6: a police officer's stop direction governing a travel region s occupies.
  - s7: `drv_position_halted_short_of_entrance_mark` on a carrier into an intersection that a stop sign governs, or that a signal governs while showing circular_red, flashing_red or red_arrow (in any of the four directions). Or a railway signal or gate with lights flashing or gate lowering/down that governs a travel region s occupies.
- `purposes := [.standingOrParking]` (from the node's `purposes`).

## Choices the node left open
- "red_arrow" carries no direction in the record, so I wrote it as the four `ArrowDir` spellings, which covers every red arrow. That is not a narrowing.
- `rel_surface_gap` is read without a component, which gives the distance between the bodies.
- `ru_subject` goes in the applicability, not in the binder class, because the class carries the node's `class_elements` only.
- No narrowings declared.

## Witnesses
These are the planned eight plus branch_3 to branch_15. Each one works one leaf:
- **Exceptions:**
  - branch_3: closest approach.
  - branch_4: requiredBy, through a flagger member rule in `setMembers`.
  - branch_5: police officer.
  - branch_6: stop sign.
  - branch_7: railway lights flashing.
  - branch_8: gate down.
- **Applicability:**
  - branch_9: s on the entrance itself.
  - branch_10: an alley entrance (not applicable).
  - branch_11: abreast but beyond reach (not applicable).
  - branch_12: within reach but not abreast (not applicable).
- **Exception limbs that don't fire (all violated):**
  - branch_13: t beside s, not in its path.
  - branch_14: t in the path but beyond the queue gap.
  - branch_15: t approaching but passing beyond the clearance.

## Why I finished
The gate returned OK. I wrote `node_report.json` with two remaining doubts: s5 (`requiredBy`) depends on the run's library, and the s2 `standing` disjunct adds nothing beyond `at_rest`.
