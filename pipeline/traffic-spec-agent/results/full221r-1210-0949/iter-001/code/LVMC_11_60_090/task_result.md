# LVMC_11_60_090 — task result

**Final verdict: OK** (8 witnesses, 13 names, composes nothing)

## Gate runs
1. `WITNESS_FAIL` — every trace kept the cab's heading fixed while its yaw rate was non-zero.
   The trace lint requires that, between consecutive scenes with the same heading, the integrated
   yaw rate be a multiple of 360°. Fix: headings are now exact rational unit vectors
   (2·atan t from east) that change at every observation with a non-zero yaw rate.
2. `VACUOUS` — obligation leaf 2 (`rel_occupies s y2`, the obligation's copy of "no further rise
   of intersection occupancy since the entry into x", written `since(¬rises inInt, E)`). In the
   obligation that leaf could change only a verdict whose applicability already fails. Fix: the
   same condition is now written as "at the last observation at which s occupied x, s had occupied
   some intersection at every observation since its entry into x"
   (`since(¬occ x, since(inInt, E) ∧ occ x)`). Every witness exercises this form.
3. `OK`.

(Before run 1 I also sent one malformed shell command, the gate command with extra arguments. The
hook refused it and did not run the gate.)

## Choices the node left open
- **"The first intersection" (c7, c9).** The record says: since leaving k, s's occupancy of an
  intersection has risen exactly once, at its entry into x. The node declares no literals, and
  `count … .eq 1` would carry a bare `1`, so I wrote the count without one:
  - `D = since(¬rises inInt, leftStandSigned k)`: no rise since leaving k.
  - `E = enters_region(s,x) ∧ rises(¬D)`: the entry into x is the first rise since leaving k.
  - `since(¬occ x, since(inInt, E) ∧ occ x)`: no further rise up to the observation before s
    leaves x.

  Taken together, these say what the record says. No narrowing is declared because this is not a
  narrower reading.
- **The sign (c6)** is checked at the observation at which s leaves k: it is part of the event
  `leftStandSigned k`, as the record's applicability states.
- **Obligation.** It re-selects x with the applicability's whole selection (`selX`) and requires
  `heading_change_since_entry(s,x) ≤ −p.turn_heading_min` at every intersection x so selected.
- **Purpose.** I added `purposes := [.deviceInstruction]` from the node's `purposes`. The skeleton
  did not have it.
- **Extra witness `branch_2` (not_applicable).** The cab turns right at the first intersection,
  comes back and re-enters it, then leaves going straight. It checks the "only once" part.

## Why I finished
The gate returned OK. One open doubt (whether my literal-free restatement of "risen exactly once"
is a faithful reading) is recorded in `node_report.json`.
