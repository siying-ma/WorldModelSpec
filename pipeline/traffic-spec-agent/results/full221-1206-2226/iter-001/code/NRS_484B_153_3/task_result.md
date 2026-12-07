# NRS_484B_153_3 — task result

**Final verdict: OK** (gate run 1 of 6: "5 witnesses, 4 names, composes nothing").

## Rule
- Class of `s` (s4): `ru_aggregate(s, "DEF-NRS-484A-320::vehicle")`.
- Applicability: `ru_subject(s) ∧ sig_door_open(s, traffic)` (s2, s3+s5).
- Obligation (s3+s6): `sinceRise(sig_door_open(s, traffic)) ≤ p.door_open_loading_time`. This is
  the record's operationalization, with the elapsed time counted on the observation instants
  (kin.time). Time before the recording is not counted.
- No narrowings of my own, no compositions, and no literals other than the enumeration spellings.

## Witnesses
There is one parked motor vehicle (track 1) and 31 scenes 10 s apart (0–300 s).
- **forbid:** the traffic-side door is open throughout. The rule is violated from 130 s, and by 300 s the door has been open 180 s more than the 120 s bound.
- **permit:** the traffic-side door is open only from 10 s to 30 s, so at most 20 s. The rule is compliant.
- **idle:** all doors stay closed. The rule is not applicable.
- **blind:** the same trace as forbid, but `sig.door_open` is masked. The verdict is unknown.
- **branch_1:** only the curb-side door is open, throughout. The rule is not applicable.

## Gate runs
1. OK. Nothing changed after it.

## Choices left open
None beyond the record. `kin.time` is carried through `Term.sinceRise`, which the gate accepted as
its use.

## Why I finished
The gate returned OK on the first run.
