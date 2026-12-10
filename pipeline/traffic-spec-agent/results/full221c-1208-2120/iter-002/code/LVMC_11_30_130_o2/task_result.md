# LVMC_11_30_130_o2 — task result

**Final verdict: OK** (6 witnesses, 8 names, composes nothing).

## Gate runs
1. `OK` — first run, on the rule and witnesses as first written. No changes after it.

(An earlier stray shell command, not the gate, was refused by the hook. It did not count as a gate run.)

## Rule
- Class of `s`: `ru_aggregate s "DEF-NRS-484A-320::vehicle"` (a2).
- Conflict (one observation): `¬ drv_motion_at_rest(s; p.halt_speed_tolerance)` ∧ `∃ user p`:
  `ru_aggregate p "DEF-NRS-484A-165::pedestrian"` (b4) ∧ `∃ region r of kind roadway: rel_occupies p r` (b5)
  ∧ `prim_closest_approach_within(s, p; horizon)` ∧ `prim_closest_approach_distance(s, p; horizon) < clearance` (b7).
- Applicability: `holdsFor .time p.perception_reaction_time s conflict`. This is the record's "warning necessary".
- Obligation: `since conflict (conflict ∧ sig_horn s)`. The horn sounded during the current conflict (b6).
- a1 is the record's residue. The record lists no compositions.

## Choices left open
- Argument order of the closest-approach primitives: I used (s, p). The approach time and centre distance are symmetric, so the order decides nothing.
- I declared no narrowing of my own. The record's b7 reading and its a2 observable reading are already on record.

## Witnesses
- forbid: a pedestrian steps onto the roadway edge 15 m ahead of s, which is moving at 10 m/s and then brakes at 4 m/s². The conflict lasts 2 s and the horn never sounds → violated.
- permit: the same scene, with the horn sounding 0.5 s into the conflict → compliant.
- idle: s is alone on the roadway → not applicable.
- blind: the forbid scene with `sig.horn` masked → unknown.
- branch_1: the pedestrian is on the sidewalk and its centre passes 2.5 m from s, but it is never on the roadway → not applicable.
- branch_2: s is at rest before a crosswalk while the pedestrian crosses 2.6 m ahead → not applicable.

## Why I finished
The gate returned OK. No doubt about the record's mapping remains, so I wrote no `node_report.json`.
