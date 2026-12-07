# NRS_484B_287_1a — task result

**Final verdict: OK** (15 witnesses; composes NRS_484B_290_o1; no_effect entries for NRS_484B_290_o2 and NRS_484B_290_o3 checked on their witnesses).

## Gate runs
0. Two runs I started by mistake before editing anything (both on the untouched skeletons, so the harness did not count them): CHECK_FAIL, because the skeleton does not read the exception yet.
1. VACUOUS: applicability leaf `rel_occupies(s, l)` inside the "moves along no lane it occupies" clause. No witness had a lane whose axis matched the pedestrian's motion without the pedestrian being on it. I added `branch_3` (violated): a northbound side-street lane the pedestrian is not on, while the pedestrian walks north across the eastbound lane. I also added `branch_4` (not_applicable): the pedestrian walks east along the lane it occupies, so it is not crossing.
2. OK.

## How the rule is written
- Class: `ru_aggregate(s, "DEF-NRS-484A-165::pedestrian")`.
- Applicability, which requires all of:
  - r3: s occupies some region r of kind roadway, and r lies on (`st_on_way`) some region h of kind highway.
  - r4: s occupies no crosswalk (marked or not).
  - r3 "crossing": for every lane s occupies, `drv_motion_moves_along_carrier(s, l)` is false. Its parameters are halt_speed_tolerance and pedestrian_along_way_tolerance.
  - r1: `not (existsUser v (ruleApplies NRS_484B_290_o1 {p ↦ s, s ↦ v}))`.
- Obligation:
  - Either `drv_motion_at_rest(s)`, or for every roadway r and highway h where s occupies r and r is on h, no vehicle v on h is in conflict with s.
  - A vehicle v is one where `ru_aggregate(v, DEF-NRS-484A-320::vehicle)` holds and v occupies h.
  - Conflict means `prim_closest_approach_within(s, v; horizon)` holds and `prim_closest_approach_distance(s, v; horizon)` is less than the clearance.
- Case `conflict_with_vehicle_on_highway` (requires halt):
  - `when` is the same selection with some vehicle in conflict.
  - `shown` is `drv_motion_at_rest(s)`.

## Choices the node left open
- When the obligation re-binds the highway h, I repeated the selection's roadway/on_way/occupies relations. I did not repeat "outside every crosswalk", because that is a condition on s's footprint, not on the roadway, and the applicability already requires it. I recorded this as a doubt in `node_report.json`.
- No narrowings were declared.

## Witness geometry
- A highway with a two-lane roadway on it.
- The pedestrian starts at (50, -3) in the eastbound lane: at rest, walking north at 1.5 m/s, or walking north at 0.3 m/s.
- The vehicle drives east at 10 m/s from x = 30.
- Three instants, 0.5 s apart.
- At the closest approach the centres are between about 1 m and 2 m apart, against a 3 m clearance and a 3 s horizon.

## Why I finished
The gate returned OK.
