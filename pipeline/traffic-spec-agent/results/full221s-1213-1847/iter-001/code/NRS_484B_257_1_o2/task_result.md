# NRS_484B_257_1_o2 — task result

**Final verdict: OK** (17 witnesses, 18 names, composes nothing).

## Gate runs
1. **VACUOUS.** The obligation's copies of the lanes-first carrier guard (`¬∃ lane l (occ who l ∧ st_lane_enters l x)`)
   changed no witness's result: for `s` (the restated selection of `x`), for `v` in limb (a), and for `v` in limb (b).
   No witness had a road user approaching through a carrier that is not a lane. **Change:** the roadway world
   (branch_6, branch_7) now has hW, gS and gN as roadway segments entering x and hE as a lane entering x. Lanes 43 and 44,
   recorded as entering no intersection, lie over gS and hW, and `s` and `v` occupy them. Each guard leaf now decides
   these violated witnesses.
2. **OK.**

## The rule
- Class: `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- Applicability: not (s01) [`s` is traffic (DEF-NRS-484A-285::traffic) and some travel region `s` occupies is governed by
  a `human_direction` device with role `police_officer`], and some intersection `x` with:
  - `s` occupies `x` (s12);
  - `.since (occ s x) (approach)`, where the approach is an approach carrier into `x` governed by a stop or yield sign,
    lanes first (s04);
  - not `drv_control_stop_go_signal_operating x` (s02);
  - some highway `h` with `drv_road_priority_way_at x h` (s04).
- Obligation: `conflictSituation → drv_motion_at_rest s p.halt_speed_tolerance`. `conflictSituation` restates the whole
  selection of `x` and `h` (rule 3c, with the s02 exception included because it speaks of `x`), and requires some vehicle
  `v ≠ s` in one of two limbs:
  - (a) `v` occupies `x` since it occupied an approach carrier into `x` lying on `h`, and the closest approach is within
    `p.conflict_horizon` at a centre distance below `p.conflict_clearance`;
  - (b) `v` occupies an approach carrier into `x` on `h`, does not occupy `x`, and the closest approach is within
    `p.yield_critical_gap` at a centre distance below `p.conflict_clearance`.
- Case `through_vehicle_conflict` (requires halt): `shown` = at rest, `when` = `conflictSituation`.
- Purpose: `deviceInstruction`.

## Choices the node left open
- **Carriers of the through vehicle `v`.** The record says "lanes first" only for `s`. I applied the same guard to `v`
  because the `st.lane_enters` contract requires it of any rule that ranges a carrier over `st.travel_region`. I also
  excluded intersections from the non-lane carriers (`¬ st_intersection c`), because an intersection is never an approach.
- **s01 "traffic"**: written as the traffic aggregate of `s` itself, conjoined with the police direction, as the element says.
- The closest-approach primitives take `[s, v]`; they are symmetric.
- No narrowings declared.

## Witnesses
Three instants, 200 ms apart. Intersection x is the square [-4, 4] × [-4, 4]; h runs east–west and g north–south. `s`
heads north out of gS and straddles gS and x at the first instant.
- Limb (a): `v` drives east at 10 m/s, from straddling hW and x into x. These scenes are the halt, drive and creep
  witnesses, branch_1, the two purpose witnesses, and branches 3–6 and 8.
- Limb (b): `v` drives east at 15 m/s on hW and stays out of x. These scenes are forbid, blind, branch_2 and branch_7.

The halt, drive and creep traces differ only in `s`'s motion, and the case holds at every instant in all three.

Extra branches:
- branch_3: a police officer directs traffic in x → not applicable.
- branch_4: a signal showing circular red governs gS → not applicable.
- branch_5: yield signs instead of stop signs → violated.
- branch_6 / branch_7: roadway-segment approaches → violated.
- branch_8: s's lane is ungoverned and only the roadway beneath it carries a sign → not applicable.

The clearance (2.5 m) is smaller than half-length plus half-width (3 m), so the bodies in conflict scenes overlap
geometrically. This does not affect the gate: the primitives read centres only.

## Why I finished
The gate returned OK on run 2 of 6. The one doubt left open is recorded in `node_report.json`.
