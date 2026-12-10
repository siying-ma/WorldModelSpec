# NRS_484B_450_1g — task result

**Final verdict: OK** (16 witnesses, 30 names, composes nothing; the gate notes "reported, not judged: 4 witness(es) not decided with the run's library as the rule-set members").

## Gate runs
1. `UNUSED_CLAIM ru_subject`. I hadn't written g1's claimed atom. Fix: conjoined `ru_subject(s)` to the applicability.
2. `OK`.

(Before run 1 I issued one malformed shell command. The hook refused it and the gate did not run.)

## Rule as written
- **Class (g3):** `ru_aggregate(s, DEF-NRS-484A-320::vehicle)`.
- **Applicability (g1, g9–g11):** `ru_subject(s)` ∧ ∃ travel_region c with `rel_occupies(s,c)` ∧ ∃ highway w with `st_on_way(c,w)` ∧ ∃ traffic_signal h where:
  - `dev_mounting(h, roadside)`; and
  - h governs c, or h governs an intersection x that c enters (`st_lane_enters`); and
  - along > 0, and 2·along − length(s) ≤ 30 ft + 30 ft.

  Here along = (dev_position h − kin_position s) · st_lane_direction c.
- **Obligation:** ¬(at_rest ∨ standing) ∨ g4 ∨ g5 ∨ g6 ∨ g7, with every exception `meets_duty` beside the duty.
  - **g4:** some other road user o of `DEF-NRS-484A-285::traffic` either:
    - is in s's path ahead with `rel_surface_gap` ≤ p.queue_standstill_gap, or
    - approaches within p.conflict_horizon to a closest-approach distance < p.conflict_clearance.
  - **g5:** `requiredBy halt s`.
  - **g6:** a police_officer / stop human direction governs a travel region s occupies.
  - **g7:** either of:
    - `halted_short_of_entrance_mark(s, c2, x2)` where c2 is governed by a stop sign, or by a head showing circular_red, flashing_red or red_arrow(any direction);
    - a railway signal or gate (lights flashing, or gate lowering or down) governs a travel region s occupies.
- **Purposes:** `[.standingOrParking]`.

## Choices the node left open
- **Writing "less half s's length" with no extra literal:** I doubled both sides (2·along − length ≤ 30 ft + 30 ft), so the only figure in the rule is the text's literal.
- **"Ahead":** strictly positive along-direction distance.
- **Where ru_subject goes:** the gate requires it to be used. I put it in the applicability, not the class, because the class elements list only the vehicle aggregate.
- **Duty form:** `¬(at_rest ∨ standing)`. Standing implies at rest, so this is the record's "s is not at rest", and both claimed concepts are used.
- **red_arrow:** written as the four direction spellings of one atom, which counts as one leaf.
- **g5 witnesses:** every witness carries one small set-member rule, `witness_member_flagger_stop`, which requires a halt where a flagger's stop direction governs the occupied region. Branch_10 exercises it.

## Added branch witnesses (beyond the plan's)
| Witness | Exercises | Expected |
|---|---|---|
| branch_4 | g4 closest approach | compliant |
| branch_5 | g7 stop sign | compliant |
| branch_6 | g7 gate down | compliant |
| branch_7 | g7 lights flashing | compliant |
| branch_8 | g9 head governing only the intersection the lane enters | violated |
| branch_9 | g9 head behind s | not applicable |
| branch_10 | g5 requiredBy | compliant |

## Why I finished
The gate returned OK. Two doubts are recorded in `node_report.json`:
- the g5 `requiredBy` against the run's real library;
- where ru_subject is placed.
