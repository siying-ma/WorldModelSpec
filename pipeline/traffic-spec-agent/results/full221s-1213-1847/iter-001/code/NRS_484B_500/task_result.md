# NRS_484B_500 — task result

**Final verdict: OK** (18 witnesses, 27 names, composes nothing), after 2 of 6 gate runs.

## Gate runs
1. `CHECK_FAIL` — `st_lane_enters` was read on a carrier quantified over `travel_region` with no lane-first guard (st.lane_enters contract).
   Change: the device-halt exception now takes approach carriers lane first. It is written as two disjuncts: a `lane` c that s occupies and that enters i; or a `travel_region` c that s occupies and that enters i, where no `lane` that s occupies enters i. I added two witnesses for this: `branch_11` (roadway approach segment with no lane, compliant) and `branch_12` (a stop sign governs the roadway beneath an ungoverned occupied approach lane, violated).
2. `OK`.

## How the rule is written
- **s2 (class):** `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- **s1:** `ru_subject s` in the applicability.
- **t1 + t2 (applicability):** some `zone_sign` z of kind `hazardous_place`, not `dev_zone_sign_end`, with `prim_conditions_hold z s`, governs a `travel_region` r that s occupies.
- **o1 (obligation):** the rule is met when s is not `drv_motion_at_rest(s; p.halt_speed_tolerance)`, or when any one of these holds:
  - **Conflict with traffic:** some o ≠ s of `DEF-NRS-484A-285::traffic`, where either:
    - `drv_interaction_in_path_ahead(s,o)` holds and `rel_surface_gap(s,o) ≤ p.queue_standstill_gap`; or
    - the closest approach is within `p.conflict_horizon` and its distance is `< p.conflict_clearance`.
  - **Police direction:** a `police_officer` direction with indication `stop` governs a travel region s occupies.
  - **Halting device at an approach:** s occupies an approach carrier c (taken lane first) that enters an intersection i, and s does not occupy i. A stop sign, or a signal showing `circular_red` / `flashing_red` / `circular_yellow` / `red_arrow(any dir)`, governs c. s is within `p.stop_point_tolerance` of one of:
    - a stop line recorded as marking c's entrance;
    - a crosswalk recorded as marking c's entrance;
    - i itself, where every stop line and crosswalk is observed not to mark c.
- `purposes := [.standingOrParking]`, as the node declares.

## Choices the node left open
- `red_arrow` has no direction in the record, so it is spelled once per `ArrowDir`. Together these count as one leaf.
- Approach carriers are taken lane first, as the st.lane_enters contract requires; the gate demanded this guard. I declared no narrowing.

## Witnesses
| Witness | Expected | What it exercises |
|---|---|---|
| forbid | violated | s at rest on the governed lane |
| permit | compliant | s moving through the place |
| idle | n/a | a school zone sign governs s's lane; the hazardous sign governs the neighbouring lane |
| blind | unknown | `kin.speed` masked |
| branch_1 | compliant | queued behind a halted car 2 m ahead |
| branch_2 | compliant | closing car behind |
| branch_3 | compliant | police officer directing stop |
| branch_4 | compliant | stop sign, s at the stop line |
| branch_5 | compliant | red signal, s at the crosswalk |
| branch_6 | compliant | stop sign, no marks, s near the intersection |
| branch_7 | violated | stop line marks the lane, s 8.5 m past it |
| branch_8 | violated | crosswalk marks the lane, s 8.5 m past it |
| branch_9 | n/a | sign's conditions do not hold |
| branch_10 | n/a | the sign is a zone-end sign |
| branch_11 | compliant | roadway approach segment |
| branch_12 | violated | lane decides over the roadway beneath it |
| purpose_standing_or_parking_halt | violated | purpose pair: halted |
| purpose_standing_or_parking_move | compliant | purpose pair: moving |

## Why I finished
The gate returned OK and I have no open doubt about the node's mapping.
