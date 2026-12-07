# NRS_484B_507_1 — task result

**Final verdict: OK** (gate run 1 of 6: `OK — 18 witnesses, 29 names, composes nothing`).

## Gate runs
1. `OK`. This was the first and only run, so nothing changed after it.

## How the rule is written
- **Class of s:** `ru_subject s ∧ ru_aggregate s "DEF-NRS-484A-320::vehicle"` (spans a1, a3, b1).
- **Applicability:** two parts.
  - Spans a8/b4: some `curb_zone` z of curb kind `freight_loading` that s occupies.
  - Span a9: every `zone_sign` of kind `parking_restricted`, with end not set, that governs a `travel_region` s occupies has `prim_conditions_hold d s`. When no such sign is present, the implication holds vacuously, so the zone is in effect at all hours.
- **Obligation:** `¬at_rest ∨ (i) ∨ (ii) ∨ (iii)`.
  - **Door open during the current halt:** `since atRest (until atRest (atRest ∧ sig_door_open s))`. The door may be open at an observation before or after the judged one, as long as s stays at rest in between. This uses one door leaf.
  - **(i) Materials:** `fact.carrying_materials_trip s`, a door open during the current halt, and `sinceRise atRest ≤ p.commercial_loading_dwell_time`.
  - **(ii) Passengers:** a door open during the current halt, `sinceRise atRest ≤ p.door_open_passenger_time`, and no interfering vehicle. An interfering vehicle is some m ≠ s that:
    - is in the motor_vehicle aggregate and has `fact.carrying_materials_trip` declared;
    - is outside a freight zone z that s occupies (the applicability's selection of z is written again);
    - has s in its path ahead (`drv_interaction_in_path_ahead m s`);
    - is within reach: `rel_surface_gap(m, s) ≤ p.loading_zone_approach_reach`.
  - **(iii) The exceptions to "stop", read for the whole compound:**
    - (a) Queue: some o ≠ s is in s's path ahead with `rel_surface_gap ≤ p.queue_standstill_gap`. Or conflict: `prim_closest_approach_within` and `prim_closest_approach_distance < p.conflict_clearance`, both over `p.conflict_horizon`.
    - (b) Police: a `human_direction` with role police_officer and indication stop governs a travel region s occupies.
    - (c) Devices, either of two cases:
      - For some travel region c and intersection x, `drv_position_halted_short_of_entrance_mark(s, c, x)` holds, and c is governed by a stop_sign or by a traffic_signal showing circular_red, flashing_red or red_arrow (any direction).
      - Or a railway signal or gate with lights flashing, or gate lowering, down or raising, governs a travel region s occupies.
- I added `purposes := [.standingOrParking]` from the node's `purposes`.

## Choices the node left open
- **Carrier c in (iii)(c):** it ranges over `travel_region`, the kinds a device can govern. The concept itself decides which region is an approach into x. I did not declare a narrowing.
- **Red arrow:** the record says `red_arrow` with no direction, so all four `red_arrow(dir)` spellings are tested.
- **Witness extras:** I added `branch_6` to `branch_12` so every leaf is exercised: queue, closest approach, police officer, stop sign, traffic signal, railway lights, and railway gate.
- **Witness timing:** s is at rest from the first observation. Each witness's window is the whole trace, so the time since s came to rest is measured from the start of the recording.

## Why I finished
The gate returned `OK` on the first run. I have no open doubts about the record's mapping, so I wrote no `node_report.json`.
