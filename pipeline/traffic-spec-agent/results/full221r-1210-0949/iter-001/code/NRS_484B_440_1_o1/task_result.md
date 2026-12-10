# NRS_484B_440_1_o1 — task result

**Final verdict: OK** (gate run 1 of 6: "15 witnesses, 27 names, composes nothing").

## Gate runs
1. OK. This was the first run, with the rule and witnesses written as described below. Nothing changed after it.

## The rule
- **Class:** `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- **Applicability:**
  - `ru_subject s`.
  - Some highway `h` that s occupies, and some roadway `r` that s occupies with `st_on_way r h` (a2 + a8).
  - `¬asm.in_business_or_residence_district` (a3).
  - ¬(`ru_disabled s` while s occupies a roadway lying on a highway). This is a16/a17, a lifts_duty exception, so it is negated here and stays only in the applicability because it speaks of the road user.
- **Obligation:** ¬(at rest ∧ ¬(conflict ∨ officer ∨ device) ∧ shoulder at hand).
  - **At rest:** `drv_motion_at_rest s [p.halt_speed_tolerance]`.
  - **Conflict:** some road user `o`, not s and in the traffic aggregate, that either:
    - is in s's path ahead with `rel_surface_gap s o ≤ p.queue_standstill_gap`, or
    - satisfies `prim_closest_approach_within` with `prim_closest_approach_distance < p.conflict_clearance` (both over `p.conflict_horizon`).
  - **Officer:** a `human_direction` device with role `police_officer` and indication `stop` that governs a travel region s occupies.
  - **Device:** a travel region `c` that s occupies, governed by a stop sign or by a signal head showing `circular_red`, `flashing_red` or `red_arrow(left|right|straight|u_turn)`, where all of the following hold:
    - s overlaps no intersection that `c` enters (`st_lane_enters`).
    - s overlaps no crosswalk marking `c`'s entrance (`st_entrance_of`).
    - s is within `p.stop_point_tolerance` (`st_region_geometry_distance`) of a stop line or crosswalk marking `c`'s entrance, or of the intersection `c` enters.
  - **Shoulder at hand (a9):** the highway selection from the applicability is written again, and some shoulder with `st_on_way sh h` lies within `p.offroad_refuge_reach` of s's body.
- I added `purposes := [.standingOrParking]` (the node declares the purpose; the skeleton left it out).

## Choices the node left open
- **a2:** I wrote "upon any highway" as `rel_occupies s h` alongside the roadway lying on `h`. Both atoms are claimed by a2, and the record's applicability implies this.
- **a5 device exception:** the carrier `c` ranges over every travel region s occupies, as the record's obligation states. I did not add the lane-first guard that the `st.lane_enters` contract describes, because `st.lane` is not claimed. A carrier that no stop sign or red signal governs makes the conjunct false whatever its entry record says, so this guard changes no witness. This is recorded as a doubt in `node_report.json`.
- **Signal red arrows:** the record says `red_arrow`. I tested all four directions as disjuncts of one leaf.
- **Narrowings:** none declared.

## Witnesses
The planned witnesses are `forbid`, `permit`, `idle`, `blind`, `branch_1`, `branch_2` and the two purpose witnesses. I added these so every leaf of the exception disjunction is exercised:
- `branch_3`: an oncoming vehicle, where the closest approach decides it.
- `branch_4`: a police officer's stop direction.
- `branch_5`: a stop sign with a stop line.
- `branch_6`: a red signal with a stop line.
- `branch_7`: a stop sign with a crosswalk at the entrance.
- `branch_8`: a stop sign at the edge of the intersection.
- `branch_9`: as `branch_5`, but s's rear still overlaps the previous intersection and its exit crosswalk, which do not mark or receive s's lane.

## Why I finished
The gate returned OK on the first run.
