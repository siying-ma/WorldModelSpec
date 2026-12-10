# NRS_484B_477_2 — result

**Final verdict: OK** (29 witnesses, composes nothing)

## Gate runs
1. `DECLARATION_MISMATCH`: `purposes []` did not match the node's `['standing_or_parking']`. I added `purposes := [.standingOrParking]`.
2. `WITNESS_FAIL`: in branches 7–10 (the police officer), lane 10 named intersection 20 as the one it enters, but those scenes did not contain region 20, so the adapter could not produce the trace. I added the far intersection to those scenes.
3. `OK`.

## How the rule is written
- **Class (f1, f3):** `ru_subject s ∧ ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- **Applicability (f4, f5):** s occupies some `alley`, and s occupies some `driveway_or_alley_entrance` whose kind is `driveway`, `private_road` or `property` (`alley` is excluded, as the record says). The `private` attribute is not read, because the text says "any".
- **Obligation (f2):** the rule is met when s is not at rest (`drv_motion_at_rest`, p.halt_speed_tolerance) or when one of these exceptions holds:
  - **(a) Conflict with other traffic:** another road user is in s's path ahead (`drv_interaction_in_path_ahead`) with `rel_surface_gap` ≤ p.queue_standstill_gap. Or it approaches s within p.conflict_horizon (`prim_closest_approach_within`) and the closest-approach distance is below p.conflict_clearance.
  - **(b) Police officer:** a `human_direction` device with role police_officer and indication stop governs a `travel_region` that s occupies.
  - **(c) Traffic-control device:** a `stop_sign`, or a `traffic_signal` showing circular_red, flashing_red or red_arrow (in any of the four directions), governs a `travel_region` c that s occupies. Carrier c must enter an `intersection` x that s does not occupy. s must also be within p.stop_point_tolerance (`st_region_geometry_distance`) of x, or of a `stop_line` or `crosswalk` that marks c's entrance (`st_entrance_of`).

## Choices the node left open
- I put `ru_subject` into the class formula, next to the aggregate.
- For red_arrow, I wrote one disjunct for each arrow direction.
- In (b) and (c), the device quantifier is outermost. A scene with no devices therefore decides the exception false.
- In (c), I did not add the `st.lane_enters` guard for choosing the carrier ("a lane, or another kind of carrier only where no occupied lane enters"). The exception allows any occupied carrier that enters an intersection, as the record's obligation text says. This is recorded as a doubt in `node_report.json`.
- I declared no narrowings: every choice above stays within the record's own wording.

## Why I finished
The gate returned OK, with every planned witness plus 23 branch witnesses that exercise each limb of the three halt exceptions.
