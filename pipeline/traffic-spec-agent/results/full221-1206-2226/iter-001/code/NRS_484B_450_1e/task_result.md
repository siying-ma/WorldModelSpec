# NRS_484B_450_1e — task result

**Final verdict: OK** (gate run 1 of 6).

## Gate runs
1. `OK` — 14 witnesses, 23 names, composes nothing. Gate note: "reported, not judged: 3 witness(es) not decided with the run's library as the rule-set members".

## How the rule is written
- Class: `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- Applicability: `ru_subject s` ∧ some `crosswalk` region (marked or unmarked) that s occupies (`rel_occupies`).
- Obligation: (¬ at_rest ∧ ¬ standing, both with `p.halt_speed_tolerance`), joined by `or` with the four meets_duty exceptions:
  - s4: some road user t, not s, in the traffic aggregate, either in s's path ahead (`drv_interaction_in_path_ahead`) with `rel_surface_gap` (the distance, no component) ≤ `p.queue_standstill_gap`, or `prim_closest_approach_within` (`p.conflict_horizon`) with `prim_closest_approach_distance` < `p.conflict_clearance`.
  - s5: `requiredBy .halt "s"`.
  - s6: a `human_direction` device with role `police_officer` and indication `stop` that governs a travel region s occupies.
  - s7: s halted short of the entrance mark (`drv_position_halted_short_of_entrance_mark s c x`, with tolerance params) of a travel region c it occupies into an intersection x, while a stop sign or a signal head showing circular_red / red_arrow(any direction) / flashing_red governs c; or a railway signal or gate (lights flashing, or gate lowering or down) that governs a travel region s occupies.
- Purpose: `standingOrParking`. I declared no narrowings, because none of my choices went beyond the record.

## Choices left open
- "at most" is written as `le` and "below" as `lt`, as the obligation text words them.
- `rel_surface_gap` is read as the distance with no component, per the record's "surface gap between their bodies".
- Witness library for `requiredBy`: there is one small member rule (`WITNESS_flagger_halt`). When a flagger's stop direction governs a travel region the vehicle occupies, that rule requires a halt. Every witness carries it, so `requiredBy` is decided (false) in the scenes that have no flagger.
- Extra branches I added so that every leaf is exercised: branch_3 (closest approach from behind), branch_4 (requiredBy via the flagger), branch_5 (stop sign, halted at the stop line with the body reaching back onto a crosswalk), branch_6 (circular red signal), branch_7 (railway lights flashing, gate up), branch_8 (railway gate down, lights dark).

## Why I finished
The gate returned OK on the first run. I wrote one doubt about s5 to `node_report.json`. The gate reported that 3 witnesses are not decided when the run's own library is the rule-set membership. Those witnesses are probably ones where `requiredBy` reads unknown over the run's library. That is the rule-set operator working as designed, but against real data the verdict on a halt on a crosswalk can stay unknown until the library declares its halt cases.
