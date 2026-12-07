# LVMC_11_30_050 — task result

**Final verdict: OK** (6 witnesses, 8 names, composes nothing)

## Gate runs
1. `OK`. This was the first and only gate run, so nothing was changed afterwards.

(Before the gate run I made one Bash call that was not the gate command. The hook refused it and it did nothing.)

## Rule as written
- Class (c1): `ru_aggregate s "DEF-NRS-484A-165::pedestrian"`.
- Applicability (c2 crossing + c3 lifts_duty):
  - s occupies some roadway;
  - s occupies no crosswalk;
  - s is not `drv_motion_at_rest` (p.halt_speed_tolerance);
  - s occupies some lane `l` along which `drv_motion_moves_along_carrier` (p.halt_speed_tolerance, p.pedestrian_along_way_tolerance) is false.
- Obligation (c2 route): for every lane `l` s occupies, `drv_motion_moves_across_carrier s l` (p.halt_speed_tolerance, p.crossing_route_angle_tolerance).
- The crosswalk exception is about where the pedestrian is, not about the selected lane, so it appears only in the applicability (rule 3c). The obligation's lane selection ("every lane s occupies") is the one the record states.

## Choices left open
- None beyond the record's own narrowing (the route is the direction of motion, and the curb axis is the lanes' designated direction). I added no narrowings.

## Witnesses
- **Layout:** a roadway with two lanes (eastbound and westbound) and a sidewalk. The pedestrian walks at 1 m/s for three 1 s observations.
- **forbid:** walks on a diagonal, |cos| 0.8 to the lane axis (between 0.26 and 0.87).
- **permit:** walks north, at right angles to the lane.
- **idle:** walks on the sidewalk, clear of the roadway.
- **blind:** same as forbid, with `kin.velocity` masked.
- **branch_1:** the forbid diagonal, but inside a marked crosswalk.
- **branch_2:** walks east, along the lane axis.

## Why I finished
The gate returned OK on the first run, and no doubt about the node's mapping is left open.
