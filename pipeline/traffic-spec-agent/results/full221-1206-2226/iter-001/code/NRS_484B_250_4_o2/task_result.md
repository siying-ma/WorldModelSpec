# NRS_484B_250_4_o2 — task result

**Final verdict: OK** (10 witnesses, 14 names, composes nothing)

## Gate runs
1. `VACUOUS` — the `dev_governs d x` leaf (a head governing the intersection itself) moved no
   witness: every scene's head governed only the approach lanes. Added `branch_6`: the forbid
   scene with the dark head recorded as governing x itself (violated).
2. `OK`.

(One stray non-gate shell call was refused by the hook before the first gate run; it ran nothing.)

## How the rule is written
- **subj**: `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- **t + c1 + ca** (the selection of intersection x and approach carrier c, shared by the
  applicability and, restated whole, by the obligation per rule 3c):
  `drv_position_enters_region s x` ∧ `st_lane_enters c x` ∧
  `since (occupies s c ∨ enters s x) (occupies s c ∧ at_rest s)` ∧ some traffic-signal head
  governs x or c ∧ every head governing x or c is inoperative.
  Core's `since` is `ψ ∨ (φ ∧ since')` (inclusive of now); because the entry is a rise of the
  occupancy of x, `enters s x` holds only at the judged observation, so φ requires s on c at every
  observation from the halt to the one before the entry — "at rest on c after it came onto c and
  before the entry", and "from a carrier it occupied at the observation before".
- **ob2 + std**: for every selected x, c, no vehicle v ≠ s such that (i) v occupies x and
  `prim_closest_approach_within s v p.conflict_horizon` and
  `prim_closest_approach_distance s v p.conflict_horizon < p.conflict_clearance`; or (ii) v at rest,
  not occupying x, occupying another carrier c2 ≠ c with `st_lane_enters c2 x`,
  `st_region_geometry_distance v x ≤ p.stop_point_tolerance`, and
  `sinceRise(at_rest v) > sinceRise(at_rest s)`.

## Choices the node left open
- None that narrow a span: no narrowings declared. The `since` encoding above is the only
  structural choice, and it states the record's applicability as written.

## Witnesses
forbid (violated), permit (compliant), idle (not applicable, head live and not inoperative),
blind (unknown, `dev.inoperative` masked, v in x on a conflicting path), and branches:
branch_1 (violated, conflict within x), branch_2 (compliant, v halted after s), branch_3
(compliant, v in x moving away), branch_4 (compliant, approach within horizon but ≥ clearance),
branch_5 (compliant, v at rest far back from x), branch_6 (violated, head governs x itself).

## Why I finished
The gate returned OK on the second run; no doubt about the record's mapping remains.
