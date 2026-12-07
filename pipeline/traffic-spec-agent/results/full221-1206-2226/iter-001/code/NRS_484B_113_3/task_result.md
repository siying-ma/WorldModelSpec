# NRS_484B_113_3 — task result

**Final verdict: OK** (6 witnesses, 7 names, composes nothing).

## Gate runs
1. `OK` — first run, on the rule and witnesses as written below. No changes after it.

## Rule as written
- Class of `s`: `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- Applicability (s3): `drv_motion_reversing s` with `p.halt_speed_tolerance`.
- Obligation (s4/s5): for every road user `t` other than `s` (`.not (.same s t)`):
  - (a) where `t` is traffic, occupies some region of kind `highway`, is not `drv_motion_at_rest`
    (`p.halt_speed_tolerance`) and is not a pedestrian, there is no conflict: not
    (`prim_closest_approach_within s t p.conflict_horizon` and
    `prim_closest_approach_distance s t p.conflict_horizon < p.conflict_clearance`);
  - (b) where `t` is a pedestrian, the same conflict test with `p.pedestrian_yield_horizon` and
    `p.pedestrian_yield_clearance` must fail.
- `t` is anchored to `s` because the closest-approach primitives read both; `h` is anchored by
  `rel_occupies t h`.

## Choices the node left open
None of substance. I declared no narrowings of my own: the record's applicability and obligation
fixed every formula. The only form I chose was how to handle the undefined distance. It sits in a
conjunction with `prim_closest_approach_within`, so it is decided false wherever the centres do not
approach within the horizon.

## Witnesses
Each scene has a highway rectangle (id 10) with a roadway (id 11) on it. Instants are 0.5 s apart,
or 0.1 s apart in `branch_2`, and the bodies never overlap at any instant.
- **forbid** (violated): the car points north and backs south at 2 m/s while a car approaches
  eastward at 5 m/s. Their centres would meet, so the closest distance is 0 m, within 3 s.
- **permit** (compliant): the car backs alone on the roadway.
- **idle** (not applicable): the same geometry as `forbid`, but the subject points the way it moves,
  so it is driving forward rather than backing.
- **blind** (unknown): the `forbid` geometry with `kin.heading` masked.
- **branch_1** (violated): the car backs at 1 m/s while a pedestrian walks across behind it at
  1.5 m/s. Their centres meet within 3 s.
- **branch_2** (compliant): the car backs at 2 m/s toward a parked car (speed 0). The closest
  approach would be 0 m at 2.75 s, but the parked car is at rest, so it is not moving traffic.

## Why I finished
The gate returned `OK` on the first run, and I had no unresolved doubt about the mapping, so I wrote
no `node_report.json`.
