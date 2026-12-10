# NRS_484B_557_o2 — task result

**Final verdict: OK** (gate run 1 of 6: `OK — 7 witnesses, 17 names, composes nothing`).

## Gate runs
1. OK — first full write of the rule and the witnesses. Nothing changed after it.

## How the rule is written
- Class (e4): `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- Applicability (e1, e2, e3, e6, e7): there is a `railway_crossing` region x with `st_railway_crossing_kind x railroad` that s enters (`drv_position_enters_region s x`). There is also a `travel_region` c that meets all of these:
  - s overlapped c at the observation before: `drv_position_leaves_region s c`, or `rel_occupies s c` and not `drv_position_enters_region s c`.
  - A `stop_sign` d governs c (`dev_governs d c`).
  - No `intersection` i exists with `st_lane_enters c i`.
  - `since (not far) stopInBand` holds. Here `far` means s is on c, x is ahead along c (`prim_region_offset_along s x c > 0`), and `st_region_geometry_distance s x > 50 ft`; this is the approach start. `stopInBand` means `drv_motion_at_rest s` (p.halt_speed_tolerance), s is on c, x is ahead along c, and the distance is within [15 ft, 50 ft]. The figures are the declared literals, written as `Units.feet 50` and `Units.feet 15`.
- Obligation (e8 surrogate): no road user r exists with `ru_rail_vehicle r`, `prim_closest_approach_within s r p.conflict_horizon` and `prim_closest_approach_distance s r p.conflict_horizon < p.conflict_clearance`.
- I declared no narrowings: every choice is the record's applicability and obligation as stated.

## Choices the node left open
- "Since the approach start, s has been at rest…" is read as: a stop in the band happened, and no approach-start observation came after it. Written with `since`, this is the same as the record's "last observation more than 50 ft away".
- "Recorded as entering no intersection" is written as "no intersection region i with `st_lane_enters c i`".

## Witnesses
- forbid: violated.
- permit: compliant, with no rail vehicle in the scene.
- idle: not applicable, because no device is present.
- blind: unknown, with `ru.rail_vehicle` masked.
- branch_1: violated. The lane runs through the crossing, so the "overlaps c and did not newly enter c" path is exercised.
- branch_2: not applicable. The car stops, rolls back past 50 ft, then enters without a second stop, so the approach start is exercised.
- branch_3: not applicable. The lane enters the intersection beyond the crossing, so the sign is the intersection's.

## Why I finished
The gate returned OK on the first run. I record one doubt in `node_report.json`: the no-intersection check is decided true when the scene contains no intersection at all.
