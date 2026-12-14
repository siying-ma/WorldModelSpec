# NRS_484B_250_4_o3 — task result

**Final verdict: OK** (14 witnesses, 22 names, composes nothing).

## Gate runs
1. Skeletons unchanged → `UNUSED_CLAIM` (not counted).
2. First full rule + 14 witnesses → `VACUOUS`: the "if there is none" guards (`st_entrance_of` /
   `st_stop_line_marked_by` of the negated stop-line search, `st_entrance_of` of the negated
   crosswalk search), in both applicability and obligation, moved no witness.
   Fix (witnesses only): branch_4 now also has a sign-indicated stopping place marking c and lane
   e's pavement line (marking e only); branch_5 has a crosswalk marking lane e only. Both stay
   violated, so forcing either guard leaf flips them.
3. → `OK`.

## Rule shape
- Class: `ru_aggregate s DEF-NRS-484A-320::vehicle`.
- Applicability: there is an intersection x that s occupies and has occupied at every observation
  since an entry (`drv_position_enters_region`). At that entry s came through a travel-region
  approach carrier c, taken lanes first: c is a lane (`same`), or else no lane s occupies enters x.
  A traffic-signal head that governs c, or x itself, was uncovered and inoperative at the entry,
  and the entry came after such a stop. "After such a stop" is written as
  `rises (not (since (occ s c ∧ ¬occ s x) (at_rest s ∧ occ s c ∧ ¬occ s x ∧ place)))`. The place is:
  - the pavement stop line marking c;
  - if c has none, the crosswalk marking c, with s not overlapping it;
  - if c has neither, x itself.

  In each case s's body is within p.stop_point_tolerance of the mark (`st_region_geometry_distance`)
  and the mark is ahead along c (`prim_region_offset_along > 0`).
- Obligation:
  - **At the entry:** the same selection of x is written again, and under it:
    - no other vehicle is in x;
    - no other vehicle is on an approach carrier into x (lanes first) that s does not occupy, off x
      since it came to rest there, with a halt onset earlier than s's (`sinceRise` compared).
  - **At every applicable observation:** the record's conflict operationalization (closest approach
    within the horizon below the clearance ⇒ s is at rest or decelerating by at least the response
    deceleration).

## Choices the node left open
- **"Another approach carrier":** a carrier s does not occupy, because the applicability's c is not
  in scope in the obligation.
- **s's halt onset:** the onset of s's latest halt, i.e. `sinceRise` of at-rest.
- **"Without overlapping x":** stated once, for the stop observation, so it covers all three places.
- **Upstream:** strict (`> 0`).

None of these is a narrowing of a duty span; they are recorded as doubts in `node_report.json`.
No narrowings were declared.

## Witnesses (beyond the planned seven)
- branch_4: stop at the crosswalk.
- branch_5: stop at the entrance end.
- branch_6: conflict while s accelerates, so violated.
- branch_7: the same conflict while s brakes, so compliant.
- branch_8: the head governs x, not c.
- branch_9: s approaches on a roadway segment while overlapping a departing lane.
- branch_10: v waits on a roadway segment.

## Why I finished
The gate returned OK; the remaining interpretive doubts are filed in `node_report.json`.
