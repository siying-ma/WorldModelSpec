# LVMC_11_52_030_A — task result

**Final verdict: OK** (17 witnesses, 25 names, composes nothing). The last edit only touched the rule's header comment, so the harness's own re-run should give the same verdict.

## Gate runs
1. (uncounted, skeleton as written) DECLARATION_MISMATCH: `purposes [] ≠ ['standing_or_parking']`. I added `purposes := [.standingOrParking]` and wrote the class, applicability, obligation and all witnesses.
2. **OK.** After that I changed only the rule's header comment, to document how each span is written.

## How the rule is written
- Class: `ru_aggregate(s, "DEF-NRS-484A-320::vehicle")`.
- Applicability: some `curb_zone` z with `st_curb_zone`, colour `red`, and `rel_occupies(s, z)`.
- Obligation: for every `curb_zone` z with that same selection, the vehicle is either not at rest (`drv_motion_at_rest`, `p.halt_speed_tolerance`) or one of these holds:
  - (i) at rest, not `drv_motion_standing`, and either:
    - a conflict: some other road user (`¬same`) with `prim_closest_approach_within` and a `prim_closest_approach_distance` below `p.conflict_clearance`, or
    - a directed halt: a `travel_region` the vehicle occupies is governed (`dev_governs`) by a police officer directing stop, a signal head showing `circular_red`/`flashing_red`, or a stop sign.
  - (ii) a tour bus, shuttle bus or limo aggregate member at a `tour_bus_loading` zone, at rest no more than 30 min (`sinceRise(at_rest)`), with `since at_rest (at_rest ∧ sig_door_open)`.
  - (iii) the same for an rtc_bus at a `bus_stop` zone.
  - (iv) an `ru_official_vehicle` of kind `armored_car`, or an `ru_emergency_vehicle`, at rest on z, with `fact.business_call_at_region [s, z]`.
  - (v) a `mail_drop_box` obstruction within `p.mail_drop_box_reach` by `st_region_geometry_distance`, at rest no more than `p.mail_deposit_stop_time`.
- `meets_duty` exceptions sit in the obligation beside the duty, as the record classes them.

## Choices the node left open
- "A door open since it came to rest" is written with `since`, so the door must have been open during the current halt.
- `st.travel_region` and `st.obstruction` are each read through their region-quantifier kind. `st_obstruction`/`st_curb_zone` atoms are also conjoined.
- No narrowings declared: every choice falls within the record's own reading.

## Witnesses
These are the 10 planned witnesses plus `branch_5` to `branch_11`:
- `branch_5`: conflict with another car.
- `branch_6`: police officer directing stop.
- `branch_7`: red signal.
- `branch_8`: stop sign.
- `branch_9`: RTC bus at a bus stop.
- `branch_10`: emergency vehicle with the fact declared.
- `branch_11`: limousine at a tour-bus loading zone.

## Open doubt (also in node_report.json)
- g12/g16/g24: the time at rest is `sinceRise(at_rest)`. When the recording opens with the vehicle already at rest, this counts from the first observation. A halt that began before the recording is therefore under-counted, and the 30-minute and deposit-time limits read compliant. The node declares no history bound.

## Why I finished
The gate returned OK, and every planned scenario passes with its planned verdict.
