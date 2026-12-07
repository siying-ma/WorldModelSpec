# NRS_484B_513 — task result

**Final verdict: OK** (gate run 1 of 6).

## Gate runs
1. `OK` — 13 witnesses, 25 names, composes nothing. Reported, not judged: 1 witness not decided
   with the run's library as the rule-set members (the `lawful` scope read from the library rather
   than the witness's `setMembers`, presumably `permit`, whose verdict turns on it). Nothing
   changed after it.

## The rule as written
- Class of s: `ru_aggregate s DEF-NRS-484A-030::bus ∨ ru_aggregate s DEF-NRS-484A-270::taxicab`.
- Applicability: s occupies some highway (u3) ∧ `asm.in_business_district` (u4) ∧ ¬(s occupies a
  curb zone that is a `bus_stop` while s is a bus, or a `taxicab_stand` while s is a taxicab) (u5,
  lifts_duty, "respectively" read as the pairing).
- Obligation: ¬at_rest ∨ stop-exception ∨ passenger-exception.
  - Stop exception (a): another road user u (DEF-NRS-484A-285::traffic) in s's path ahead with
    surface gap ≤ `p.queue_standstill_gap`, or closest approach within `p.conflict_horizon` at a
    centre distance < `p.conflict_clearance`.
  - Stop exception (b): a police officer's stop direction governing a travel region s occupies; s
    halted short of the entrance mark of an approach carrier c into an intersection x
    (`drv_position_halted_short_of_entrance_mark`) where a stop sign, or a signal head showing
    circular_red / red_arrow(any direction) / flashing_red, governs c; a railway signal or gate
    governing a travel region s occupies with lights flashing or the gate lowering or down.
  - Passenger exception: at_rest ∧ a door open ∧ sinceRise(at_rest) ≤ `p.passenger_loading_stop_time`
    ∧ sinceRise(door open) ≤ `p.door_open_passenger_time` ∧ `lawful (purpose standingOrParking) s`.
- Case `expeditious_passenger_stop` (permits): shown = at_rest; when = the passenger situation
  **without** the `lawful` limb.

## Choices the node left open
- `rel_surface_gap` read as the plain distance (no longitudinal/lateral selector): the record says
  "rel.surface_gap at most p.queue_standstill_gap".
- The carrier c of the stop-sign/signal limb is quantified over `travel_region` (the abstract kind
  the node claims); x over `intersection`.
- I omitted `lawful` from the case's `when` because `Rule.check` forbids a case that reads a
  rule-set operator. As a result the case is broader than the record's situation. This is written
  up as a doubt in `node_report.json`.
- No narrowings were declared.

## Witnesses
forbid, permit, idle, blind (kin.speed masked), branch_1 (door open 400 s), branch_2 (car 2 m
ahead), plus branch_3 (car closing from behind: closest-approach limb), branch_4 (officer stop),
branch_5 (stop sign at the stop line), branch_6 (red signal), branch_7 (rail lights flashing,
gate up), branch_8 (lights dark, gate down), branch_9 (taxicab on a taxicab stand: not
applicable). The `lawful` scope in the witnesses is a single witness rule with purpose
standing_or_parking (no stopping on a no_stopping curb zone). That rule is not engaged in any of
these scenes.

## Why I finished
The gate returned OK on the first run.
