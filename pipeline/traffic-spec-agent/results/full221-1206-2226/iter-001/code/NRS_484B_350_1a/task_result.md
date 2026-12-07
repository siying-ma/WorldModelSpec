# NRS_484B_350_1a — task result

## Final verdict: OK

## Gate runs
1. `OK` — "11 witnesses, 9 names, composes nothing". The first run, so nothing changed after it.

## What was written
- **Class (g1):** `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- **Applicability (g3/g5 and the record's g2 timing narrowing):**
  `holdsFor .time p.immediate_stop_window s (∃ device d of kind human_direction, ∃ region r of kind
  travel_region: rel_occupies s r ∧ dev_governs d r ∧ role d = school_crossing_guard ∧ indication d = stop)`.
  The device and the region are anchored to `s` through `rel_occupies` and `dev_governs`.
- **Obligation (g2):** `drv_motion_at_rest s [p.halt_speed_tolerance]`.
- **Case:** `guard_directs_stop`, `requires .halt`, `shown` = the obligation. `when` is `tt` because the case's situation is the whole applicability.
- **Purpose:** `[.deviceInstruction]`.

## Choices the node left open
- None needed a narrowing of my own. The record already states the window (holdsFor over
  p.immediate_stop_window) and the existential reading over the guard's direction and the occupied
  region. `narrowings` stays empty.
- Witness geometry: one eastbound lane, 0.5 s sampling, and 10 s traces judged over 5–10 s, so each
  judged observation has the full 4.5 s window behind it. Speeds are 12 m/s for drive, 1 m/s for creep
  and 0 for halt, against a 0.1 m/s tolerance. In branch_1 the guard switches from proceed to stop at
  3 s and the trace ends at 6 s, so the window is never filled. In branch_2 the role is flagger. The
  blind witness masks `dev.governs` in the manifest, and its device also records `governsObserved := false`.
- I added a `window` argument to the witness helper, with a default of (5000, 10000) ms and (0, 6000) for branch_1.

## Why I finished
The gate returned `OK` on the first run. I have no open doubts about the node's mapping.
