# NRS_484B_267_1a — task result

**Final verdict: OK** (6 witnesses, 13 names, composes nothing)

## Gate runs
1. `OK` — first run, after writing the rule and the six witnesses. Nothing changed afterwards.

(One shell call before it was refused by the hook because it was not the exact gate command; it did not run the gate.)

## How the node is written
- **p5 (class of s):** `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- **p2:** `existsUser e`, `e ≠ s`, with either `ru_aggregate e "DEF-NRS-484A-020::authorized_emergency_vehicle"`, or `ru_official_vehicle e` ∧ `ru_official_vehicle_kind e regulatory_agency`.
- **p3/p4 (definition borrowing, no call):** `sig_warning_lamp e red flashing front`.
- **p1 (operationalization):** `prim_closest_approach_within e s [p.siren_warning_horizon]` ∧ `prim_closest_approach_distance e s [p.siren_warning_horizon] ≤ p.siren_warning_clearance`.
- **p6 (lifts_duty, negated in the applicability):** `existsDevice human_direction d` with role `police_officer`, indication `proceed` or `turn(left|right|straight|u_turn)`, and `existsRegion travel_region r` with `dev_governs d r` ∧ `rel_occupies s r`. The device is tied to s through the region.
- **p7 (obligation):** `forallUser e`, (trigger of p1–p3 for e) → (`drv_motion_at_rest s [p.halt_speed_tolerance]` ∨ ¬(s and e approach within `p.conflict_horizon` to a closest distance ≤ `p.conflict_clearance`)).

## Choices the node left open
- I didn't make any reading choice beyond the record, so `narrowings` is empty.
- "turn(dir)" is written as one disjunct per `ArrowDir` spelling, because the language can't express "any direction" for that enumeration.
- The obligation repeats the applicability's full selection of e (class, lamp, immediate approach), so that "each such e" refers to the same road users.

## Witnesses
There are three observations 0.5 s apart. The ambulance (or regulatory-agency vehicle) travels west at 15 m/s along y = 0. s travels north at 6 m/s along x = 10, and the two centres meet about 2 s after the first observation. In `permit`, s stands at (10, 2), 2 m from the ambulance's path. In `branch_1`, a police officer governs s's lane (region 100) and indicates proceed. `blind` is the forbid trace with `sig.warning_lamp` masked through `Build.masked` and the manifest.

## Why I finished
The gate returned `OK` and I had no doubts about the node's mapping, so I didn't write a `node_report.json`.
