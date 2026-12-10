# LVMC_11_60_030_A1 — task result

**Final verdict: OK** (7 witnesses, 7 names, composes nothing)

## Gate runs
1. `OK`. This was the first and only run, using the files as first written.

## How the rule is written
- Class of `s` (a1): `ru_aggregate s "DEF-NRS-484A-030::bus"`.
- Applicability:
  - not `ru_aggregate s "DEF-LVMC-11-02-150::tour_bus"` (a2)
  - ∧ `ru_aggregate s "DEF-NRS-484A-320::vehicle"` (a4)
  - ∧ ∃ `highway` h with `rel_occupies s h` (a5)
  - ∧ `asm.within_city_limits` (a6)
- Obligation:
  - the duty: `¬ drv_motion_standing s [p.halt_speed_tolerance]` (a3)
  - ∨ ∃ `curb_zone` z with `rel_occupies s z` ∧ (`st_curb_zone_kind z bus_stop` ∨ `st_curb_zone_kind z bus_stand`) (a7/a9, meets_duty)
  - ∨ ∃ `travel_region` r with `rel_occupies s r` ∧ `fact.route_terminus_at_region [s, r]` (a8, meets_duty)
- `purposes := [.standingOrParking]`. The node declares this purpose, and the paired purpose witnesses need it.

## Choices left open
None beyond the record. No narrowing is declared.

## Witnesses
- **Geometry:** a highway with one eastbound lane, and a bus_stop curb zone along the lane at x 40–60 m.
- **Positions:** for the curb-zone case (`permit`) the bus is centred at x = 50 m, so it overlaps the curb zone. Everywhere else it sits at x = 10–15 m, clear of the zone.
- **Doors:** observed closed.
- **Terminus fact:** declared false for the bus and the lane, except in `branch_1`, where it is declared true.
- **Tour bus:** `idle` adds `tourOrShuttleBus` to the bus's classes.
- **Blind:** `blind` masks `sig.door_open`.
- **Move:** `purpose_..._move` moves the bus at 6 m/s.

## Why I finished
The gate returned OK on the first run, and I have no doubts about the record's mapping.
