# NRS_484B_510 — task result

## Final verdict

`WITNESS_FAIL` (1 gate run of 6), on the planned `permit` witness only:

```
WITNESS_FAIL
   permit: expected compliant, got unknown for [aggregate_unresolved:DEF-NRS-484A-160::passenger_vehicle]
```

The rule built and passed the static checks. All the other witnesses reached their planned
verdicts: forbid, idle, blind, branch_1, branch_2 and the two purpose controls. **The node is wrong.**
The `permit` scenario it plans cannot be built under the run's reading.

## Gate runs

1. `WITNESS_FAIL`: `permit` came out unknown (`aggregate_unresolved:DEF-NRS-484A-160::passenger_vehicle`).
   I changed nothing after this run, because the fault is in the node and not in the files (see below).

## The defect (spans b8 to b10, scenario `permit`)

- Span **b8** ("a driver of a passenger vehicle") is mapped to
  `ru.aggregate=DEF-NRS-484A-160::passenger_vehicle`.
- In this run's reading that aggregate has **no included class**. Every vehicle class is
  *unresolved* (ru.motor_vehicle, ru.bus, ru.taxicab, ru.limousine, …), and the rest are excluded.
- By its contract, and by `ru_aggregate` in `Core/Vocab/Atoms.lean`, the atom is true only when the
  road user carries an included class. So for every road user in every scene it is unknown (when the
  user carries a vehicle class) or false. It is never true.
- So the passenger-loading exception (b8–b10, with the no-interference condition b11–b14) can
  never make the obligation true. A car that halts on the zone, opens a door and leaves has an
  unknown verdict at best.
- The planned `permit` witness expects `compliant` through exactly that exception: "A car of the
  passenger-vehicle aggregate … opens a door at once and leaves within the passenger time".
  No trace can produce that verdict.
- Getting `permit` to compliant another way (the zone's conditions holding, or a directing device)
  would contradict its narrative and would just duplicate `branch_1`. I did not do that.

### What the plan agent must change (one of these)

- Map b8 to an aggregate or class atom whose reading includes at least one class, so a passenger
  vehicle can be decided true. Or have the reading classify the `DEF-NRS-484A-160::passenger_vehicle`
  classes as *included* where the definition allows it (e.g. ru.motor_vehicle), if the definition's
  words support that.
- Or, if passenger-vehicle membership really cannot be observed, re-plan the `permit` scenario so its
  expected verdict is reachable. For example, demonstrate permission through an exception that can be
  decided, and record that the passenger-loading branch only ever yields unknown.

## How the rule is written (for the repair session)

- **Class:** `ru_aggregate s DEF-NRS-484A-320::vehicle`.
- **Applicability:** `ru_subject s`, and some `curb_zone` z with `rel_occupies s z` and
  `st_curb_zone_kind z restricted_parking`.
- **Obligation:** not `drv_motion_at_rest s p.halt_speed_tolerance`, or one of these holds:
  - **(i) The "stop" definition's exceptions:**
    - another road user is in s's path ahead with `rel_surface_gap` ≤ `p.queue_standstill_gap`;
    - a closest approach within `p.conflict_horizon` comes below `p.conflict_clearance`;
    - one of these devices governs a travel region s occupies: a police officer's stop direction,
      a stop sign, a signal showing circular_red / red_arrow(any direction) / flashing_red, or a
      railway signal or gate with lights flashing or gate lowering or down.
  - **(ii) The zone's purpose:** a `parking_restricted` zone sign governs a travel region s occupies,
    and `prim_conditions_hold` for s.
  - **(iii) Passenger loading:** s is a passenger vehicle; a door of s was open at some observation
    within `p.door_open_passenger_time` (`onceWithin`); s was not at rest throughout that window
    (`not holdsFor`); and nothing interferes. "Interferes" means:
    - the restricted_parking zone s occupies is selected again (rule 3c);
    - some vehicle v other than s is off that zone, the conditions of such a zone sign hold for v,
      s is in v's path ahead, and `rel_surface_gap v s` ≤ `p.curb_zone_approach_reach`.
- `purposes := [.standingOrParking]`, as the node declares.

## Choices the node left open

- The red-arrow indication is tested in all four directions, as one leaf.
- `sig_door_open s` (no side) is read as "any door open".
- I declared no narrowings.

## Why I finished

The only failure comes from the node's mapping of b8 combined with the run's reading of
`DEF-NRS-484A-160::passenger_vehicle`, under which the planned `permit` scenario cannot be satisfied.
Under the instructions a node that is wrong is reported rather than worked around, so I stopped after
one gate run instead of changing the witness to contradict its narrative.
