# LVMC_11_40_120 — task result

**Final verdict: OK** (12 witnesses, 15 names, composes nothing).

## Gate runs
1. `UNUSED_CLAIM`: I ran the gate by mistake on the skeleton files before editing them. The harness did not count this run because the files matched the skeletons.
2. `VACUOUS`: no witness had an intersection, so the intersection leaf did no work. The device, code, bicycle-aggregate and conditions leaves inside the obligation's `usable` were also unexercised. I added three witnesses:
   - `branch_6` (violated): the rider is in a bicycle lane that a barricade closes, while a separate open path is at hand.
   - `branch_7` (violated): the same situation, but a `bicycles_prohibited` sign closes the lane.
   - `branch_8` (not_applicable): the rider is inside an intersection on the roadway.
3. `OK`.

## Rule as written
- **Class:** `ru_aggregate` over the three admitted ids, joined by `or`.
- **Applicability:**
  - the rider is not `drv_motion_at_rest` (p.halt_speed_tolerance);
  - the rider occupies no intersection;
  - the rider occupies some roadway `r`, which lies on a highway `h` (st_on_way);
  - some bicycle lane or path `b` also lies on `h`, and `b` is usable.
- **Usable(b):**
  - `st_region_geometry_distance s b ≤ p.bicycle_path_reach`;
  - no temporary traffic control device governs `b` with `prim_conditions_hold`;
  - no regulatory sign governs `b` with `prim_conditions_hold` and a code of closed_to_traffic, bicycle_ebike_escooter_prohibited, or (for a bicycle subject) bicycles_prohibited;
  - not `drv_motion_moves_against_carrier s b` (p.halt_speed_tolerance, p.following_heading_tolerance).
- **Obligation:** the applicability's whole selection again (roadway `r`, highway `h`, usable `b`), and the rider occupies `b`.

## Choices the node left open
- **Conditions on the barricade:** I applied `prim_conditions_hold` to the temporary traffic control device as well as to the regulatory sign, because the record's sentence groups both under "governs b with its conditions holding". As a result, a barricade whose `conditions` field is not recorded leaves the applicability unknown. I raised this as a doubt in `node_report.json`.
- **Witness layout:** the bicycle lane lies inside the roadway polygon. This lets a rider in the lane occupy both the roadway and the lane, so the `permit` witness is engaged and compliant.
- **Narrowings:** I added none of my own.

## Why I finished
The gate returned OK, and every planned scenario plus the added branches holds its expected verdict.
