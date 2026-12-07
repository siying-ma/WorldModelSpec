# NRS_484B_450_1j — task result

**Final verdict: OK** (gate run 1 of 6).

## Gate runs
1. `OK` — 16 witnesses, 28 names, composes nothing. The gate also said: "reported, not judged: 4 witness(es) not decided with the run's library as the rule-set members". That means 4 witnesses give a different or undecided verdict when `requiredBy` ranges over the run's library instead of the witness's own `setMembers`. The gate reports this and does not judge it. I made no change after this run.

## How the rule is written
- **Class of s:** `ru_subject s ∧ ru_aggregate s "DEF-NRS-484A-320::vehicle"` (spans s1 and s3).
- **Applicability:** two limbs joined by "or".
  - (p1) Some `fire_station_entrance` f is at most 20 ft from s's body (`st_region_geometry_distance`).
  - (p2+p3) All of the following hold for some entrance f and some `highway` h:
    - s occupies h, and f lies on h (`st_on_way f h`).
    - f's offset across s's heading (`prim_region_lateral_offset`) is not zero.
    - Some `road_edge` e on h has an offset of the opposite sign and a smaller magnitude. The opposite sign is written as two sign cases rather than as a product of the offsets.
    - The same f is at most 75 ft from s's body.
- **Obligation:** the duty is ¬`drv_motion_at_rest` ∧ ¬`drv_motion_standing`. The four `meets_duty` exceptions are joined to it with "or", as the record states them:
  - (s4) Some traffic member t ≠ s is either in s's path ahead with a surface gap of at most `p.queue_standstill_gap`, or it approaches s within `p.conflict_horizon` to a closest-approach distance below `p.conflict_clearance`.
  - (s5) `requiredBy .halt "s"`.
  - (s6) A `human_direction` device with role `police_officer` and indication `stop` governs a travel region that s occupies.
  - (s7) Either of these holds:
    - s is halted short of the entrance mark of its approach c into an intersection x (`drv_position_halted_short_of_entrance_mark`), and c is governed by a stop sign or by a signal head showing circular_red, red_arrow in any direction, or flashing_red.
    - A railway signal or gate whose lights are flashing, or whose gate is lowering or down, governs a travel region that s occupies.
- **Purpose:** `purposes := [.standingOrParking]`.

## Choices the node left open
- `ru.subject` (s1) has no stated place in the formulas. I put it in s's class beside the vehicle aggregate.
- `rel_surface_gap` is read without a component selector, which gives the distance between the bodies.
- **No narrowings declared:** every span is written as the record maps it.
- **Witnesses added beyond the plan:**
  - branch_5: the closest-approach limb.
  - branch_6: compliance with law, through a flagger stop that a witness member rule requires obeying.
  - branch_7 / branch_8: a stop sign / a red signal at the stop line.
  - branch_9 / branch_10: railway lights flashing / gate down with lights dark.
- **`setMembers`:** every witness carries one small rule, `W_flagger_halt`. It requires a halt where a flagger's stop direction governs the region s occupies. This keeps `requiredBy` decided (false) in every other witness.

## Observations (no change made)
- `drv.motion.standing` implies `drv.motion.at_rest`, so in the duty ¬standing adds nothing beside ¬at_rest. It is written because the record states the duty as "neither at rest nor standing", and the gate accepted it.

## Why I finished
The gate returned `OK` on the first run with the node written as the record maps it. I have no doubt left on how the spans are mapped.
