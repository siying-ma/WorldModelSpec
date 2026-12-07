# LVMC_11_30_090 — task result

**Final verdict: OK** (gate run 1 of 6: `OK`, 9 witnesses, 9 names, composes nothing).

## Gate runs
1. `OK` — first submission; nothing changed afterwards.

## The rule
- Class of `s`: `ru_aggregate s "DEF-NRS-484A-165::pedestrian"`.
- Applicability: some roadway `r` that `s` occupies lies on some highway `h`, and some sidewalk `w`
  on the same `h` has `st_region_geometry_distance(s, w) ≤ p.sidewalk_reach`.
- Obligation: for every lane `l` that `s` occupies, `¬ drv_motion_moves_along_carrier(s, l)` with
  `p.halt_speed_tolerance`, `p.pedestrian_along_way_tolerance`.

## Choices left open
- None beyond the record's own narrowing on f3. I added no narrowings.
- The obligation quantifies over every lane `s` occupies, as the record's obligation states. It
  does not restrict to lanes of `r`. A lane `s` occupies while on a roadway of `h` is in practice
  a lane of that roadway.

## Witnesses
The four planned ones (forbid, permit, idle, blind with `st.region_geometry` masked), plus these
branches:
- branch_1: the sidewalk is beyond reach (not_applicable).
- branch_2: the sidewalk is on another way (not_applicable).
- branch_3: the pedestrian is on the sidewalk, not the roadway (not_applicable).
- branch_4: the pedestrian is on a roadway strip outside every lane (compliant).
- branch_5: the road user is a bicycle (not_applicable).

## Why I finished
The gate returned `OK` on the first run, and no doubt about the record's mapping remains.
