# NRS_484B_513 — task result

## Final verdict: OK

## Gate runs
1. **OK**: 16 witnesses, 23 names, composes nothing. The gate said: "reported, not judged: 2 witness(es) not decided with the run's library as the rule-set members". These are `branch_3` and `branch_5`, the two witnesses whose verdict depends on `lawful`. Nothing changed after this run.

## How the rule is written
- **Class of s:** `ru_aggregate s DEF-NRS-484A-030::bus` or `ru_aggregate s DEF-NRS-484A-270::taxicab`.
- **Applicability (c3, c4):** s's footprint overlaps some `highway` region (`rel_occupies`), and the trace declares `asm.in_business_district`.
- **Obligation:** s is not at rest (`drv_motion_at_rest`, `p.halt_speed_tolerance`), or one of these holds:
  - **c5:** s is a bus on a `bus_stop` curb zone, or s is a taxicab on a `taxicab_stand` curb zone ("respectively").
  - **c2, the exceptions of the defined word "stop":** one of
    - another road user is in s's path ahead with a surface gap ≤ `p.queue_standstill_gap`;
    - another road user's centre approaches s's within `p.conflict_horizon` to a closest distance < `p.conflict_clearance`;
    - a device governs a travel region s occupies and directs a halt: a police officer showing stop, a stop sign, a signal showing circular_red, flashing_red or red_arrow in any direction, or a railway signal or gate with lights flashing or the gate lowering or down.
  - **c6–c10 with c7, loading:** a door of s was open at some observation of the last `p.door_open_passenger_time`, s was not at rest at every observation of that window, and `lawful (purpose standingOrParking) "s"` holds.

## Choices the node left open
- **red_arrow:** written for all four directions (left, right, straight, u_turn), because the record names `red_arrow` with no direction.
- **Stop sign leaf:** written as the device-kind atom `dev_stop_sign d` under the device quantifier, so the claimed atom appears in the formula.

No narrowing was declared.

## Witnesses
All are built on a highway with one lane and, where needed, a curb zone at the lane's edge. Besides the five planned scenes (`forbid`, `permit`, `idle`, `blind`, `branch_1`), I added:
- `branch_2`: taxicab at a taxicab stand → compliant.
- `branch_3`: short halt with the door open → compliant.
- `branch_4`: 70 s halt with the door open → violated.
- `branch_5`: loading on a no_stopping curb zone, which breaks the member rule → violated.
- `branch_6`: queued 2 m behind a stopped car → compliant.
- `branch_7`: a motorcycle passing 2 m centre to centre → compliant.
- `branch_8` to `branch_12`: one witness each for a police officer, a stop sign, a red signal, railway lights flashing, and a railway gate down → compliant.

The `lawful` operator ranges over one small member rule written in the witness file: no standing on a no_stopping curb zone.

## Why I finished
The gate returned OK on the first run. One doubt remains about c7 and is recorded in `node_report.json`.
