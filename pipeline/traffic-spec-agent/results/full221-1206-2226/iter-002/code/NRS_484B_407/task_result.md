# NRS_484B_407 — task result

**Final verdict: OK** (10 witnesses, composes nothing).

## Gate runs
1. Skeleton files unchanged → `UNUSED_CLAIM` (uncounted baseline run).
2. Rule and witnesses written → **OK**.

## The rule
- Class (s1): `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- Applicability: `onceWithin .time p.u_turn_window s (U ∧ ((s3 ∨ s4) ∧ s5))`, with
  - U (under way): `|kin_yaw_rate s| > p.yaw_rate_resolution`;
  - s3: `st_curvature s > p.curvature_resolution`;
  - s4: `∃ c : crest, st_region_geometry_distance s c ≤ p.crest_vicinity_reach`;
  - s5: `∃ r : roadway, rel_occupies s r ∧ st_sight_distance r < 500 ft` (`Units.feet 500`).
  s3, s4 and s5 are all `some_moment`, joined so that one common observation must hold them.
- Obligation (s2): `¬ rises (drv_motion_turns_to_opposite_direction s [p.u_turn_window, p.u_turn_heading_min])`.

## Choices left open
None beyond the record: no narrowing of my own. The record's s5 observable reading
(perception) is the plan's and is not restated.

## Witnesses
The vehicle is observed every 1 s. It approaches eastbound, then turns left at 18 deg/s for 10 s on a
half circle of about 10 m radius and drives off westbound. Headings are written as non-unit direction
vectors, so every observation with a yaw rate changes its heading, as the trace lint requires.
`occasion_s3_outside` and `occasion_s5_outside` set `window` to the turn's instants. They keep the
curve, or the low-sight region, more than 20 s before the recognition.

## Doubt (also in node_report.json)
The under-way element reads only s's yaw rate. Any yaw in the 20 s before the recognition therefore
counts as part of the turn, including road-following yaw on a curve before the reversal began. A
reviewer should decide whether this matches "from the observation at which the windowed heading
change began to accumulate".

## Why I finished
The gate returned OK.
