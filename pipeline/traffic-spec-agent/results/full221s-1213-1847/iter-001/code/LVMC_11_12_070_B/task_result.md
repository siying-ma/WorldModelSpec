# LVMC_11_12_070_B — task result

**Final verdict: OK** (7 witnesses, 13 names, composes nothing). The header-comment edit made after the last gate run changes only a comment.

## Gate runs
1. **VACUOUS.** Six lanes-first guard leaves did nothing in any witness: `rel_occupies`/`st_lane_enters` on `l_s` (applicability and obligation) and on `l_u` (obligation). Every planned witness already gave its expected verdict.
   - Fix: added `branch_3` (violated). Both approaches are roadway segments recorded as entering x. Each vehicle's body overlaps an exit lane recorded as entering no intersection, and a lane of m entering x exists elsewhere (stop signs on R_m and N_m). With this scene the result depends on each guard leaf.
2. **OK.**

## Choices
- **Applicability (b6):** some intersection x, and an approach carrier `c_s` of s into x lying on a highway h with `drv_road_priority_way_at x h`.
  - Lanes first: a lane s occupies that enters x; or a `travel_region` that enters x while no lane s occupies enters x.
- **Obligation:** for every intersection x selected the same way (the selection is written out again), `s` must not enter x (`drv_position_enters_region`) if some `u` ≠ s exists such that:
  - u is a vehicle (aggregate);
  - u's carrier c into x lies on no priority highway;
  - `since(stayed, halt)` holds;
  - u is not at rest now;
  - the closest approach falls within the horizon, at a distance below the clearance.
- **u's lanes-first guard** is read at the halt observation, inside the `since`.
- **A travel-region carrier is never x itself** (`.not (.same c x)`). An intersection is not an approach carrier into itself, and `st_lane_enters` reads no lane info on it, so without this an occupied x would make the result unknown. No narrowing is declared; this is recorded as a doubt in `node_report.json`.
- **Witness windows** cover the whole trace.

## Why I finished
The gate returned OK.
