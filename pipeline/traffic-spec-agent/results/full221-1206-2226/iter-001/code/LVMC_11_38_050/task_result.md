# LVMC_11_38_050 — task result

**Final verdict: OK** (gate run 1 of 6: `OK — 8 witnesses, 6 names, composes nothing`).

## Gate runs
1. `OK`. No changes needed after it.

## How the rule is written
- **Class of `s` (g1, g2):** `ru_aggregate s "DEF-NRS-484A-135::motorcycle"` or `ru_moped s`.
- **Applicability (g5, lifts_duty):** `s` is not of `DEF-NRS-484A-020::authorized_emergency_vehicle`.
- **Obligation (g3, g4):** there is no road user `b` such that all of these hold:
  - `b` is not `s`;
  - `b` is of `DEF-NRS-484A-320::vehicle` and of `DEF-NRS-484A-285::traffic`;
  - there are lanes `l1`, `l2` (both `existsRegion "lane"`, which carries st.lane) where `st_lane_adjacency l1 left l2` holds, `s` occupies both, and `b` occupies `l1` or `l2`;
  - `drv_interaction_passes_alongside s b` holds with `p.following_heading_tolerance` and `p.halt_speed_tolerance`.

## Choices the node left open
- **Adjacency side:** the leaf names only `left`. Both lane variables range over every lane, so either order of an unordered neighbour pair is covered. This is not a narrowing.
- **Narrowings:** none of my own. The record's g1 and g3 narrowings are not restated.

## Witnesses
The scene is a two-lane eastbound carriageway. A two-wheeler straddles the lane line at 2 m/s past a car queued at rest.

| witness | scene | verdict |
|---|---|---|
| forbid | car queued in the north lane | violated |
| permit | motorcycle at 10 m/s wholly in the south lane overtakes a car at 5 m/s in the north lane | compliant |
| idle | bicycle subject (see below) | not applicable |
| blind | forbid scene with st.lane_adjacency masked | unknown |
| branch_1 | motorcycle that is also an emergency vehicle | not applicable |
| branch_2 | motorcycle alone, straddling the line | compliant |
| branch_3 (added) | car queued in the south lane, so the other `rel_occupies b` disjunct is used | violated |
| branch_4 (added) | moped subject | violated |

## Deviation from the planned narrative (idle)
The `idle` plan has a passenger car (`ru.motor_vehicle`) as the subject. Under the run's reading, `ru.motor_vehicle` is **unresolved** for `DEF-NRS-484A-135::motorcycle`. So a car's membership in that class is unknown, never false, and the rule would report unknown instead of not applicable. The idle witness therefore uses a bicycle, which is decidedly neither a motorcycle nor a moped. This is recorded as a doubt in `node_report.json`.

## Why I finished
The gate returned OK, and the only open question (the idle narrative) is recorded for review.
