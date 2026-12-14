# NRS_484B_250_4_o1 — task result

**Final verdict: OK** (gate run 1 of 6: `OK — 7 witnesses, 11 names, composes NRS_484B_250_4_o2,NRS_484B_250_4_o3`).

## Gate runs
1. OK — first run, no changes after it.

## How the rule is written
- Class (f1/f5): `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- Applicability: there is an intersection x such that `drv_position_enters_region s x` (f1) holds, and
  an approach carrier into x (f2), lanes first:
  - either a lane c that s occupies (`rel_occupies`) and that enters x (`st_lane_enters c x`),
  - or, where no lane s occupies enters x, a `travel_region` c that s occupies and that enters x.

  That carrier must be governed by a `traffic_signal` device d (`dev_governs d c`, or alongside that, `dev_governs d x`)
  that is uncovered (`dev_traffic_signal_uncovered`, f3) and inoperative (`dev_inoperative`, f4).
  All of this is read at the entry observation.
- Obligation (f6/f7): `.rule NRS_484B_250_4_o2 {s↦s}` ∧ `.rule NRS_484B_250_4_o3 {s↦s}`. These are the compliance
  compositions, and nothing of theirs is inlined.
- No narrowings: the record left no open choice that I had to make.

## Witnesses
- forbid (violated): s runs through the pavement stop line at 10 m/s into x. The head governing lane c is dark and inoperative.
- permit (compliant): s is at rest with its front 10 cm short of the stop line, then enters x. No other road users are present.
- idle (not_applicable): the head shows circular_green and is not inoperative.
- blind (unknown): same as forbid, with `dev.inoperative` masked.
- branch_1 (violated): the dark head governs x itself instead of the lane. This exercises the `dev_governs d x` leaf.
- branch_2 (violated): the approach is a one-way roadway segment entering x, with no lane. This exercises the non-lane carrier.
- branch_3 (not_applicable): a lane and a roadway beneath it both enter x, and the dark head governs only the roadway.
  Lanes come first, so the roadway is not an approach carrier. This exercises the lane guard.

## Why I finished
The gate returned OK, and no doubt about the record's mapping is left open.
