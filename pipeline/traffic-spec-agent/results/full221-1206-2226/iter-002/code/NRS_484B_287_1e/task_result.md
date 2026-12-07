# NRS_484B_287_1e — task result

**Final verdict: OK** (gate run 1 of 6).

## Gate runs
1. `OK` — 17 witnesses; composes NRS_484B_290_o1; the no_effect entries for NRS_484B_290_o2 and o3 checked on their witness pairs. Nothing changed after it.

## How the rule is written
- **r3 (subject):** `ru_aggregate s "DEF-NRS-484A-165::pedestrian"`.
- **r2 (trigger):** `selection x w` has four parts:
  - s occupies an intersection x and a crosswalk w;
  - w is marked (`st_crosswalk_marked`);
  - s is not at rest (`drv_motion_at_rest`, p.halt_speed_tolerance);
  - for every lane c with `st_lane_enters c x`, s moves neither along c (`drv_motion_moves_along_carrier`, p.pedestrian_along_way_tolerance) nor across it (`drv_motion_moves_across_carrier`, p.crossing_route_angle_tolerance).
  
  The applicability is `∃ intersection x, ∃ crosswalk w, selection x w`.
- **r1 (exception):** `¬ ∃ v, ruleApplies NRS_484B_290_o1 [(p,s),(s,v)]` is added to the applicability.
- **r4 (obligation):** for every intersection x and crosswalk w, the obligation restates the whole selection (rule 3c). Where s enters w at this observation (`drv_position_enters_region`):
  - every pedestrian signal head with `dev_governs_crossing d w` must show `walk`;
  - every traffic signal head with `dev_governs_crossing e w` must show `circular_green`.
  
  Where s does not enter w, or no head directs crossing on w, the duty is met.

## Choices the node left open
- **Speed formal of the two motion concepts:** the record names only their angle tolerances. I filled their `speed_tolerance` with p.halt_speed_tolerance, the node's only speed parameter, so that "moving" means the same thing as in `at_rest`. This is recorded as a doubt in `node_report.json`.
- **No narrowings declared.** The record's own narrowings, its observable reading of "authorized" and its reading of the obligation at the moment of entry, are written as it states them.

## Witnesses
The 10 planned witnesses, plus:
- `branch_3`: a traffic head shows red → violated.
- `branch_4`: walk + green → compliant.
- `branch_5`: the pedestrian moves along the north–south lanes → n/a.
- `branch_6`: the pedestrian stands at rest in the crosswalk → n/a.
- `branch_7`: a mid-block marked crosswalk outside the intersection → n/a.
- `branch_8`: the diagonal crosswalk is unmarked → n/a.
- `branch_9`: diagonal walk through the intersection outside any crosswalk → n/a.

Two leaves are exercised through the planned witnesses' geometry:
- **`dev_governs_crossing` = false:** in `branch_1` the heads record that they direct no crosswalk.
- **`st_lane_enters` = false:** a slip lane that enters no intersection lies along the walker's course.

The vehicle scenes (`branch_2`, `no_effect_1_target`, `no_effect_2_target`) set no measured relations: Core computes the surface gap from the footprints. The gap is about 0.31 m beside the walker, or 0.5 m behind it.

## Why I finished
The gate returned `OK` on the first run, and every planned witness passes with its planned verdict.
