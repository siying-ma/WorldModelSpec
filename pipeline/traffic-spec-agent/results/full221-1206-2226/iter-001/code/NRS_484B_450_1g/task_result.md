# NRS_484B_450_1g — task result

**Final verdict: OK** (gate run 2 of 6).

## Gate runs
1. `VACUOUS` — obligation leaves `dev_railway_signal_or_gate_lights … flashing` and
   `dev_railway_signal_or_gate_gate … lowering/down`: branch_7 set lights flashing *and* gate down,
   so neither leaf alone moved it. Changed: branch_7 now has lights flashing with the gate up, and a
   new branch_11 has the gate down with the lights dark.
2. `OK` — 17 witnesses, 28 names, composes nothing; "reported, not judged: 4 witness(es) not
   decided with the run's library as the rule-set members".

## How the rule is written
- Class of s: `ru_subject s` ∧ `ru_aggregate s DEF-NRS-484A-320::vehicle`.
- Applicability (p1–p3): there is a `traffic_signal` h mounted `roadside`, and a `travel_region` c that s
  occupies, where h governs c, or h governs an `intersection` x that c enters (`st_lane_enters`). The
  component a of (dev_position h − kin_position s) along `st_lane_direction c` is > 0, and
  a − length/2 ≤ 30 ft. Halving with a literal 2 is not allowed, so that bound is written as the
  equivalent 2a − length ≤ 30 ft + 30 ft, using `Units.feet 30`.
- Obligation: (¬at_rest ∧ ¬standing) ∨ s4 ∨ s5 ∨ s6 ∨ s7. Each exception is meets_duty, as the
  record maps it:
  - s4: some traffic t ≠ s, either in s's path ahead with surface gap ≤ queue gap, or closing on s
    within the horizon to a centre distance below the clearance.
  - s5: `requiredBy .halt "s"`.
  - s6: a police_officer stop direction governing a travel region s occupies.
  - s7: `halted_short_of_entrance_mark s c x` while a stop sign, or a head showing circular_red,
    red_arrow(any) or flashing_red, governs c. Or a railway signal/gate (lights flashing, or gate
    lowering/down) governing a travel region s occupies.
- `purposes := [.standingOrParking]`, as the record declares. No narrowings: I made no reading
  choice beyond the record.

## Witnesses
- The planned witnesses: forbid, permit, idle, blind, the two purpose witnesses, and branch_1–4.
- Added witnesses:
  - branch_5: a flagger's stop makes the member rule require a halt (s5).
  - branch_6: a vehicle closing from behind (closest approach).
  - branch_7: railway lights flashing.
  - branch_11: railway gate down.
  - branch_8: halt at the stop line under a stop sign.
  - branch_9: applicability reached through a head that governs only the intersection (violated).
  - branch_10: head behind s (not applicable; exercises the "component > 0" leaf).
- For `requiredBy`, every witness names one member rule in `setMembers`: a flagger's stop direction
  governing s's travel region requires a halt.

## Choices the node left open
- Which member rule `requiredBy` ranges over in the witnesses: the flagger member above.
- The geometry and margins. Front-to-head distance is 8.3 m against 9.144 m (30 ft); the stop-line
  gap is 6.0 m against 5 m.

## Why I finished
The gate returned OK. One doubt remains on s5 (see `node_report.json`): against the run's own library,
4 witnesses were not decided, because `requiredBy` reads that library.
