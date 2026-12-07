# drv.road.priority_way_at — task result

**Final verdict: OK** (3 witnesses, 6 names, reads 9 atoms)

## Gate runs
1. `OK`. This was the first run, made after writing the body and the witnesses. Nothing changed after it.

## Body
`xOnH ∧ someApproachOfH ∧ noApproachOfHYields ∧ someOtherApproachYields`:
- **x lies on h:** `st_intersection x ∧ st_highway h ∧ st_on_way x h`.
- **An approach c into x:** `st_travel_region c ∧ ¬ st_intersection c ∧ st_lane_enters c x`. An approach of h also has `st_on_way c h`.
- **Some approach of h enters x:** `∃ a : travel_region. approachOfH a`.
- **No approach of h is yield-controlled:** `∀ b : travel_region. approachOfH b → ¬ drv_road_yield_controlled_carrier b`.
- **Some other approach is yield-controlled:** `∃ o : travel_region. approach o ∧ ¬ st_on_way o h ∧ drv_road_yield_controlled_carrier o`.

`dev.governs` is read only through the accepted concept `drv.road.yield_controlled_carrier`, which the body calls.

## Choices the record left open
None. The record spells out how far each quantifier reaches: travel regions other than an intersection that enter x. Each quantifier ranges over kind `travel_region` and is anchored to x through `st_lane_enters c x`. No narrowings were declared.

## Witnesses
- **Setting:** a crossroads with intersection 100. It lies on the main street h (101) and on a side street (102), and each way has two approach lanes that enter 100. There are no road users.
- **holds:** stop signs govern only the side-street lanes.
- **fails:** an all-way stop, with stop signs on all four lanes.
- **blind:** a single stop sign whose governed regions are unobserved (`governsObserved := false`), with `dev.governs` masked.

## Why I finished
The gate returned OK on the first run.
