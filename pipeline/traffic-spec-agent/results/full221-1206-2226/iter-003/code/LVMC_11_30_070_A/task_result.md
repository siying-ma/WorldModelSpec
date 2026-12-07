# LVMC_11_30_070_A — task result

**Final verdict: OK** (6 witnesses, 11 names, composes nothing)

## Gate runs
1. `BUILD_FAIL` — a missing closing parenthesis in the nested applicability formula (line 88).
   Fix: I split the formula into small definitions (`pairOnWay`, `noIntersectionBetween`,
   `signalsOperating`). The logic did not change.
2. `OK`.

## How the rule is written
- Class (d3): `ru_aggregate s "DEF-NRS-484A-165::pedestrian"`.
- Applicability (d1, d2, d4):
  - s occupies some lane l and no intersection.
  - Some highway h has l on it (`st_on_way l h`).
  - Two intersections x1 and x2 lie on h, with `prim_region_offset_along s x1 l > 0` and
    `prim_region_offset_along s x2 l < 0`.
  - No intersection x3 on h has an offset strictly between those of x2 and x1.
  - `drv_control_stop_go_signal_operating` holds for both x1 and x2.
  - s is crossing: it occupies some roadway, and for every lane k it occupies,
    `drv_motion_moves_along_carrier s k (p.halt_speed_tolerance, p.pedestrian_along_way_tolerance)`
    is false.
- Obligation (d5, meets_duty): s occupies some crosswalk. The record's applicability already
  requires crossing, so the bare duty "not cross" is false wherever the rule applies. The
  obligation is therefore the record's own: "s occupies a crosswalk".

## Choices left open
- None of my own. I added no narrowings. The record's d4 reading narrowing is the plan's and is
  not restated.

## Witnesses
- The way runs east–west, with intersection x2 at x ∈ [-60, -40] and x1 at x ∈ [40, 60].
  - An eastbound lane enters x1; a westbound lane enters x2.
  - One signal head governs each lane. Both are uncovered and operative, show circular_green, and
    direct no crosswalk (`governsCrossing := some []`).
  - The pedestrian is at x = 0 in the eastbound lane, walking north at 1.2 m/s.
- `permit` adds a marked crosswalk with `entranceObserved` set.
- `idle`: the head at x2 shows flashing_red.
- `blind`: `st.lane_enters` is masked.
- `branch_1`: the pedestrian walks east, along the lane.
- `branch_2`: intersection x3 sits at x ∈ [-10, 10] with no head, the lanes are split at it, and
  the pedestrian is at x = -25.

## Why I finished
The gate returned OK on run 2, with every planned witness passing at its planned verdict.
