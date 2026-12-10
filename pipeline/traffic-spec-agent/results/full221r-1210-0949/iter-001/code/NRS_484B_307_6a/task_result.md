# NRS_484B_307_6a — task result

**Final verdict: OK** (9 witnesses, 10 names, composes nothing)

## Gate runs
0. (skeletons, uncounted) UNUSED_CLAIM — expected, nothing was written yet.
1. VACUOUS — in the obligation, the guard on the travel-region carrier ("no lane s occupies enters
   x"), meaning its `rel_occupies s l` and `st_lane_enters l x` leaves, changed no witness's
   verdict. Added `branch_5`: s is on lane 10, whose head shows yellow throughout, and also on
   roadway 11 beneath it, whose head shows yellow and then red. s enters x while the lane head is
   still yellow, so the expected verdict is compliant. Without the guard, the roadway's red would
   make it violated.
2. OK.

## How the rule is written
- Class: `ru_aggregate s "DEF-NRS-484A-285::traffic"` ∧ `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- S2: `yellowAlone g` holds when g shows `circular_yellow` and none of the 26 other
  `dev.traffic_signal` states. Those are written as one disjunction over `dev_traffic_signal_shows`.
- S5: there must exist an intersection x and a `traffic_signal` device g, plus either a `lane` c or
  a `travel_region` c that satisfies the guard "no occupied lane enters x". For that c:
  `st_lane_enters c x`, `dev_governs g c` and `rel_occupies s c` hold, and so does
  `since (occ s c) (occ s c ∧ yellowAlone g)`.
- S8 + S9: the obligation re-binds x, g and c with the same whole selection and states
  `selection → ¬(drv_position_enters_region s x ∧ shows g circular_red)` for every selected triple,
  so the duty is owed through each carrier.
- S6: kept as the node's residue.

## Choices the node left open
- I read "no other state" as each of the other enumerated states, `dark` and `unknown` included,
  shown false. This is the record's own wording, so no narrowing was declared.
- Witnesses: beyond the planned scenarios I added:
  - `branch_2`: a roadway-only approach, violated.
  - `branch_3`: a roadway beneath an occupied lane that enters x is not an approach carrier, so not
    applicable.
  - `branch_4`: yellow shown together with a green arrow is not "alone", so not applicable.
  - `branch_5`: described under gate run 1.

## Why I finished
The gate returned OK. No doubts remain about the node's mapping.
