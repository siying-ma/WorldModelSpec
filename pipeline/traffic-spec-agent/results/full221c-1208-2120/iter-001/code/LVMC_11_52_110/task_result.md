# LVMC_11_52_110 — task result

**Final verdict: OK** (gate run 1 of 6: `OK — 9 witnesses, 13 names, composes nothing`).

## Gate runs
1. OK — first write of the rule and the witnesses; nothing changed after it.

## Rule
- Class: `ru_aggregate s "DEF-NRS-484A-130::motor_vehicle"`.
- Applicability: `drv_motion_standing s [p.halt_speed_tolerance]` ∧ `ru_occupant_count s = 0` ∧ `asm.within_city_limits`.
- Obligation: `¬kin_engine_running s` ∧ `kin_parking_brake s` ∧ (`|st_grade s| > p.grade_resolution` →
  ∃ road_edge e lying on (`st_on_way`) a highway h with `rel_occupies s h`, nearest among all such edges
  (`st_region_geometry_distance`), with (`prim_region_lateral_offset s e > 0` ∧ steer > p.steer_angle_resolution)
  ∨ (offset < 0 ∧ steer < −p.steer_angle_resolution)).

## Choices the node left open
- **Steer sign convention**: the surface gives `kin.steer_angle` in degrees with no sign. I read it as left
  positive, the convention the lateral offset uses, so "turned to the curb" means the two signs agree.
  Recorded as a doubt in `node_report.json`.
- **"Nearer" edge**: measured by `st_region_geometry_distance` (the distance from the outline that st.region_geometry
  gives). Ties between equally near edges on opposite sides would let either one satisfy the duty.
- No narrowings declared.

## Witnesses
These are the planned forbid/permit/idle/blind/branch_1, plus:
- branch_2 (compliant): wheels turned right, toward the right curb.
- branch_3 (compliant): left curb, wheels turned left.
- branch_4 (violated): wheels turned away from the curb.
- branch_5 (violated): parking brake not set.

## Why I finished
The gate returned OK on the first run.
