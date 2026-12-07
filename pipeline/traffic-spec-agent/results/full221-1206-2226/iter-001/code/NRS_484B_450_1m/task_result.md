# NRS_484B_450_1m — task result

**Final verdict: OK** (gate run 1 of 6)

## Gate runs
1. `OK` — 20 witnesses, 23 names, composes nothing. Note from the gate: "reported, not judged: 9 witness(es) not decided with the run's library as the rule-set members". This is informational: with the run's own library in place of `setMembers`, the `requiredBy` leaf is not decided on those witnesses. Nothing was changed after this run.

## How the rule is written
- **Class (s1, s3):** `ru_subject s ∧ ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- **Applicability (s9, s10):** some region of kind `elevated_structure` that s's footprint overlaps (`rel_occupies`). As the record says, one quantifier covers both the bridge span and the tunnel span.
- **Duty (s2):** `¬(at_rest s ∨ standing s)`, both with `p.halt_speed_tolerance`.
- **Exceptions (all `meets_duty`, OR-ed beside the duty):**
  - **s4:** some other road user o in `DEF-NRS-484A-285::traffic` that either:
    - approaches s within `p.conflict_horizon` to a closest-approach centre distance `< p.conflict_clearance`; or
    - is `in_path_ahead` of s with `rel_surface_gap` (the distance) `≤ p.queue_standstill_gap`.
  - **s5:** `.requiredBy .halt "s"`.
  - **s6:** a `human_direction` device (role `police_officer`, indication `stop`) governs a `travel_region` that s occupies.
  - **s7:** either of:
    - for some `travel_region` c and `intersection` x, `halted_short_of_entrance_mark s c x` holds and c is governed by a stop sign, or by a signal head showing `circular_red`, a `red_arrow(·)` in any of the four directions, `flashing_red` or `circular_yellow`; or
    - a railway signal or gate governs a `travel_region` s occupies, with its lights `flashing` or its gate `lowering`/`down`.
- `purposes := [.standingOrParking]` (from the record). There are no narrowings of my own.

## Choices the node left open
- **s2:** "stop, stand or park" is written as at rest OR standing. Standing implies at rest, so the disjunction states exactly what the record's obligation states (at rest), and the claimed `drv.motion.standing` is still used.
- **s7 red_arrow:** the record says "a red_arrow" with no direction, so I wrote one disjunct per direction (left, right, straight, u_turn).
- **Witnesses:**
  - The law exception (s5) ranges over a one-rule `setMembers` test rule: it requires a halt of a road user whose footprint overlaps an intersection. `branch_6` exercises it.
  - The tunnel witnesses use the same `elevated_structure` region as the bridge, because the atom does not tell the two apart.
  - Added branches beyond the plan:
    - `branch_3` / `branch_4`: an approaching car that conflicts / passes wide.
    - `branch_5`: a vehicle ahead, but too far to form a queue.
    - `branch_7` / `branch_8`: a police officer saying stop / proceed.
    - `branch_9`: a stop sign.
    - `branch_10` / `branch_11`: a signal showing red / green.
    - `branch_12` / `branch_13` / `branch_14`: a railway device with lights flashing / gate down / neither.

## Why I finished
The gate returned OK on the first run, and I found no defect in the node.
