# NRS_484B_280_1c — task result

**Final verdict: OK** (gate run 1 of 6).

## Gate runs
1. `OK` — 11 witnesses, 18 names, composes nothing. Nothing changed after it.

## How the rule is written
- Class of `s`: `ru_aggregate s "DEF-NRS-484A-130::motor_vehicle"`.
- Applicability: some road user `p`, not `s`, of `DEF-NRS-484A-165::pedestrian`, `rel_visible s p`, and
  at one of these places:
  - e7: within `p.pedestrian_vicinity_reach` (`st_region_geometry_distance`) of a `highway` region;
  - e8: the same for a `transit_stop`;
  - e9: some road user `b` of the bus aggregate, or of the vehicle aggregate with `ru_transit_bus`, with
    `sig_door_open b` (either side) and `rel_surface_gap p b ≤ p.boarding_reach` (the distance read);
  - e11: some `zone_sign` device of kind `school`/`school_crossing` that `dev_governs` a `travel_region`
    within the reach;
  - e13: the same for a `crosswalk`.
- Obligation: for every `p` selected the same way (the whole selection is written again):
  `not rel_contact s p`, and where `prim_closest_approach_within s p H` and
  `prim_closest_approach_distance s p H < clearance`, then `drv_motion_at_rest s (p.halt_speed_tolerance)`
  or `kin_accel_longitudinal s ≤ −p.conflict_response_deceleration`.

## Choices the node left open
- There were no narrowings of my own. The places are joined by `or`, as the words join them.
- `sig_door_open` is read without a side, because the record says "a door open".
- `rel_surface_gap` is read as a distance, with no component.
- The zone sign's `end` attribute and its conditions are not read, because the record reads neither.

## Witnesses
- The four planned witnesses: forbid, permit, idle, blind.
- `branch_1`–`branch_5`: each place limb in turn (highway, transit stop, bus boarding, RTC transit
  vehicle boarding, school zone lane), with the car not responding. Expected verdict: violated.
- `branch_6`: the car is at rest during a conflict, so the at-rest leaf is exercised. Expected verdict: compliant.
- `branch_7`: there is contact with no conflict, so the contact leaf is exercised. Expected verdict: violated.

## Why I finished
The gate returned `OK` on the first run. One doubt is recorded in `node_report.json`: the e11 zone sign
read without its end attribute.
