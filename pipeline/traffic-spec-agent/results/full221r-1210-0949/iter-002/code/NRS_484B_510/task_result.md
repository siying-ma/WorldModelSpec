# NRS_484B_510 — task result

**Final verdict: OK** (18 witnesses, 26 names, composes nothing).

## Gate runs
1. `DECLARATION_MISMATCH` — `purposes [] ≠ ['standing_or_parking']`. Added `purposes := [.standingOrParking]`.
2. `VACUOUS` — obligation leaves: `ru_aggregate s DEF-NRS-484A-160::passenger_vehicle`, and
   `rel_occupies s z` / `st_curb_zone_kind z restricted_parking` inside the exclusion of the waiting
   vehicle. Added witnesses:
   - `branch_10`: the waiting taxicab stands on a *different* restricted_parking zone behind (violated);
   - `branch_11`: the car straddles a passenger_loading zone's end, and the taxicab stands on that
     loading zone (violated);
   - `branch_12`: an enclosed motorcycle (a vehicle, no passenger-vehicle class under the reading)
     halts with a door open and leaves soon (violated).
3. `OK`.
4. `OK` (re-run after adding the reading to the rule's header comment only).

## Rule
- Class: `ru_aggregate s DEF-NRS-484A-320::vehicle`.
- Applicability: `ru_subject s` ∧ some curb_zone z, `rel_occupies s z`, kind restricted_parking.
- Obligation: `¬ at_rest s` ∨ the exceptions of the defined word stop (vehicle in path ahead within
  queue gap; closest approach within horizon below clearance; police officer stop / stop sign /
  red signal / railway lights flashing or gate lowering/down governing a travel region s
  overlaps) ∨ the zone's purpose (parking_restricted zone sign governing s's travel region, its
  conditions holding for s) ∨ passenger loading (passenger-vehicle aggregate, door open once in
  the passenger-time window, not at rest throughout it, no interfering vehicle as b11–b14 map it).

## Choices the node left open
- Red arrows: every direction (`red_arrow(left|right|straight|u_turn)`) is tested, since the record
  says "red_arrow" without a direction.
- "that curb zone" for the waiting vehicle: every restricted_parking curb zone s's footprint
  overlaps (the applicability's selection repeated, per rule 3c).
- No narrowing declared.

## Doubts (also in node_report.json)
- b8: the passenger-vehicle aggregate has no included class, so the loading exception can never
  be true; an ordinary car loading passengers without interference gets `unknown`, never
  compliant. The leaf could only be exercised with a motorcycle witness (branch_12).
- b13: reading "the zone" as each restricted zone s occupies.

## Why I finished
The gate returned OK; the open doubts are recorded in node_report.json for review.
