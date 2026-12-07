# LVMC_11_22_090_o2 — task result

**Final verdict: OK** (gate run 1 of 6: `OK — 4 witnesses, 4 names, composes nothing`).

## Gate runs
1. `OK`. This was the first submission, so nothing changed after it.

## The rule
- Class of `s` (s9): `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- Applicability (s6, s8, s10): `ru_subject s ∧ sig_door_open s "traffic"`.
- Obligation (s7 + s11): `¬ holdsFor .time p.door_open_passenger_time "s" (sig_door_open s "traffic")`. This is the record's obligation as written: the rule is violated when the traffic-side door has been open at every observation in the window. It is compliant when the door was closed at some observation in the window, or when the window has not yet passed since the first observation.

## Choices left open
- I put `ru.subject` (s6) in the applicability, next to the door condition. The record does not say which formula should hold it.
- I added no narrowings of my own. The record's two observable-reading narrowings (s11 and s6) are already on record, so I did not repeat them.

## Witnesses
All four use one parked motor vehicle, sampled every 5 s from 0 to 90 s. The window is 60 s.
- **forbid:** the traffic-side door is open throughout, so the rule is violated from 60 s on.
- **permit:** the traffic-side door is open only from 70 to 80 s. At each of those instants the 60 s window has already passed and includes closed observations, so the result is compliant.
- **idle:** only the curb-side door is open. The traffic-side door is decidedly closed, so the rule does not apply.
- **blind:** the same as forbid, but with `sig.door_open` masked, giving unknown.

## Why I finished
The gate returned `OK` on the first run. I have no open doubts about how the record maps the spans, so I wrote no `node_report.json`.
