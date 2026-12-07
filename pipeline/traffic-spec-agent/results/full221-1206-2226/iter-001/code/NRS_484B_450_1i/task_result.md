# NRS_484B_450_1i — task result

**Final verdict: OK** (16 witnesses, 25 names, composes nothing; the gate added a note: "3 witness(es) not decided with the run's library as the rule-set members", reported but not judged).

## Gate runs
1. `UNUSED_CLAIM ru_subject`: the node claims `ru.subject` for s1, and my first version did not use it. I added `ru_subject s` to the class of `s`, joined by `and` with `ru_aggregate s DEF-NRS-484A-320::vehicle`.
2. `OK`.

## How the rule is written
- **Class (s1, s3):** `ru_subject s ∧ ru_aggregate s DEF-NRS-484A-320::vehicle`.
- **Applicability (p1):** there is some `railway_track` region r with `st_railway_track_kind r railroad` and `st_region_geometry_distance s r ≤ Units.feet 50`.
- **Duty (s2):** `¬drv_motion_at_rest s ∧ ¬drv_motion_standing s`, both with p.halt_speed_tolerance.
- **Exceptions:** all four are `meets_duty`, so they sit beside the duty, joined by `or`:
  - **s4:** some road user t, not s, of the `DEF-NRS-484A-285::traffic` aggregate, where either
    - t is in s's path ahead and `rel_surface_gap s t ≤ p.queue_standstill_gap`, or
    - `prim_closest_approach_within s t` and `prim_closest_approach_distance s t < p.conflict_clearance`, both with p.conflict_horizon.
  - **s5:** `requiredBy halt s`.
  - **s6:** a `human_direction` device with role `police_officer` and indication `stop` governs a travel region s occupies.
  - **s7:** either
    - a travel region c that s occupies, with an intersection x where `drv_position_halted_short_of_entrance_mark s c x` holds, and c governed by a stop sign or by a signal head showing circular_red, red_arrow (any of the 4 directions) or flashing_red; or
    - a railway signal or gate with lights flashing, or gate lowering or down, that governs a travel region s occupies.
- **`purposes := [.standingOrParking]`:** set from the node's `purposes`; the skeleton did not have it.
- **Narrowings:** none. I made no choice beyond the record.

## Witnesses
- **Planned:** forbid, permit, idle, blind (masks `st.region_geometry`), the two purpose witnesses, and branch_1, branch_2 and branch_3, as the narratives describe them.
- **Added so every leaf is exercised:**
  - branch_4: conflict by closest approach, a vehicle closing from behind.
  - branch_5: crossing lights flashing, gate up.
  - branch_6: crossing lights dark, gate down.
  - branch_7: a police officer directing stop.
  - branch_8: halted at the stop line under a stop sign.
  - branch_9: halted at the stop line under a red signal head.
  - branch_10: `requiredBy`, with an emergency vehicle sounding its siren.
- **`setMembers`:** every witness carries one small member rule, "a vehicle halts where an emergency vehicle sounding its siren is within 300 m", with a `requires halt` case. Without it `requiredBy` would be unknown in every witness.

## Why I finished
The gate returned OK, and I have no open doubt about the record's reading.
