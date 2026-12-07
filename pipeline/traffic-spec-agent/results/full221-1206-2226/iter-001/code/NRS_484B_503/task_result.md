# NRS_484B_503 — task result

**Final verdict: OK** (16 witnesses, 29 names, composes nothing).

## Gate runs
1. Skeleton, uncounted: `DECLARATION_MISMATCH`, because `purposes` was `[]` and the node declares `standing_or_parking`. After this run I set `purposes := [.standingOrParking]` and wrote the formulas and witnesses.
2. `OK`.

## How the rule is written
- **Class (z1, z3):** `ru_subject s` ∧ `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- **Applicability (z7, z8):** two conditions must both hold:
  - s's footprint overlaps (`rel_occupies`) some `curb_zone` z of kind `passenger_loading`.
  - The zone's regulations are in effect. Every `zone_sign` d of kind `parking_restricted` with its end not set that governs a `travel_region` s overlaps must have `prim_conditions_hold d s`. When no such sign governs, this holds vacuously, so the zone applies at all hours.
- **Obligation (z2, z5, z6):** s complies if any of these holds: `¬ at_rest`, an excepted halt, or an expeditious loading.
  - **Excepted halts:**
    - (a) **Conflict:** some other road user o is either:
      - in s's path ahead (`drv_interaction_in_path_ahead s o`) with `rel_surface_gap s o ≤ p.queue_standstill_gap`, or
      - approaching s within `p.conflict_horizon` (`prim_closest_approach_within`), with `prim_closest_approach_distance < p.conflict_clearance`.
    - (b) **Police officer:** a `human_direction` device with role `police_officer` and indication `stop` governs a travel region s overlaps.
    - (c) **Traffic-control device:** either of these:
      - `drv_position_halted_short_of_entrance_mark s c x` holds for a travel region c and an intersection x, and c is governed by a `stop_sign` or by a `traffic_signal` showing `circular_red`, `red_arrow(any direction)` or `flashing_red`.
      - A `railway_signal_or_gate` with lights flashing, or with its gate lowering, down or raising, governs a travel region s overlaps.
  - **Expeditious loading (meets_duty, placed beside the duty):** both of these must hold:
    - A door of s is open at some observation of the current halt: `since at_rest (at_rest ∧ sig_door_open s)` ∨ `until at_rest (at_rest ∧ sig_door_open s)`.
    - `sinceRise at_rest ≤ p.door_open_passenger_time`.

## Choices the node left open
- **`red_arrow`:** the node names it without a direction, so I wrote all four arrow directions as disjuncts.
- **"Either side" door:** I used the side-free `sig_door_open s` (any door open).
- **"Current halt":** I wrote it with the non-strict past `since` and future `until` over `at_rest`. Together they cover the judged observation, earlier ones in the halt and later ones before s moves on.

None of these narrows the record, so I declared no narrowings.

## Witnesses
These are the planned witnesses plus seven extra branches that exercise every leaf:
- **branch_4:** police officer directing stop → compliant.
- **branch_5:** another vehicle closing on s from behind → compliant.
- **branch_6:** stop sign at the stopping place → compliant.
- **branch_7:** red signal at the stopping place → compliant.
- **branch_8:** railway lights flashing → compliant.
- **branch_9:** railway gate down → compliant.
- **branch_10:** zone sign whose hours hold → violated.

## Why I finished
The gate returned `OK` on its first counted run, and no doubt about the node's mapping is left open.
