# NRS_484B_607_1c — task result

**Final verdict: OK** (14 witnesses, 18 names, composes nothing)

## Gate runs
1. `OK`: the first run. Nothing changed after it.

## The rule as written
- **Class (s2):** `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- **Applicability:**
  - **s3 exception (`lifts_duty`):** written negated. It holds where some `human_direction` device of role `police_officer` governs (`dev_governs`) a `travel_region` that s occupies.
  - **s1, approaching an incident:** some road user e other than s with `drv_interaction_ahead_within_travel_time(s, e; p.incident_approach_time)`. In addition, a `travel_region` that s occupies and one that e occupies both lie on one `highway` region (`st_on_way`).
  - **e is a traffic incident** under one of these:
    - **(a) s7–s9:** an authorized emergency vehicle at rest, with a red, flashing, front-facing lamp lit.
    - **(b) s10:** a tow car at rest, with an amber flashing lamp or a blue steady lamp lit.
    - **(h) s12, which also carries s11:** a vehicle that is at rest or slower than the flow, with an amber flashing lamp lit. "Slower than the flow" means some flow member exists, and e's speed is below the median speed of the flow members minus `p.traffic_flow_speed_shortfall`.
    - **(j) s13:** a vehicle with `ru_disabled`.
- **Obligation (s4/s5, surrogate):** s is at rest, or the following holds for every road user o other than s that is in s's path ahead:
  - `v·prt + v·v/(d+d) ≤ rel_surface_gap(s, o)`.
  - d is chosen with `Term.cond`: ice where `env_ice_or_snow` holds, else wet where `env_wet_road` holds, else dry.

## Choices the node left open
- **"Twice d":** written as `d + d`, because the node declares no literal 2.
- **Flow members:**
  - **Same filter twice:** the existence test and the median both use the same filter (`flowMember`), so they range over the same road users.
  - **The subject counts:** s itself can be a flow member if it meets the filter. This follows the record's "all such road users".
- **Parameter order for `rel_same_direction`:** written as `(e, x)`. The atom is symmetric, so the order does not change the result.
- **Narrowings:** none declared. No reading beyond the record's was chosen.

## Witnesses
- **Planned:** the six planned scenarios.
- **Added, so that every leaf moves some decided witness:**
  - **branch_3:** ice; violated.
  - **branch_4:** (a) emergency vehicle with a red lamp; violated.
  - **branch_5:** (b) tow car with a blue steady lamp; violated.
  - **branch_6:** (h) slower than the flow beside a faster car; violated.
  - **branch_7:** (h) car at rest with an amber lamp and no flow within reach; violated.
  - **branch_8:** (j) stalled car; violated.
  - **branch_9:** tow car at rest with no lamp lit; not applicable.
  - **branch_10:** s at rest within tolerance, with a car 5 cm ahead; compliant through the at-rest disjunct.

## Why I finished
The gate returned `OK` on the first run, with both files as they stand. No doubt about the node's mapping remains, so no `node_report.json` was written.
