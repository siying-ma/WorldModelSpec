# NRS_484B_297_6_o2 — task result

**Final verdict: OK** (gate run 1 of 6: `OK — 4 witnesses, 10 names, composes nothing`).

## Gate runs
1. OK — first submission; nothing changed after it.

## How the rule is written
- Class (p2, p9): `ru_aggregate s "DEF-NRS-484A-165::pedestrian"`.
- Applicability (p3, p4, p5, p7, p8): s overlaps no sidewalk, and for some highway h:
  s overlaps a `travel_region` r with `st_on_way r h`; and
  `since (no sidewalk overlapped) (∃ sidewalk w on h, drv_position_leaves_region s w ∧
  ∃ impassable_section i on h with st_region_geometry_distance s i ≤ p.obstruction_reach)`.
- Obligation (p15, p16): for every highway h with that whole selection (re-bound, per hard rule 3c),
  `¬ holdsFor .time p.sidewalk_return_time s (off every sidewalk ∧ ∃ sidewalk on h within
  p.sidewalk_reach ∧ ¬ ∃ impassable section on h within p.obstruction_reach)`.

## Choices the node left open
- None beyond the record. No narrowings declared. The sidewalk within reach is quantified
  existentially and the impassable section within reach as "none", as the record's obligation says.

## Witnesses
Roadway, two sidewalks split by an impassable section (x 18–28 m), all on one highway; pedestrian
0.5 m × 0.5 m, 1 s sampling.
- forbid: leaves the sidewalk 1.46 m from the section, walks on the roadway; from x = 33 m on it is
  4.75 m past the section with the sidewalk 1.25 m away for 15 s → violated.
- permit: stays on the roadway beside the section (≈1.3 m from it) → compliant.
- idle: walks on the sidewalk throughout → not applicable.
- blind: the forbid trace with `st.region_geometry` masked → unknown.

## Why I finished
The gate returned OK on the first run, and I have no doubt about the record's mapping, so I did not write `node_report.json`.
