# NRS_484B_253_o1 — task result

**Final verdict: OK** (10 witnesses, 14 names, composes NRS_484B_413_2)

## Gate runs

| # | counted | verdict | what changed after it |
|---|---|---|---|
| 0a–0c | no (files identical to the skeletons; runs issued by mistake while exploring) | CHECK_FAIL: composition `NRS_484B_413_2` not read | — |
| 1 | yes | WITNESS_FAIL: branch_1, branch_3, branch_5 unknown for `sampling_gap:heading_since`; the permits case's `positive` control had no witness | The run's reviewed `p.heading_since_step_carla_scene_graph` is shorter than the 0.1 s scene spacing I used, so NRS_484B_413_2's heading change since entry was undecided. I resampled every witness at 20 ms, recomputing positions and path lengths as speed × dt and building the turns from exact unit headings (the rational parametrisation of the circle). |
| 2 | yes | OK | I added the span-by-span reading to the rule header (a comment only). |
| 3 | yes | OK | — |

## How the rule is written
- **Class:** `ru_aggregate(s, DEF-NRS-484A-320::vehicle)`.
- **Applicability:** some intersection `x` with `rel_occupies(s,x)` and `intent int.left_turn(s,x)`, and `s` moving (`not drv_motion_at_rest(s, p.halt_speed_tolerance)`).
- **Obligation:** for every intersection `x` with the same selection: `duty or exception`.
  - **Duty (ob1, std1, c2, std2):** there is no subject carrier `c` and no opposing hazard `u` in conflict with `s` (`prim_closest_approach_within` and `prim_closest_approach_distance < p.conflict_clearance`).
    - The subject's carrier `c` is a travel region with `st_lane_enters(c,x)` that `s` occupied outside `x` before its latest entry.
    - An opposing hazard `u` is a vehicle other than `s`. Its own carrier `c2` enters `x`, and `u` either occupies `c2` now outside `x` or occupied it before its latest entry. The dot product of the two carriers' `st_lane_direction` is below `-p.oncoming_heading_tolerance`. `u` is within `x`, or its `st_region_geometry_distance` to `x` is at most `kin_speed(u) × p.yield_critical_gap`.
  - **Exception (y + sg + ref, meets_duty, written beside the duty):** `since(within x and moving, within x and moving and no opposing hazard and signalled)` and `since(occ(s,x) and rule 413_2, enters_region(s,x) and rule 413_2)`.
    - "Signalled" means `s` showed `sig_turn_indicator` left or `sig_hand_signal` left at some observation since `drv_position_enters_region(s,c)` for its carrier `c`.
- **Case `left_turn_after_yielding` (permits, mm):** `shown` is `s` within an intersection and moving. `when` is the selection plus the exception.
- **Narrowings:** none.

## Choices the node left open
- **Carrier in "signalled":** I read it existentially, meaning the carrier through which `s` entered `x`. The duty and the no-hazard limb read every carrier of `s`. This is noted as a doubt in `node_report.json`.
- **"Once":** written as `since(tt, φ)`.
- **The two "approached through a carrier" readings:** for both `s` and `u`, written as one `since(occ(·,x), occ(·,c) and not occ(·,x))`. This covers "occupies it now outside x" and "occupied it at the observation before its latest entry, within x since".

## Witnesses
The geometry is described in the witness header.
- **forbid, blind, branch_1/2/4/5/6:** `s` drives straight north through `x`, and the conflict with `v` is head-on with the two cars 2 m apart laterally. In the forbid narrative `s` "moves into its turn"; my witness keeps `s` straight, because the duty does not depend on that.
- **permit:** `s` makes a 90° left turn.
- **branch_3:** `s` swerves 90° left and then back right inside `x`. NRS_484B_413_2 is violated at the turn because its signal window is not covered before the entry. `v` then meets `s` head-on.
- **branch_5 and branch_6 (my additions):** branch_5 shows the arm-signal limb (compliant). In branch_6 the left indicator is on, but `v` is a hazard throughout, so the no-hazard limb decides (violated).

## Why I finished
The gate returned OK on the final files, and the budget was not exhausted (3 of 6 counted runs used). One doubt is left open and recorded in `node_report.json`.
