# LVMC_11_52_130_A1 — task result

**Final verdict: OK** (gate run 1 of 6)

## Gate runs
1. **OK**: 32 witnesses, 40 names, composes LVMC_11_52_130_A3. The gate also reported, without judging it: "1 witness(es) not decided with the run's library as the rule-set members". This is expected. `requiredBy` is checked against each witness's own `setMembers`, and some witness is not decided when the run's library is used for the set instead.

No edits were made after run 1.

## How the rule is written
- **Class (s3):** `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- **Applicability:** the conjunction of:
  - `ru_subject s` (s1)
  - a restriction in force at s's place (s9/s10/s12–s14). This holds when any of these is true:
    - a regulatory sign with code no_stopping, no_standing, no_parking or parking_permitted;
    - a zone sign of kind parking_restricted.
    
    Either sign must have its conditions holding for s (`prim_conditions_hold`) and must govern a travel region that s's footprint overlaps.
    - Or s overlaps a curb zone of any of the nine kinds the record lists.
  - `¬ruleApplies LVMC_11_52_130_A3 {s↦s}` (s8)
  - not (s is an official vehicle of kind postal and `fact.on_official_business` holds for s) (s15/s16)
  - not (some road user b ≠ s, in the traffic aggregate, lies in s's path ahead (`drv_interaction_in_path_ahead`) with `rel_surface_gap(s,b) ≤ p.queue_standstill_gap`) (s4)
  - `¬requiredBy halt s` (s5)
  - not directed (s6). "Directed" means either:
    - a police officer's `stop` governs a travel region s occupies; or
    - a travel region c that s occupies is governed by a stop sign, a signal head showing circular_red, red_arrow(any) or flashing_red, or a railway signal or gate with lights flashing or the gate lowering or down. In addition, s's body must be within `p.stop_point_tolerance` (`st_region_geometry_distance`) of a stop line or crosswalk marking c's entrance (`st_entrance_of`), or of the intersection c enters (`st_lane_enters`), or, for a railway device, of a railway crossing.
- **Obligation:** the record's four restrictions, joined by "and". Each implication repeats the whole selection of the posting from the applicability.
  1. A no_stopping sign, or a no_stopping or fire_lane curb zone, implies s is not at rest.
  2. A no_standing or no_parking sign, or a no_parking curb zone, implies s is not standing.
  3. For every parking_restricted zone sign or parking_permitted regulatory sign that is in force: whenever s is at rest, `sinceRise(at_rest) ≤ dev_zone_sign_duration_limit(d)`.
  4. Purposes:
     - passenger_loading or freight_loading: s is not standing;
     - bus_stop: s is not at rest, or it is `ru_bus` or `ru_transit_bus`;
     - taxicab_stand: s is not at rest, or it is `ru_taxicab`;
     - tour_bus_loading: s is not at rest, or it is `ru_tour_or_shuttle_bus`;
     - restricted_parking with no governing parking_restricted zone sign: `definedWhen (¬standing) tt`. That is met where s is not standing and unknown where it is.
- **Purposes:** `purposes := [.standingOrParking]`, taken from the record (the skeleton left it out).
- **Narrowings:** none declared.

## Choices the node left open
- **The railway crossing in s6:** I read it as an extra halt place for railway devices only. Railway devices can also use the stop-line, crosswalk and intersection marks. This is recorded as a doubt.
- **The period limit (s13):** the only claimed atom gives unknown when a legend states no duration, where the record says "no restriction". This is recorded as a doubt.
- **Zone-sign end attribute:** it is not claimed, so it is not read. This is recorded as a doubt.

## Witnesses
These are the 11 planned witnesses plus 21 extra branches:
- regulatory no_stopping, no_parking and parking_permitted signs
- loading, bus stop, taxicab stand and tour-bus zones, each with and without the class the zone serves
- restricted_parking, both moving and signed
- the conflict-ahead exception
- a flagger's stop, through `requiredBy` with a small set member in the witness
- a police officer
- a stop sign at a stop line
- a red signal at a crosswalk
- a stop sign at the intersection edge
- a railway device with flashing lights, and one with the gate down
- the A3 composition applying (highway plus a red no_stopping curb)

## Why I finished
The gate returned OK on the first run. The doubts I could not settle are in `node_report.json`.
