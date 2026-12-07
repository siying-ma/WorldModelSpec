# NRS_484B_267_1c — task result

**Final verdict: OK** (gate run 1 of 6: `OK — 11 witnesses, 15 names, composes NRS_484B_267_1b_o1`).

## Gate runs
1. `OK`. This was the first run, made after writing both files; nothing changed afterwards.

## The rule
- Class of s: `ru_aggregate s DEF-NRS-484A-320::vehicle`.
- Applicability: there is a road user e, `¬ same e s`, that is either an authorized emergency vehicle (aggregate DEF-NRS-484A-020) or an `ru_official_vehicle` of kind `regulatory_agency`. That e must satisfy
  `since (¬ wholly_behind(s,e)) (holdsFor .time p.pull_over_time (immediate approach ∧ red flashing front lamp) ∧ ¬ wholly_behind(s,e))`,
  where immediate approach = `prim_closest_approach_within(e,s,horizon)` ∧ `prim_closest_approach_distance(e,s,horizon) ≤ p.siren_warning_clearance`.
  The rule also requires the negated p6 exception: no `human_direction` device with role `police_officer` and indication proceed, slow or turn(any direction) governing a `travel_region` that s occupies.
- Obligation: `drv_motion_at_rest(s, p.halt_speed_tolerance) ∧ rule NRS_484B_267_1b_o1 [s↦s]`.
- Case `emergency_vehicle_not_yet_passed`: requires halt, shown = at rest, when = tt.

## Choices the node left open
- **"turn"**: written as the four `turn(<dir>)` spellings, all in one disjunction with proceed and slow.
- **"From that observation on"**: the `since` puts "not passed" both at the start observation and at every later one, so the record's "from that one to the judged one" includes both ends.
- **Narrowings**: I declared none.

## Witnesses
- **Geometry**: a highway running east, with a roadway (two lanes), a shoulder and a road-edge strip. s stands or moves on the shoulder.
- **The ambulance**: it slows from 30 m/s by 1 m/s each second. This keeps the 8 s immediate approach (horizon 8 s) true at every observation from 0 to 8 s while the ambulance is still 16 m behind at 8 s.
- **Added scenarios**: I added `branch_3`, where a police officer on the shoulder directs proceed (not applicable). I also added `branch_4`, where the approaching vehicle is a regulatory-agency official vehicle (violated).
- **`branch_1`**: judged at 10–12 s, after s is wholly behind the ambulance.

## Doubt (also in node_report.json)
- **The planned halt narrative cannot happen**: with p.siren_warning_horizon = p.pull_over_time = 8 s, an ambulance at constant speed meets the 8 s hold only when it comes abreast of s. So "closed at 20 m/s … still 25 m behind" is impossible under the record's own operationalization.
- **What the witnesses do instead**: they use a braking ambulance.
- **For the planner**: they should decide whether p1's operationalization needs a longer horizon, or the pull-over time counted from when the immediate approach began.

## Why I finished
The gate returned `OK`, and the rule says what the node's elements, operationalization, compositions and exception say. The doubt above is about the plan's operationalization, not about how the rule is written, so it is reported and not repaired.
