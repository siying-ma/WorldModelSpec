# LVMC_11_52_130_A12 — task result

**Final verdict: OK** (gate run 1 of 6)

## Gate runs
1. `OK` — 16 witnesses, 26 names, composes nothing. Reported, not judged: 6 witnesses are not
   decided when the run's own library stands in for the rule-set members (the `requiredBy .halt`
   exception reads the library; in the witnesses it reads the `setMembers` each witness names).

## How the rule is written
- Class of `s` (s1, s3): `ru_subject s ∧ ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- s8 (condition): some crosswalk `w` with `st_crosswalk_marked w` and
  `st_region_geometry_distance s w ≤ Units.feet 20` (the text's literal).
- s4 (lifts_duty, negated): some `b`, `¬ same s b`, `ru_aggregate b "DEF-NRS-484A-285::traffic"`,
  `drv_interaction_in_path_ahead s b`, and `rel_surface_gap s b` (the distance, no component)
  `≤ p.queue_standstill_gap`.
- s5 (lifts_duty, negated): `requiredBy .halt "s"`.
- s6 (lifts_duty, negated): some travel region `c` that `s` occupies, and either a police officer
  (`dev_human_direction` role police_officer, indication stop) governing `c`; or a halt-directing
  device governing `c` — a stop sign, a traffic signal showing circular_red / red_arrow(any of the
  four directions) / flashing_red, or a railway signal or gate with lights flashing or gate
  lowering/down — with the body within `p.stop_point_tolerance` of a stop line or crosswalk
  recorded (`st_entrance_of`) as marking `c`'s entrance, or of the intersection `c` enters
  (`st_lane_enters`); or, for the railway device only, of a railway crossing. Written as
  `(D ∨ R) ∧ (mark ∨ (R ∧ near railway crossing))`, logically equal to the record's
  `D∧mark ∨ R∧mark ∨ R∧railway crossing`, so each mark leaf appears once.
- s2 (obligation): `¬(drv_motion_at_rest s ∨ drv_motion_standing s)`, both with
  `p.halt_speed_tolerance`.
- `purposes := [.standingOrParking]` (the node's purpose).

## Choices the node left open
None that needed a narrowing: every span is written as the node maps it. No narrowing was declared.

## Witnesses
The planned ones (forbid, permit, idle, blind, branch_1, branch_2, and the two purpose controls),
plus branch_3 (at rest with a door open: a stop that is no standing, violated — exercises
`at_rest`), branch_4 (a set member requiring the halt: not applicable), branch_5 (police officer),
branch_6 (stop sign + stop line), branch_7 (red signal + crosswalk marking the lane's entrance),
branch_8 (railway lights flashing + railway crossing), branch_9 (railway gate down + railway
crossing) and branch_10 (stop sign + the intersection the lane enters), each not applicable.
Each witness names its `setMembers`: a vehicle rule whose halt case never holds, or (branch_4) holds
everywhere.

## Why I finished
The gate returned `OK` on the first run. No open doubt about the mapping remained, so no
`node_report.json` was written.
