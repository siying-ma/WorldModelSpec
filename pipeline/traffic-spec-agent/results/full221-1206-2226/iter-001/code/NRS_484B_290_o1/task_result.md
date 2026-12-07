# NRS_484B_290_o1 — task result

**Final verdict: OK** (gate run 1 of 6: `OK — 5 witnesses, 8 names, composes nothing`).

## Gate runs
1. `OK` — first submission; nothing changed afterwards.

## How the rule is written
- Class of `s` (s4): `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- Class of `p` (s1): `ru_pedestrian_with_white_cane_or_guide_animal p`.
- Applicability: `∃ h : highway. rel_occupies p h` (s2) ∧ (`prim_closest_approach_within s p [horizon]`
  ∨ `rel_surface_gap(s, p) < p.pedestrian_encounter_reach`) (s5). s3 is the node's residue.
- Obligation (s6): `drv_motion_at_rest s [p.halt_speed_tolerance]` ∨ ¬(`prim_closest_approach_within s p [horizon]`
  ∧ `prim_closest_approach_distance s p [horizon] < p.pedestrian_crossing_conflict_clearance`).

## Choices the node left open
- `rel_surface_gap` is read with no component selector, i.e. as the distance between the bodies, as its
  contract states for a read without a component.
- The highway is a quantifier over the kind `highway` (the record names that kind; no exclusion added).
- No narrowing declared: nothing was written more narrowly than the record maps it.

## Witnesses
One highway rectangle; 3 observations 0.5 s apart.
- forbid: vehicle at 5 m/s heading toward a blind pedestrian crossing its path; the centres meet within
  1–2 s (distance 0 m) → violated.
- permit: same pedestrian, vehicle at rest 6 m back (gap 3.7 m < 15 m) → compliant.
- idle: pedestrian standing 40 m behind a vehicle driving away → not applicable.
- blind: forbid with `rel.occupies` masked → unknown.
- branch_1: vehicle on the far lane and pedestrian on the near sidewalk approach each other, but their
  closest approach is 13 m → compliant (it exercises the clearance leaf).

## Why I finished
The gate returned OK on the first run and no doubt about the mapping is left open.
