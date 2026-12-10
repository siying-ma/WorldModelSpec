# NRS_484B_450_1k — task result

**Final verdict: OK** (2 gate runs of 6)

## Gate runs
1. `VACUOUS` — applicability leaf 4 (`rel_occupies s c'`, the "occupies no lane" guard of s11's
   carrier choice) moved no witness. Added `branch_10` (not_applicable): s stands in its lane 2.75 m
   short of an excavation in that lane, straddling a bicycle path that crosses the road northward.
   Along the lane, s is not abreast the excavation. The crossing path has a different direction and
   would make s abreast, but it is not read because s occupies a lane. So the guard decides this
   witness.
2. `OK` — 16 witnesses, 28 names. The gate also said, without judging it: "4 witness(es) not
   decided with the run's library as the rule-set members" (see the doubt below).

## How the rule is written
- Class of s (s2, s4): `ru_subject s ∧ ru_aggregate s DEF-NRS-484A-320::vehicle`.
- Applicability (s11, s12): there is a highway h that s occupies, and an obstruction o of any kind
  with `st_on_way o h`. s is abreast o: `prim_region_gap_along s o c = 0`, where c is a lane s
  occupies, or another travel region s occupies if it occupies no lane. And
  `−drv_position_lateral_intrusion(s,o) < p.free_passage_width`.
- Obligation: `¬ drv_motion_at_rest s` or one of these exceptions (all `meets_duty`):
  - s5: some u ≠ s of the traffic aggregate, either in s's path ahead with
    `rel_surface_gap ≤ p.queue_standstill_gap`, or approaching within `p.conflict_horizon` to a
    closest-approach distance below `p.conflict_clearance`.
  - s6: `requiredBy .halt "s"`.
  - s7: a human direction with role police_officer and indication stop, governing a travel region
    s occupies.
  - s8: a stop sign, or a signal showing circular_red / red_arrow(any direction) / flashing_red,
    governs a travel region c that s occupies. c enters an intersection x, s does not occupy x,
    and the ground distance from s to a stop line or crosswalk marking c's entrance, or to x
    itself, is at most `p.stop_point_tolerance`.
- `purposes := [.standingOrParking]` added, as the node declares it (the skeleton left it out).

## Choices left open
- For s8, the carrier ranges over `travel_region` as the record names it. I added no lane-first
  guard because the record states none (hard rule 3b).
- "a red_arrow" is read as red_arrow in each of the four arrow directions.
- No narrowings declared.

## Witnesses
These are the planned eight plus `branch_3` to `branch_10`:
- `branch_3`: closest-approach conflict.
- `branch_4`: flagger stop, through requiredBy, with the small member rule `W_flagger_stop` in
  `setMembers`.
- `branch_5`: police officer.
- `branch_6`: stop sign and stop line.
- `branch_7`: red signal and crosswalk.
- `branch_8`: stop sign, measured to the intersection edge.
- `branch_9`: a directed roadway with no lane regions.
- `branch_10`: the lane-first guard.

## Doubt (also in node_report.json)
s6 `requiredBy` is unknown wherever the library declares no case requiring a halt. The gate says
4 witnesses are not decided with the run's library as the members. So in the run, a halt that
would otherwise be violated may report unknown until some rule declares such a case.

## Why I finished
The gate returned OK.
