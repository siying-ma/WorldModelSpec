# NRS_484B_450_1e — task result

## Final verdict: OK

## Gate runs
1. **OK**. 15 witnesses, 22 names, no other rule composed. The gate also reported, without judging
   it: "1 witness(es) not decided with the run's library as the rule-set members". The witnesses
   bring their own `setMembers`, so this note about the run's library does not affect the verdict.

(I also made one accidental, malformed shell call, which the hook refused before it ran. It was not a gate run.)

## How the rule is written
- **Class (s4):** `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- **Applicability (s2, s11):** `ru_subject s` ∧ ∃ crosswalk `cw`. `rel_occupies s cw`.
- **Obligation (s3 + meets_duty exceptions s5–s8):** `¬ drv_motion_at_rest(s, p.halt_speed_tolerance)` ∨ conflict ∨ law ∨ police ∨ device.
  - s5: ∃ user o ≠ s of `DEF-NRS-484A-285::traffic`, with either (`drv_interaction_in_path_ahead s o` ∧ `rel_surface_gap s o` (distance) ≤ `p.queue_standstill_gap`) or (`prim_closest_approach_within s o [p.conflict_horizon]` ∧ `prim_closest_approach_distance` < `p.conflict_clearance`).
  - s6: `requiredBy .halt "s"`.
  - s7: ∃ `human_direction` device with role `police_officer` and indication `stop` that governs a `travel_region` that s occupies.
  - s8: ∃ `travel_region` c that s occupies and that is governed by a `stop_sign` or by a `traffic_signal` showing `circular_red`, `flashing_red` or `red_arrow(dir)`. Each of the four directions is spelled out. In addition, s must overlap neither an intersection that c enters nor a crosswalk marking c's entrance, and s must be within `p.stop_point_tolerance` (`st_region_geometry_distance`) of a stop line or crosswalk marking c's entrance, or of the intersection c enters.
- `purposes := [.standingOrParking]`. I declared no narrowings.

## Choices the node left open
- I read `red_arrow` as covering every arrow direction, so it is written as four spelled disjuncts.
- I read `rel.surface_gap` through its distance form (the measure with no component selector).
- For `requiredBy`, each witness carries one small member rule, `W_halt_for_siren`, whose case `halt_for_siren` requires a halt while another road user sounds a siren. It holds only in `branch_5`.

## Witnesses added beyond the plan
- `branch_3`: the closest-approach conflict limb.
- `branch_4`: police officer.
- `branch_5`: required by law.
- `branch_6`: stop sign plus stop line.
- `branch_7`: red arrow plus the crosswalk marking the entrance.
- `branch_8`: flashing red plus the intersection.
- `branch_9`: violated, because s overlaps the intersection its lane enters.

## Doubt left open (also in node_report.json)
- s8: the `st.lane_enters` contract asks that a rule ranging the carrier over `st.travel_region` include a guard: lanes first, and other kinds only where no occupied lane enters the intersection. The node does not claim `st.lane`, so that guard cannot be written and is absent. A roadway beneath an occupied lane could therefore serve as the carrier c.

## Why I finished
The gate returned OK on the first run. Every planned witness, and every branch I added, gets its expected verdict.
