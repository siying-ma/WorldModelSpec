# LVMC_11_30_020_o2 — task result

**Final verdict: OK** (11 witnesses, 15 names, composes nothing).

## Gate runs
1. `OK` — first run, on the rule and witnesses as written below. (One earlier shell call that was not the gate command was refused by the hook and never ran.)

## The rule
- Class of `s`: `ru_aggregate s "DEF-NRS-484A-165::pedestrian"`.
- Applicability: there is a roadway `r` (quantifier kind `roadway`) such that `s` enters `r` (`drv_position_enters_region`), or `s` occupies `r` (`rel_occupies`) while leaving some safety zone `z` (`drv_position_leaves_region`, kind `safety_zone`). On top of that, no crosswalk and no intersection that `s` occupies has `drv_control_stop_go_signal_operating`.
- Obligation: for every roadway `r` picked out by the same selection, written out again in full, there is no road user `v` that is not `s`, belongs to `DEF-NRS-484A-320::vehicle` and occupies `r` such that all of the following hold:
  - `s` was not at rest (`drv_motion_at_rest` with `p.halt_speed_tolerance`) at any observation in the `p.pedestrian_sudden_departure_window` time window behind (`onceWithin`);
  - `prim_closest_approach_within v s` holds with the horizon;
  - `prim_closest_approach_distance v s` is below the clearance;
  - `speed·p.perception_reaction_time + speed²/(decel + decel)` is greater than `rel_surface_gap v s` (read as the distance).

## Choices the node left open
- "twice the deceleration" is written as `decel + decel`. This keeps literals out of the rule, and the divisor reads no measured atom.
- `rel_surface_gap` is read without a component (the distance), as the operationalization says "the surface gap".
- The `prim_closest_approach_*` arguments are ordered (v, s). The result is symmetric.
- I declared no narrowings: the formulas follow the record's applicability and obligation word for word, and the record's own narrowings (u1 observable reading, u6 reading) cover the rest.

## Witnesses
These are the planned forbid, permit, idle, blind (masks `kin.speed`) and branch_1 to branch_3. I added these so that leaves the planned scenes never reach are tested:
- `branch_4` (violated): `s` leaves a safety zone that lies inside the roadway.
- `branch_5` (not_applicable): a signal is in operation at an intersection `s` steps into.
- `branch_6` (compliant): the centres come into conflict but the vehicle can stop within its gap.
- `branch_7` (compliant): the centres approach within the horizon but stay above the clearance.

## Why I finished
The gate returned OK. I have no open doubts about how the record maps the spans, so I wrote no `node_report.json`.
