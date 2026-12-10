# LVMC_11_60_030_A4 — task result

**Final verdict: OK** (8 witnesses, 15 names, composes nothing)

## Gate runs
1. `DECLARATION_MISMATCH` — `purposes [] ≠ the node's ['standing_or_parking']`. The skeleton had left `purposes` out. I added `purposes := [.standingOrParking]`.
2. `OK`.

## How the rule is written
- **Class of `s`** (c1, c9): `ru_aggregate s "DEF-NRS-484A-030::bus"`.
- **Applicability**:
  - c2: `¬ ru_aggregate s tour_bus`.
  - c12 "such vehicle": `ru_aggregate s vehicle`. It sits in the applicability because the record's applicability text puts it there.
  - c6/c7: some `highway` region that `s` occupies, plus `asm.within_city_limits`.
  - c10: `drv_motion_at_rest s (p.halt_speed_tolerance)`.
  - c11: `sig_door_open s`, meaning any door, with no side given.
  - Place (c3/c4 or c5): either
    - some `curb_zone` that `s` occupies, of kind bus_stop, bus_stand or passenger_loading; or
    - some `travel_region` that `s` occupies where `fact.route_terminus_at_region [s, r]` is declared.
- **Obligation**, which must meet both parts:
  - **Curb distance:** some highway `h` that `s` occupies has some `road_edge e` with `st_on_way e h` where:
    - `prim_region_lateral_offset s e < 0`, i.e. the curb is on the right; and
    - `2·(−offset) − width ≤ 18 in + 18 in`. This is the record's "|offset| less half the width at most 18 in", written without a bare factor-2 literal. `kin_extent "width"` reads the full width.
  - **Parallel to the curb:** for every lane `l` that `s` occupies, `|heading·dir(l)| ≥ p.curb_parallel_heading_tolerance`.
- **Choices the node left open:**
  - Any open door counts for c11; I did not require the curb-side door. This follows the record's "a door of the halted bus open".
  - I wrote the halving of the width as a doubling of both sides of the comparison.
  - I added no narrowings of my own.

## Witnesses
- The scene is a highway; an eastbound lane at y ∈ [0, 4]; a road-edge strip at y ∈ [−1, 0]; and a bus_stop curb zone at x ∈ [0, 30], y ∈ [0, 3]. The bus is 2.5 m wide.
- **forbid** and **purpose_standing_or_parking_halt**: the right side of the bus is 1.2 m from the curb. Expected and got violated.
- **permit**: 0.25 m from the curb. Expected and got compliant.
- **idle**: the bus moves at 8 m/s with its doors closed. Expected and got not applicable.
- **blind**: `st.region_geometry` is masked. Expected and got unknown.
- **branch_1**: 0.197 m from the curb, but the heading is (15/17, 8/17), about 28° off the lane. Expected and got violated.
- **branch_2**: there is no curb zone, and the route-terminus fact is declared for the lane. Expected and got violated. This one exercises the c5 limb.
- **purpose_standing_or_parking_move**: the same place, moving at 3 m/s. Expected and got not applicable.

## Open doubts (also in node_report.json)
- **c12, parallel clause:** the record says "for every lane s occupies", which I wrote as a `forallRegion lane`. If the bus occupies no lane, this clause holds automatically.
- **c12, `st.region_geometry`:** this atom is read only through the primitive's boundary read. The gate accepted it as used.

## Why I finished
The gate returned `OK` on the second run, and the rule writes the node as mapped.
