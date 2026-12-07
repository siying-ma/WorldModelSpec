# NRS_484A_450_3 — task result

## Final verdict: OK (17 witnesses, composes nothing)

## Gate runs
0. (skeleton, not counted) DECLARATION_MISMATCH: `purposes` was empty. Fixed: `purposes := [.deviceInstruction]`.
1. VACUOUS: three applicability leaves, each the `prim_region_offset_along > 0` ("short of the
   place") test inside the approach start that bounds the conflict search, in the crosswalk,
   stop-line and edge branches. No witness had a conflict before a later approach start. I added
   `branch_8`, `branch_9` and `branch_10` (not applicable). In each, the car halts inside the
   stopping zone during a conflict, backs out more than 5 m (a new approach start), then enters
   with no conflict on the new approach.
2. OK.

## How the rule is written
- Class: `ru_aggregate s DEF-NRS-484A-320::vehicle`.
- Selection (y3): intersection x, travel region c with `st_lane_enters c x`, and a yield sign
  governing c or x.
- Event: the entry into the mark (`drv_position_enters_region`). The approach carrier is read at
  the observation before the entry: `rises (occupies s O ∨ ¬occupies s c)`.
- Three branches, in the words' order:
  - **Crosswalk:** a crosswalk w marking c; the place is w; the halt keeps the car out of w and x.
  - **Stop line:** no crosswalk marks c, and a stop line marked on the pavement marks c; the place
    is the line.
  - **Edge:** neither marks c; the place is x.
- The halt: `at_rest` (p.halt_speed_tolerance); the footprint outside the regions it must clear;
  the place ahead along c's direction (`prim_region_offset_along > 0`); and the distance to the
  place at most p.stop_point_tolerance.
- History bound: the search runs back from the observation before the event. It ends at the
  approach start (s on c, the place ahead, more than the tolerance away) or at an observation
  with s already in the entered region (a previous occurrence of the event).
  - A halt found: compliant.
  - An end reached without a halt: violated.
  - Neither: unknown (`definedWhen … ff`).
- Standard (y4): another road user is in x, on a carrier entering x that s does not occupy, or
  (crosswalk branch only) in the crosswalk. It must have a closest approach with s within
  p.conflict_horizon, at a centre distance below p.conflict_clearance. This must happen at some
  observation since the approach start. The standard conditions the applicability.
- The obligation repeats the whole selection and occasion, with ∀ over the intersection, the
  carriers and the marks. So the duty is met through every carrier and violated through any.

## Choices the node left open
- The conflict search ends only at the approach start, not at a previous occurrence of the event
  (the record ties the approach to the start, and the previous event to the halt search).
- Each mark of a kind is its own place with its own approach start. The record's "where several
  marks of the kind mark c, outside and short of each" is not combined across marks.
- No narrowings are declared.

## Why I finished
The gate returned OK. The doubts above are recorded in `node_report.json`.
