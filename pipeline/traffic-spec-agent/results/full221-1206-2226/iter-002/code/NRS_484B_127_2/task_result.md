# NRS_484B_127_2 — task result

**Final verdict: OK** (7 witnesses, 10 names, composes nothing).

## Gate runs
1. Skeleton files unchanged (not counted): `UNUSED_CLAIM` for every claimed name, as expected.
2. After writing the rule and all seven witnesses: **OK**.

## How the rule is written
- Class of `s` (s2): `ru_aggregate` DEF-NRS-484A-305::truck ∨ DEF-NRS-484A-050::combination_of_vehicles.
- Applicability:
  - s3: `kin_extent(s, "width") ≥ Units.inches 80`, the full width.
  - s4 and s5: there is some road user `b` with `¬ same s b`, b is a truck or a combination, `kin_extent(b, "width") ≥ 80 in`, `drv_interaction_follows(s, b)` (with p.following_heading_tolerance), and `holdsFor .time p.space_opening_time "s"` of that same follows.
  - s5 also requires `s` to be moving: `drv_motion_at_rest(s)` (with p.halt_speed_tolerance) is false.
  - s7 (lifts_duty), negated: there is some `v` with `¬ same s v`, v is a vehicle or a combination (DEF-NRS-484A-320::vehicle ∨ DEF-NRS-484A-050::combination_of_vehicles), and `within .time p.overtaking_approach_time "s"` of `drv_interaction_passes_alongside(s, v)` (with the heading and halt tolerances).
  - s8 (lifts_duty), negated: `s` is moving and there is a region of kind `lane` with `rel_occupies s l` whose `st_lane_adjacency(l, "count") ≥ 2`.
- Obligation (s6): for every `b` that meets the same selection as in s4/s5, `rel_surface_gap(s, b, "longitudinal") ≥ Units.feet 500`.

## Choices left open
- **The literal "two" (s8):** Units has no count constructor, so it is written as `.lit (Q.ofInt 2) .count`. The gate accepted it with no BARE_LITERAL.
- **The window ahead (s7):** the window of `within` is measured in time on the subject, as the record's applicability states.
- **Narrowings:** none of my own. The two the record declares (agency on s2, and s6's purpose clause read through the 500 ft figure) are not repeated.

## Witnesses
All seven witnesses are on a straight eastbound carriageway, sampled once a second; each sets `window` to start at 10 s.
- **forbid:** gap of 46 m (about 151 ft).
- **permit:** gap of 186 m (about 610 ft).
- **idle:** a divided highway with lanes whose count is 2.
- **blind:** the forbid trace with the three masked atoms absent.
- **branch_1:** the subject truck alone.
- **branch_2:** the subject follows for 10 s at a 36 m gap, then moves into the other lane at 30 m/s and is abreast of the truck at 14–16 s. That is within the 15 s window ahead, so s7 lifts the duty at the one instant where the follow condition held.
- **branch_3:** a passenger car carrying the `motor_vehicle` class. In the run's reading that class is *unresolved* for DEF-NRS-484A-050::combination_of_vehicles, so the car's aggregate membership is unknown. The car is therefore 1.8 m wide (under 80 in), which decides the selection false. The scene stays truthful to its narrative.

## Why I finished
The gate returned OK on the first counted run. I have no doubt left about how the record maps its spans, so I wrote no `node_report.json`.
