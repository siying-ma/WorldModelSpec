# NRS_484B_307_4a_o2 — task result

**Final verdict: OK** (gate run 1 of 6: `OK — 5 witnesses, 15 names, composes nothing`).

## Gate runs
1. `OK` — first submission; nothing changed afterwards.

## How the rule is written
- **Class (s1/s2):** `ru_aggregate s DEF-NRS-484A-285::traffic` ∧ `ru_aggregate s DEF-NRS-484A-320::vehicle`.
- **t1 (green turn arrow alone):** a `traffic_signal` head `h` shows `green_arrow(left|right|u_turn)`,
  shows none of the other 20 spellings of the indication enumeration, and shows no two green turn
  arrows at once. This is the record's "a green_arrow of direction left, right or u_turn and no other state".
- **c1 (facing), approach:** ∃ travel region `c` with `st_lane_enters c x`, `rel_occupies s c`, and a head
  governing `c` (`dev_governs h c`) showing the arrow alone; and ¬`rel_occupies s x`. An intersection enters
  no intersection, so `st_lane_enters` alone keeps `c` from being one.
- **c1, within:** `since (occupies s x ∧ ¬enters s x) (enters s x ∧ since (enters s x) facing)`: the latest
  entry (`drv_position_enters_region`), with continuous occupancy after it, where s faced the head at that
  entry or at the observation before it. The inner `since` works because an entry (a rise) never holds at
  two consecutive observations.
- **Applicability:** ∃ intersection `x` with approach ∨ within.
- **Obligation:** ∀ intersection `x`. selection(x) → ∀ u. (u ≠ s ∧ owedTo ∧ conflict) → yields. The
  selection is written out again in full, as hard rule 3c requires.
  - owedTo: (pedestrian aggregate ∧ `asm.lawful_presence_in_adjacent_crosswalk` ∧ u occupies a crosswalk `k`
    with `st_entrance_of k e` and `st_lane_enters e x`) ∨ (traffic aggregate ∧ `asm.lawful_use_of_intersection`
    ∧ u occupies x).
  - conflict: the closest-approach primitives use the pedestrian horizon and clearance where u is of the
    pedestrian aggregate, and `p.conflict_horizon`/`p.conflict_clearance` otherwise. Each case is a separate
    disjunct, because a primitive's horizon must be a constant term.
  - yields: `drv_motion_at_rest s [p.halt_speed_tolerance]` ∨ `kin_accel_longitudinal s ≤ −p.conflict_response_deceleration`.
- The assumptions are read as `.asm` leaves, so every non-idle witness scene declares both of them true.
- No narrowings were declared, and no other choice beyond the record was needed.

## Witnesses
forbid (violated), permit (compliant: decelerating at t = 1 s, at rest at t = 2 s), idle (circular_red: not
applicable), blind (forbid with `dev.traffic_signal` masked: unknown), and **branch_1** (violated). branch_1 covers
the approach branch and other traffic using the intersection, read with the general conflict figures.

## Doubt recorded (node_report.json)
t1: whether a head showing two green turn arrows together (e.g. left and right) is "a green turn arrow alone".
The record says "and no other state", and I wrote it literally: such a head does not engage the rule.

## Why I finished
The gate returned OK on the first run.
