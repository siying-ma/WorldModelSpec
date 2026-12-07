# NRS_484B_560_7a — task result

## Final verdict
**OK** (gate run 1 of 6): 13 witnesses, 21 names, composes nothing.

## Gate runs
1. `OK`. After it I edited only the rule's header comment, recording how each span is written. No formula changed.

## Rule as written
- **Class (z2):** `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- **Applicability (z4, z11):** there is a region `r` of kind `railway_crossing` where `st_railway_crossing_kind r railroad` holds and `since (st_region_geometry_distance s r < Units.feet 15) (rel_occupies s r)` holds. In words: s overlapped the crossing at some observation, and the distance between its body and the crossing has stayed under 15 ft since. That means s is on the crossing and has not yet completely crossed it.
- **Obligation (z5, z6, z7, z9):** `(at_rest ∧ (queuedAhead ∨ throttle > p.throttle_resolution)) → (conflict ∨ policeStop ∨ deviceStop)`.
  - **queuedAhead:** a road user of traffic, other than s, that is in s's path ahead (`drv_interaction_in_path_ahead`), with a surface gap of at most `p.queue_standstill_gap`.
  - **conflict:** a road user of traffic, other than s, where `prim_closest_approach_within` holds within `p.conflict_horizon` and `prim_closest_approach_distance` is under `p.conflict_clearance`.
  - **policeStop:** a `human_direction` device with role `police_officer` and indication `stop` that governs a `travel_region` s occupies.
  - **deviceStop:** `drv_position_halted_short_of_entrance_mark s c x` holds, with `x` ranging over intersections and `c` over travel regions, and `c` is governed by either:
    - a stop sign, or
    - a traffic signal showing `circular_red`, `red_arrow(left/right/straight/u_turn)` or `flashing_red`.

## Choices the node left open
- **Which observation counts as "distance zero" in the `since`:** I used `rel_occupies s r`, the atom z4 claims for the footprint first overlapping the crossing. When the footprint overlaps, the ground distance is zero, so this is the same condition. I declared no narrowing; it is the record's reading.
- **Kind of the carrier `c` in the device excuse:** I quantified it over `travel_region`, the kind the record claims. The concept itself requires `c` to enter `x`.
- **Witnesses:** besides the six planned ones, I added `branch_3` to `branch_9` so that every leaf is exercised:
  - `branch_3`: a car ahead but beyond the standstill gap → compliant
  - `branch_4`: a car close by but not in s's path → compliant
  - `branch_5`: a car closing on s from behind (conflict) → compliant
  - `branch_6`: an oncoming car passing 3.5 m to the side, so no conflict → violated
  - `branch_7`: stop sign at the lane's entrance mark 3.75 m ahead → compliant
  - `branch_8`: red signal → compliant
  - `branch_9`: green signal → violated
- **The 15 ft bound in `permit`:** the car comes to rest behind a queued car with its rear 20 ft past the crossing. This shows the rule stops applying once the car has completely crossed.

## Why I finished
The gate returned OK. The rule writes each element of the record with only the names it claims, and I found no defect in the node.
