# NRS_484B_517 — task result

**Final verdict: OK** (13 witnesses, 23 names, composes nothing)

## Gate runs
1. `WITNESS_FAIL` — branch_6 changed which lane the stop sign (device 21) governs from one scene to the next. `governs` is not a state field, so it may not change. Fix: I moved the stop sign into its own witness, `branch_7`, where it governs lane 11 throughout. branch_6 now cycles through the police officer, the signal head and the railway lights/gate only, all of them changing state fields only.
2. `OK`.

## How the rule is written
- **Class of s:** `ru_subject s ∧ ru_aggregate s DEF-NRS-484A-320::vehicle`.
- **Applicability (d4–d8):** some curb zone z that s occupies is either
  - a `bus_stop`, with s not of the bus aggregate, or
  - a `taxicab_stand`, with s not of the taxicab aggregate.
- **Obligation (d2, "read for each"):** for every curb zone selected that way, the obligation holds if any of these does:
  - s is not at rest.
  - (i) An exception from the definition of "stop" applies:
    - some road user b ≠ s is in s's path ahead, with surface gap ≤ `p.queue_standstill_gap`; or
    - some road user b ≠ s comes closest to s within `p.conflict_horizon`, at a centre distance below `p.conflict_clearance`; or
    - a device directs s to halt and governs a travel region s occupies: a police officer's stop, a stop sign, a signal head showing `circular_red`, `flashing_red` or a `red_arrow(·)`, or a railway signal with lights flashing or gate lowering or down.
  - (ii) The passenger-loading exception (meets_duty) applies. All of these must hold:
    - s is of the passenger-vehicle aggregate;
    - a door of s was open at some point in the window of length `p.door_open_passenger_time` behind (`onceWithin`);
    - s was not at rest throughout that window (`¬holdsFor`, which is the d13 standard);
    - no bus or taxicab b ≠ s, off z, has s in its path ahead with surface gap ≤ `p.curb_zone_approach_reach`.
- **Purposes:** `[.standingOrParking]`, as the node declares.

## Choices the node left open
- **Red arrow:** the record names `red_arrow` without a direction, so I wrote it for all four directions.
- **Surface gap:** read as the distance, with no component, because the record names none.
- **No narrowings declared:** none of these choices narrows a span.

## Added witnesses (rule tests)
- **branch_2:** a trailer, which is excluded from passenger vehicles, with a door open. This exercises the passenger-vehicle aggregate leaf.
- **branch_3:** a car with a door open for 70 s, longer than the 60 s passenger time. This exercises the d13 standard.
- **branch_4:** a taxicab-stand zone with a taxicab waiting behind the car. This exercises the taxicab-stand selection and the taxicab aggregate.
- **branch_5:** a car approaching from behind. This exercises the conflict exception.
- **branch_6:** an officer, then a red signal, then railway lights, then a lowered gate.
- **branch_7:** a stop sign.

## Why I finished
The gate returned OK. I have one doubt left open, about whether the "stop" exceptions match how NRS_484B_507_1 writes them; it is recorded in `node_report.json`.
