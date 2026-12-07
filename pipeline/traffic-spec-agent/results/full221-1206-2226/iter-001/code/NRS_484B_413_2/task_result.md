# NRS_484B_413_2 — task result

**Final verdict: OK** (8 witnesses, 10 names, composes nothing)

## Gate runs
1. (uncounted, skeleton) UNUSED_CLAIM — expected, the skeleton uses no claimed names.
2. (uncounted, skeleton) UNUSED_CLAIM — an accidental repeat of run 1 on the unchanged skeleton.
3. WITNESS_FAIL — `blind` was unknown because the district assumption was undeclared
   (`assumption_missing`), not only because of the masked signal atoms. Fix: the blind trace now
   declares `asm.in_business_or_residence_district = false`, so only the masked signal decides it.
4. OK.

## How the rule is written
- Class of `s`: `ru_aggregate(s, "DEF-NRS-484A-320::vehicle")`.
- Applicability (t6): either some intersection `x` that `s` occupies, where
  `drv_motion_heading_change_since_entry(s, x)` (step `p.heading_since_step_carla_scene_graph`)
  rises at this observation to `≥ p.turn_heading_min` (left) or `≤ −p.turn_heading_min` (right);
  or some lanes `origin`, `target` with `drv_lane_enters_neighbour_lane(s, origin, target, side)`
  for side left or right (`p.following_heading_tolerance`).
- Signal (t1): `sig_turn_indicator(s, side) ∨ sig_hand_signal(s, side)`.
- Window (t2–t5): `W(side) = holdsFor(.path, 300 ft, s, signal) ∨ (asm ∧ holdsFor(.path, 100 ft, s, signal))`.
- Obligation: the applicability's selection is restated (rule 3c). For each intersection selected as a
  left or right turn: `since(rel_occupies(s, x), drv_position_enters_region(s, x) ∧ W(side))`. For each
  lane pair selected as a lane change to a side: `W(side)` at the judged observation.
- t8 is the record's residue. Nothing was left open beyond what the record states, so no narrowing is
  declared.

## Witnesses
- Turn traces (forbid, permit, idle, blind, branch_3): an approach sampled once a second, then every
  50 ms around the entry so the heading-change integration stays within the step. The car yaws at
  ±120 deg/s after entry, so the turn is recognised once, at 48° (8 samples after entry). The path
  before entry is 148 m (> 300 ft).
- Lane-change traces (branch_1, branch_2, branch_4): two eastbound lanes recorded as neighbours. The
  body first touches the other lane at k = 12. In branch_1 and branch_2 the left indicator is on for
  the last 51 m (between 100 ft and 300 ft); branch_1 declares the district and branch_2 declares it
  absent.
- branch_4 (added, compliant): a right lane change with a right hand signal and the indicator off,
  held over more than 300 ft and with no district declared. It exercises the right lane-change and
  hand-signal leaves.

## Why I finished
The gate returned OK. No doubts remain about how the record maps the spans, so I did not write a
`node_report.json`.
