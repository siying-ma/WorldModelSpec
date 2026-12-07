# NRS_484B_287_1d — task result

## Final verdict: OK

## Gate runs
1. Skeleton files, not counted: CHECK_FAIL (no formula reads NRS_484B_290_o1 as an exception). That was expected, since the formulas were still `.tt`.
2. After writing the rule and 12 witnesses: **OK**. The 12 witnesses are the 10 planned ones plus `branch_3` and `branch_4`. The no_effect checks of NRS_484B_290_o2 and NRS_484B_290_o3 passed on their paired witnesses.

## The rule
- Class (r2): `ru_aggregate s "DEF-NRS-484A-165::pedestrian"`.
- Applicability: s occupies some intersection, **and** `¬ ∃ user v, ruleApplies NRS_484B_290_o1 {p ↦ s, s ↦ v}` (r1, an exception).
- Obligation:
  - Part 1, the r4 exception (meets_duty), sits beside the duty as an `.or`: s occupies some crosswalk `w` and `st_crosswalk_marked w` holds.
  - Part 2, the duty (r3): for every intersection x that s occupies (this repeats the applicability's whole selection), one of these holds:
    - `drv_motion_at_rest s [p.halt_speed_tolerance]`; or
    - some lane c with `st_lane_enters c x` has s either:
      - moving along c: `drv_motion_moves_along_carrier s c [p.halt_speed_tolerance, p.pedestrian_along_way_tolerance]`; or
      - moving across c: `drv_motion_moves_across_carrier s c [p.halt_speed_tolerance, p.crossing_route_angle_tolerance]`.

## Choices the node left open
- The along and across concepts each take a `speed_tolerance` formal. I filled it with `p.halt_speed_tolerance`. That is the only speed parameter the node names, and it is the same speed resolution the at-rest leaf uses. I did not declare this as a narrowing because it fills a concept's formal and does not narrow a span.
- The driver binder `s` of NRS_484B_290_o1 has no variable in this rule, so I bound it with `existsUser "v"`, following the record's map.

## Witnesses
- **Layout:** a right-angle junction with four approach lanes, each recording that it enters the intersection, plus a highway region and a sidewalk.
- **Diagonal course:** (3/5, 4/5). Its cosines to the lane axes are 0.6 and 0.8. That stays clear of the bounds 0.87 (along) and 0.26 (across).
- **Extra witnesses:** together they exercise each motion leaf on its own.
  - `branch_3`: an askew course, along the north–south lanes only.
  - `branch_4`: an oblique junction where the pedestrian is across the northbound lane only.
- **Vehicle scenes:** these are `branch_2` and the no_effect targets. They are sampled every 0.2 s, with the vehicle's body within about 0.2–0.8 m of the blind pedestrian.

## Doubt recorded (node_report.json)
r4: as the record maps it, the pedestrian occupying **any** marked crosswalk meets the duty. The crosswalk does not have to be laid out diagonally.

## Why I finished
The gate returned OK, and the rule writes every element and composition as the node maps it.
