# LVMC_11_60_020 — task result

**Final verdict: OK** (15 witnesses, 20 names, composes nothing)

## Gate runs
1. `DECLARATION_MISMATCH` — `purposes [] ≠ ['standing_or_parking']`. The skeleton had no `purposes` field; added `purposes := [.standingOrParking]`.
2. `OK`.

## How the rule is written
- Class of `s`: `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- Applicability: `ru_subject s ∧ (busLimb ∨ taxiLimb)`.
  - busLimb: some `curb_zone` z that s occupies, with `st_curb_zone_kind z bus_stop`, and `¬ ru_aggregate s "DEF-NRS-484A-030::bus"` (s5, s8, s4 lifts_duty).
  - taxiLimb: the same with `taxicab_stand` and `¬ ru_aggregate s "DEF-LVMC-11-02-140::taxicab"` (s7, s8, s6 lifts_duty).
- Obligation (s2): `¬ standing ∧ (¬ at_rest ∨ conflictAhead ∨ directed)`.
  - standing = `drv_motion_standing s [p.halt_speed_tolerance]`; at_rest = `drv_motion_at_rest s [p.halt_speed_tolerance]`.
  - conflictAhead: some road user u that is not s, with `drv_interaction_in_path_ahead s u` and `rel_surface_gap s u` (distance, no component) ≤ `p.queue_standstill_gap`.
  - directed: some `travel_region` r that s occupies and that is governed (`dev_governs`) by a `human_direction` (role police_officer, indication stop), a `traffic_signal` showing circular_red, red_arrow(left/right/straight/u_turn) or flashing_red, a `stop_sign`, or a `railway_signal_or_gate` with lights flashing or gate lowering/down.

## Choices the node left open
- "red_arrow of any direction" is written as the four `red_arrow(<dir>)` spellings joined by `or`. This is how the enumeration spells it, so it is not a narrowing.
- The surface gap is read as the plain distance between the bodies, not as a longitudinal component. That matches the record's "the gap between the bodies".
- No narrowings were declared: nothing was read more narrowly than the record states.

## Witnesses
These are the nine planned witnesses plus six more that exercise each part of the exception:
- `branch_4`: police officer showing stop.
- `branch_5`: red signal.
- `branch_6`: stop sign.
- `branch_7`: railway lights flashing, gate up.
- `branch_8`: railway gate down, lights dark.
- `branch_9`: another vehicle in the path 9 m ahead, which is more than the gap limit, so the rule is violated.

## Note
Under this reading, `DEF-LVMC-11-02-140::taxicab` includes no class and leaves every motor-vehicle class unresolved. So the taxicab-stand limb is unknown for any motor vehicle and is decided only for classes the reading excludes, such as a trailer (`branch_1`). The record states this explicitly, and the rule follows it.

## Why I finished
The gate returned OK.
