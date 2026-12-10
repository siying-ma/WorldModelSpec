# NRS_484B_307_4a_o2 — task result

**Final verdict: OK** (12 witnesses, 16 names, composes nothing). Two gate runs out of six.

## Gate runs
1. **VACUOUS**: obligation leaf `st_lane_enters l x`, the guard "s occupies no lane entering x" in
   the obligation's copy of the selection, did nothing in any witness. To fix it I added lane L5 to
   the roadway-approach world. L5 lies on R's ground, ends 2 m before x and is recorded as entering
   no intersection, so s occupies a lane that does not enter x. `branch_5` exercises the (B) copy.
   I also added `branch_8`, a one-instant roadway approach with a vehicle in x ahead, to exercise
   the (A) copy.
2. **OK**.

## How the rule is written
- **Class of s:** `ru_aggregate` for both DEF-NRS-484A-285::traffic and DEF-NRS-484A-320::vehicle.
- **S2:** for some `traffic_signal` device g, g shows `green_arrow(d)` for d ∈ {left, right,
  u_turn} and none of the other states of dev.traffic_signal. The other green arrows count as other
  states, following the record's "and no other state".
- **S5, case (A):** s occupies a lane c that enters x and that g governs. Alternatively, s occupies
  a `travel_region` carrier c that enters x and that g governs, provided s occupies no lane that
  enters x (the record's lanes-first guard).
- **S5, case (B):** `since (occupies s x) (enters_region s x ∧ approach)`. An exit from x breaks
  `since`, so only the latest entry counts.
- **S9 to S13:** the obligation is `∀ intersection x, ∀ traffic_signal g, selection(x,g) → ∀ o ≠ s`.
  Here o is either a pedestrian occupying a crosswalk that is recorded (`st_entrance_of`) as
  marking the entrance of a travel-region carrier entering x, or traffic occupying x. For every
  such o, s must satisfy at least one of:
  - s is at rest;
  - its longitudinal acceleration is at or below −p.conflict_response_deceleration;
  - there is no closest approach within the horizon to below the clearance.

  The horizon and clearance are the pedestrian-crossing parameters where o is a pedestrian and the
  general conflict parameters otherwise. They are split by two disjuncts guarded by the
  pedestrian aggregate, because a primitive's horizon must be a constant term.
- The duty does not depend on carrier c, so c is bound only inside the selection. ∀c (sel → duty)
  is the same as (∃c sel) → duty.
- No narrowing is declared. Every choice follows the record's words.

## Witnesses
| Witness | Expected | What it shows |
|---|---|---|
| forbid | violated | right arrow alone; right turn at 5 m/s toward a standing pedestrian in the crosswalk; the violation is at t=2 s through (B) |
| permit | compliant | s halts in x while the pedestrian walks past within the clearance (at rest is decisive) |
| idle | not applicable | circular red |
| blind | unknown | forbid with acceleration masked |
| branch_1 | compliant | left arrow alone, no other road user |
| branch_2 | violated | vehicle in x on s's path |
| branch_3 | compliant | forbid with −3 m/s² deceleration inside x |
| branch_4 | compliant | vehicle in x 4 m off s's path |
| branch_5 | violated | approach through a roadway segment R |
| branch_6 | not applicable | R governed by the arrow, but s occupies lane L1 entering x, which a red head governs (the guard) |
| branch_7 | not applicable | arrow with circular green: not alone |
| branch_8 | violated | roadway approach, case (A) |

## Why I finished
The gate returned OK. One doubt remains about how S2 reads; it is recorded in `node_report.json`.
