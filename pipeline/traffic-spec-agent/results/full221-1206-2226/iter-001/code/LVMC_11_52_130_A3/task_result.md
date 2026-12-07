# LVMC_11_52_130_A3 — task result

**Final verdict: OK** (19 witnesses, 28 names, composes nothing; the gate also said "reported, not judged: 6 witness(es) not decided with the run's library as the rule-set members").

## Gate runs
1. **VACUOUS**: obligation leaf `ru_official_vehicle_kind s armored_car`. The obligation restates the applicability's red-curb selection in full (rule 3c). That selection includes the emergency-vehicle and armored-car exemption, but no witness engaged the rule while an exempt vehicle sat on a red restricted_parking curb. I added `branch_12` (armored car) and `branch_13` (ambulance). In each, the vehicle is at rest with its curb door open over a red restricted_parking curb, in a lane a no_parking sign governs. Both expect compliant.
2. **OK**.

## How the rule is written
- Class: `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- Applicability is the conjunction of three parts:
  - `ru_subject s`;
  - s occupies some highway;
  - (i) or (ii):
    - (i) a regulatory sign whose code is no_stopping, no_standing or no_parking governs a travel region s occupies, and its conditions hold for s (`prim_conditions_hold`);
    - (ii) s occupies a red curb zone whose kind is no_stopping, or restricted_parking where s is neither `ru_emergency_vehicle` nor (`ru_official_vehicle` with kind armored_car).
- Obligation is the duty or any of the exceptions (s4, s5, s6 are all meets_duty):
  - **Duty** is the conjunction of two implications:
    - a no_stopping sign of (i) or a red curb of (ii) implies s is not `drv_motion_at_rest`;
    - a no_standing or no_parking sign of (i) implies s is not `drv_motion_standing`.
    - Both use `p.halt_speed_tolerance`, and both selections are restated in full.
  - **s4**: some road user o other than s belongs to the traffic aggregate, and `prim_closest_approach_within s o [p.conflict_horizon]` holds with `prim_closest_approach_distance` below `p.conflict_clearance`.
  - **s5**: `requiredBy .halt "s"`.
  - **s6** has three limbs:
    - a police officer indicating stop governs a travel region s occupies;
    - a traffic signal showing circular_red, any red_arrow(dir) or flashing_red governs a travel region s occupies;
    - a stop sign governs a travel region a that s occupies, a stop line l has `st_entrance_of l a`, and `st_region_geometry_distance s l ≤ p.stop_point_tolerance`.
- `purposes := [.standingOrParking]`.

## Choices the node left open
- "a red_arrow" is written as red_arrow in each of its four directions (left, right, straight, u_turn), joined by `or`. These are values of one enumeration, so they count as one leaf.
- When a place carries both a no_stopping posting and a no_standing or no_parking posting, the two implications are conjoined. Any halt is then forbidden, which is what the record's obligation states.
- No narrowings were declared: every span is written as the node maps it.

## Witnesses
The witnesses are the planned forbid, permit, idle, blind, branch_1–5 and purpose pair. I added these:

| Witness | Scene | Expected |
|---|---|---|
| branch_6 | red signal | compliant |
| branch_7 | stop sign and stop line within tolerance | compliant |
| branch_8 | a flagger directs stop, so the set member requires a halt (s5) | compliant |
| branch_9 | no_standing sign, at rest with doors closed | violated |
| branch_10 | car on a red restricted_parking curb | violated |
| branch_11 | armored car on that curb | not_applicable |
| branch_12 | armored car, curb door open, red restricted curb under a no_parking sign | compliant |
| branch_13 | ambulance in the same scene as branch_12 | compliant |

Every witness ranges `requiredBy` over one small rule of its own, `W_FLAGGER_HALT`: a flagger directing stop for a travel region s occupies requires s to halt.

## Note on the gate's report
The gate reported, without judging it, that 6 witnesses are not decided when the run's own library stands in for the rule-set members. That is the s5 `requiredBy` operator reading the library. I recorded it as a doubt in `node_report.json`.

## Why I finished
The gate returned OK on run 2, and no defect in the node was found.
