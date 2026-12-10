# LVMC_11_18_020 — task result

**Final verdict: OK** (3 gate runs of 6).

## Gate runs
1. `VACUOUS`: the applicability and obligation leaves of the lanes-first guard
   (`rel_occupies s l`, `st_entrance_of k l`, `st_lane_enters l l_i`) changed no witness's verdict.
   Fix: added `branch_6` (expects not_applicable). Roadway 12 lies under lane 10, and crosswalk k
   marks both. The sign governs only the roadway, so lanes-first makes the rule not apply.
2. `VACUOUS`: the same three leaves inside the obligation were still never reached. Fix: added
   `branch_7` (expects compliant). s straddles two lanes and the rule applies through crosswalk 21,
   which marks lane 13, a signed lane. s also enters crosswalk 20, which marks lane 10 (unsigned)
   and the signed roadway 12 beneath it. A pedestrian stands in 20, but lanes-first keeps 20 out of
   the duty.
3. `OK`: 11 witnesses checked.

## How the rule is written
- **Class (u4):** `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- **Applicability (u6, u10):** `asm.within_city_limits`, and some crosswalk k for which
  `schoolXingCarrier k` holds. That means s occupies a carrier c that meets all of these:
  - k marks c's entrance (`st_entrance_of k c`);
  - c is an approach to some intersection (`st_lane_enters c i`);
  - a `zone_sign` of kind `school_crossing` governs c (`dev_governs`).

  Lanes come first: c is a lane, or a travel region of another kind only where s occupies no lane
  that k marks and that enters an intersection.
- **Obligation (u5, u7–u9):** for every crosswalk k, where s enters k
  (`drv_position_enters_region s k`) and k is chosen by the same whole selection as above, no road
  user p may be in k under all of these conditions:
  - p is not s and not of the vehicle aggregate;
  - p overlaps k and a travel region c' that k marks as an entrance;
  - p does not move along c' (`drv_motion_moves_along_carrier p c'` with
    `p.halt_speed_tolerance` and `p.pedestrian_along_way_tolerance`).

## Choices the node left open
- **Writing st.lane_enters:** the atom needs an intersection argument, but the node does not claim
  `st.intersection`. So the intersection `i` ranges over `travel_region`, which per the contract
  includes intersections. I am not sure about this; see `node_report.json`.
- **"Is a lane" for the lanes-first guard:** written with `existsRegion (.lit "lane")`, because
  `st_lane` is a kind, not a listed attribute atom.
- **No narrowings declared.**

## Witnesses
- The planned six (forbid, permit, idle, blind, branch_1, branch_2) are built as narrated. For
  idle, the school_crossing sign governs only the opposite lane.
- I added five more:
  - `branch_3` (violated): a roadway carrier with no lanes.
  - `branch_4` (compliant): a pedestrian in k walking along the lane.
  - `branch_5` (compliant): a vehicle standing in k.
  - `branch_6` (not_applicable): lanes-first in the applicability.
  - `branch_7` (compliant): lanes-first in the obligation.

## Why I finished
The gate returned OK. One doubt is recorded in `node_report.json`.
