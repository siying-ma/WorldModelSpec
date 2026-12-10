# LVMC_11_52_130_A11 — task result

**Final verdict: OK** (gate run 1 of 6).

## Gate runs
1. `OK` — 14 witnesses, 24 names, composes nothing. The gate noted: "reported, not judged: 1 witness(es) not decided with the run's library as the rule-set members". This is most likely `branch_4`, the `requiredBy` witness, whose stand-in member rule (a lane control signal's red X) may have no counterpart in the run's current library. Nothing changed after this run.

## How the rule is written
- **Class (s3):** `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- **Applicability (s1, s9):** `ru_subject s` and some `intersection` region `i` where `st_region_geometry_distance s i ≤ Units.feet 15`.
- **Obligation:** `¬ drv_motion_at_rest(s, p.halt_speed_tolerance)`, or-ed with each `meets_duty` exception:
  - **s4:** some traffic-aggregate user `t ≠ s` where either
    - `prim_closest_approach_within(s,t,p.conflict_horizon)` holds and `prim_closest_approach_distance < p.conflict_clearance`, or
    - `drv_interaction_in_path_ahead(s,t)` holds and `rel_surface_gap(s,t) ≤ p.queue_standstill_gap` (the gap read as a distance, with two arguments).
  - **s5:** `requiredBy .halt "s"`.
  - **s6:** some travel region `c` that s occupies, and a `human_direction` device that governs `c` with role `police_officer` and indication `stop`.
  - **s7:** some travel region `c` that s occupies, where either
    - a stop sign, or a signal showing `circular_red`, `red_arrow(left|right|straight|u_turn)` or `flashing_red`, governs `c`, and s is within `p.stop_point_tolerance` of a stop line or crosswalk with `st_entrance_of(·, c)`, or
    - a railway signal or gate that governs `c` has lights `flashing` or gate `lowering` or `down`.
- `purposes := [.standingOrParking]`.

## Choices left open
- **"a red_arrow"** is written as the four arrow-direction spellings or-ed together. This is any direction, as the record states, so it is not a narrowing.
- **No narrowings were declared.** Every span is written as the record maps it.

## Witnesses
The record's planned scenarios are `forbid`, `permit`, `idle`, `blind`, `branch_1`, `branch_2` and the two purpose controls. I added `branch_3`…`branch_8` so that every exception leaf decides a witness:
- `branch_3`: a closest approach from behind.
- `branch_4`: `requiredBy`, using the stand-in member rule (red X).
- `branch_5`: a police officer signalling stop.
- `branch_6`: a stop sign with a crosswalk as the entrance mark.
- `branch_7`: railway lights flashing.
- `branch_8`: a railway gate down.

Every witness carries `setMembers := [memberRedX]`, so `requiredBy` is decided without reading the library.

## Why I finished
The gate returned `OK` on the first run. No defect in the node was found.
