# NRS_484B_270_2a_o2 — task result

**Final verdict: OK** (7 witnesses, 10 names, composes nothing). Gate runs used: 2 of 6.

## Gate runs
1. **VACUOUS**: three leaves were never exercised. They were the `rel_longitudinal_overlap ≤ 0` comparison (A9) in the applicability and in the obligation, and the `rel_surface_gap ≥ kin_speed·p.lane_change_critical_gap` comparison (A10) in the obligation. Both sit under `forallUser o (o ≠ s ∧ o occupies Ll → …)`, so they only matter when someone is in the left lane. No violated witness had anyone there. In branch_1 the truck makes both the availability and the safety test fail at once, so neither one alone decides the verdict.
   Change: added `branch_3` (violated). It is forbid plus a car in the left lane 60 m ahead of s at s's speed: overlap about −56 m and surface gap about 56 m against the 30 m bound. The left lane is still available and safe, and s stays in the cyclist's lane.
2. **OK**.

## How the rule is written
- Class of s (A4): `ru_aggregate s "DEF-NRS-484A-130::motor_vehicle"`.
- Applicability: there is some road user b with `b ≠ s` and one of the three A2 aggregates (a disjunction of `ru_aggregate`). For b:
  - b is moving: `¬drv_motion_at_rest b` (p.halt_speed_tolerance).
  - b is heading the same way: `rel_same_direction s b` (p.following_heading_tolerance).
  - s is passing b: `drv_interaction_passes_alongside s b` (p.following_heading_tolerance, p.halt_speed_tolerance).
  - There is a lane L with `rel_occupies b L` and `st_lane_adjacency L count > 1`. The literal is written `.lit (Q.ofInt 1) .count`, because no `Units` constructor exists for count.
  - L has a lane Ll with `st_lane_adjacency L left Ll` that is **available**: every o ≠ s occupying Ll has `rel_longitudinal_overlap s o ≤ 0`.
  - Ll is **reasonably safe**: every o ≠ s occupying Ll has `rel_surface_gap s o` (the distance form, two arguments) `≥ kin_speed s × p.lane_change_critical_gap`.
- Obligation: for every b and every lane L, if the whole selection above holds (b, L, and Ll with availability and safety, restated per rule 3c), then `¬rel_occupies s L`.

## Choices the node left open
- `rel_surface_gap` is read as the distance between the bodies (the two-argument measure), not its longitudinal or lateral component. The convention says "surface gap … shorter than", so the distance is the reading.
- "Available" and "reasonably safe" are each a separate universal over the road users occupying Ll, with s excluded by `¬same o s`.
- No narrowings were declared. The A8 reading ("s does not occupy L") is the record's own.

## Witnesses
The road has two eastbound lanes: lane 10 on the right (ordinal 2 of 2) and lane 11 on the left (ordinal 1 of 2). There are four observations, 1 s apart.
- s is a car at 15 m/s. The cyclist rides at 6 m/s in the right lane. They are abreast only at k = 2.
- **forbid** (violated): s stays in the right lane.
- **permit** (compliant): s is in the right lane at k = 0 and in the left lane from k = 1 on.
- **idle** (not applicable): s passes a slower car instead of a cyclist.
- **blind** (unknown): forbid, with `st.lane_adjacency` masked.
- **branch_1** (not applicable): a truck in the left lane is abreast of s.
- **branch_2** (not applicable): a car in the left lane is 10 m behind s at 25 m/s; the gap is about 10.1 m against 30 m.
- **branch_3** (violated): described above.

## Why I finished
The gate returned OK. The rule writes each span as the node maps it, and no doubt about the mapping is left, so there is no `node_report.json`.
