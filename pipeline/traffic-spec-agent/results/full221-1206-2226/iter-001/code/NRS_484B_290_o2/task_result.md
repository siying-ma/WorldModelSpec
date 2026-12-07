# NRS_484B_290_o2 — task result

**Final verdict: OK** (8 witnesses, 8 names, composes nothing)

## Gate runs
1. `OK`: the first run, on the rule and witnesses as first written. Nothing changed after it.

## The rule
- Class of `s` (s4): `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- Class of `p` (s1): `ru_pedestrian_with_white_cane_or_guide_animal p`.
- Applicability (s2): some region of kind `highway` with `st_highway h` and `rel_occupies p h`. And (s5): `prim_closest_approach_within s p` with `p.pedestrian_crossing_conflict_horizon` (approaches), or `rel_surface_gap s p < p.pedestrian_encounter_reach` (encounters).
- Obligation (s7, s8): `(drv_interaction_in_path_ahead s p ∧ rel_surface_gap s p < reach) → drv_motion_at_rest s` with `p.halt_speed_tolerance`.
- Case `blind_pedestrian_in_path_ahead` (requires halt): `when` is the s8 situation and `shown` is at rest, the same subformulas the obligation uses.
- s3 is a residue (the node's). I declared no narrowings, because the record left no choice open. "When entering" is the first observation of the overlap, and "when on" covers it at every observation.

## Witnesses
- The scene is a highway rectangle with a sidewalk strip inside it. The vehicle (track 1) heads east. The blind pedestrian (track 2) is in front of it, beside it, or behind it, depending on the scenario.
- **forbid / permit / blind:** the pedestrian crosses at x = 10 m, within the swept width, with a body gap of 7.2 to 3.2 m. The vehicle moves at 2 m/s in forbid and blind, and stands still in permit. The blind scenario masks `rel.bearing`, `kin.heading` and `rel.surface_gap`.
- **idle:** the pedestrian is on the sidewalk 25 m behind a vehicle driving away. There is no approach, and the gap is over 15 m.
- **branch_1:** the pedestrian is on the sidewalk 7 m to the side of the vehicle, within the reach but outside the swept width. The vehicle keeps moving, and the rule is compliant.
- **stop_* (halt, drive, creep):** the pedestrian stands at (12, 0). The vehicle starts at the origin and stands still, moves at 10 m/s, or moves at 1.5 m/s. Samples are 0.25 s apart, so the case holds at every observation of all three.

## Why I finished
The gate returned `OK`. I have no doubt left about the node's mapping, so I wrote no `node_report.json`.
