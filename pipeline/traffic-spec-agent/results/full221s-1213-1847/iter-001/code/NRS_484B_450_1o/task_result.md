# NRS_484B_450_1o — task result

**Final verdict: OK** (19 witnesses, 31 names, composes nothing; "reported, not judged: 1 witness(es) not decided with the run's library as the rule-set members").

## Gate runs
1. **CHECK_FAIL**: `st_lane_enters` was read on a carrier quantified over `travel_region` without the lane-first guard. I added `st_lane l ∨ ¬∃ lane k. rel_occupies s k ∧ st_lane_enters k i`. (The witnesses were still the skeleton's at this point.)
2. **BUILD_FAIL**: two leftover `lit` identifiers from renaming a helper. Fixed.
3. **VACUOUS**: the guard's inner leaves (`rel_occupies s k`, `st_lane_enters k i`) moved no witness. I added `branch_13`, where a roadway beneath the occupied approach lane is the only carrier governed by a stop sign. The lane decides, so the rule is violated.
4. **OK**.

(One earlier shell call that was not the exact gate command was refused by the hook. It did not run the gate.)

## Rule
- Class: `ru_subject s ∧ ru_aggregate s DEF-NRS-484A-320::vehicle`.
- Applicability (t1): one of these holds:
  - A regulatory sign of code no_stopping, no_standing or no_parking governs a travel region that s occupies, and its conditions hold for s.
  - s occupies a curb zone of kind no_stopping or no_parking.
- Obligation: the duty `∨ e1 ∨ e2 ∨ e3 ∨ e4`. All four exceptions are meets_duty.
  - The duty covers each place: no_stopping → ¬at_rest; no_standing → ¬standing; no_parking → ¬(at_rest ∧ ¬(door_open ∧ sinceRise(at_rest) ≤ dwell)).
  - The rule reads kin.time through `Term.sinceRise`.
- Purposes: `[.standingOrParking]`.

## Choices the node left open
- **Red arrow:** "red_arrow" is written as the four `red_arrow(dir)` spellings.
- **e1 surface gap:** read as the distance (no component selector).
- **e4 "no mark recorded":** written as "no stop line and no crosswalk is recorded as marking l" (`forallRegion … ¬st_entrance_of`). This is unknown where a mark's entrances are not observed.
- **Narrowings:** none declared.

## Witnesses
- The planned scenarios: forbid, permit, idle, blind, branch_1–3, and the two purpose controls.
- Added branch_4–13:
  - e1: path ahead (4) and closing conflict (5).
  - e2: a yield-sign member rule (6).
  - e3: police stop (7).
  - e4: stop sign + stop line (8), red signal + crosswalk (9), no mark recorded with the distance to the intersection (10), lane-first (13).
  - no_standing: closed doors, violated (11); open door, compliant (12).
- Every witness carries `setMembers := [yieldHaltMember]` so that `requiredBy` is decided.

## Doubts (also in node_report.json)
- **e4:** the lane-first guard reads `st_lane`, which the node does not claim. The gate required the guard and accepted the unclaimed atom.
- **e2:** with the run's own library, `requiredBy halt` may be undecided. The gate reported 1 witness not decided that way.

## Why I finished
The gate returned OK on the 4th counted run.
