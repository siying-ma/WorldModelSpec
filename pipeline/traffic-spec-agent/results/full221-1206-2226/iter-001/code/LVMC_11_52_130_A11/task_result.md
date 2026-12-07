# LVMC_11_52_130_A11 — task result

**Final verdict: OK** (gate run 2 of 6)

## Gate runs
1. `WITNESS_FAIL` — `blind`: I had built the intersection without a boundary, and the adapter refuses a structure without a boundary when occupancy is observed. Fix: `blind` now uses the same geometry as `forbid` and relies on its manifest masking `st.region_geometry`.
2. `OK` — 16 witnesses, 25 names, composes nothing. Note from the gate: "5 witness(es) not decided with the run's library as the rule-set members" (reported, not judged). This comes from the `requiredBy .halt` exception (s5). The witnesses supply their own small member rule (a flagger directing stop requires a halt), so their verdicts do not depend on the library.

## How the rule is written
- **Class (s3):** `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- **s1:** `ru_subject s` in the applicability.
- **s8:** some `intersection` region x with `st_region_geometry_distance s x ≤ Units.feet 15`.
- **s4 (lifts_duty, negated):** some user b, with `¬ same s b`, b in `DEF-NRS-484A-285::traffic`, `drv_interaction_in_path_ahead s b`, and `rel_surface_gap s b` (the distance) `≤ p.queue_standstill_gap`.
- **s5 (lifts_duty, negated):** `.requiredBy .halt "s"`.
- **s6 (lifts_duty, negated):** a police officer's stop direction (`human_direction`, role `police_officer`, indication `stop`) governing a travel region s occupies, **or** a travel region c that s occupies and that meets either condition:
  - c is governed by a stop sign, by a signal showing circular_red / red_arrow(any) / flashing_red, or by a railway signal or gate (lights flashing, or gate lowering or down), **and** s is within `p.stop_point_tolerance` of one of these: a stop line or crosswalk recorded (`st_entrance_of`) as marking c's entrance, or the intersection c enters (`st_lane_enters`);
  - c is governed by a railway signal or gate, **and** a railway crossing is within `p.stop_point_tolerance` of s.
- **Obligation (s2):** `¬(drv_motion_at_rest s ∨ drv_motion_standing s)`, both with `p.halt_speed_tolerance`.
- `purposes := [.standingOrParking]` comes from the node's purposes; the skeleton did not have the field.

## Choices the node left open
- **Where s1 goes:** I put `ru_subject` in the applicability rather than in the class, because the class elements list only the aggregate.
- **Repeated railway test:** "marks for every device, railway crossing only for railway devices" cannot be written so that each test appears only once. I wrote it as `((stop ∨ signal ∨ rail) ∧ marks) ∨ (rail ∧ crossing)`, so the railway-device test appears twice. `branch_9` and `branch_10` (railway device plus stop line, no crossing) exercise its first copy.
- **Narrowings:** I declared none. Every span is written as the record maps it.

## Witnesses
- The 8 planned scenarios.
- `branch_3`: police officer.
- `branch_4`: red signal, with the lane recorded as entering the intersection.
- `branch_5`: flashing-red signal, with a crosswalk marking the lane's entrance.
- `branch_6` / `branch_7`: railway lights flashing / gate down, at a railway crossing.
- `branch_8`: a flagger, so the member rule requires the halt (s5).
- `branch_9` / `branch_10`: railway lights / gate, at a stop line.

## Why I finished
The gate returned OK, and no doubt about the node's mapping is left open.
