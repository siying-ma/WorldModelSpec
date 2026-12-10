# NRS_484B_503 — task result

**Final verdict: OK** (16 witnesses, 26 names, composes nothing). Two gate runs were used; a third attempt was refused by the shell hook before the gate ran, because I added a pipe to the command by mistake.

## Gate runs
1. `WITNESS_FAIL`: `blind` came out unknown with the reason `sampling_gap:within`, not because `kin.speed` was masked. The long-halt traces were sampled every 40 s. Core treats a 60 s window ahead (`p.door_open_passenger_time`) as adequately sampled only when consecutive samples are at most 30 s apart (`Foundations/Temporal.lean`). **Change:** the long-halt traces (forbid, blind, idle, purpose pair, branch_1) now have 5 scenes, 20 s apart.
2. `OK`.

## How the rule is written
- **Class (d3):** `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- **Applicability (d1, d7, d8):** `ru_subject s`, the assumption `asm.passenger_loading_zone_hours_in_effect`, and some `curb_zone` z with `st_curb_zone_kind z passenger_loading` and `rel_occupies s z`.
- **Obligation:** `¬at_rest ∨ loading ∨ conflict ∨ police ∨ device`.
  - `loading` (d5/d6, meets_duty): `within .time p.door_open_passenger_time s (sig_door_open s)` and `sinceRise at_rest ≤ p.door_open_passenger_time`.
  - `conflict`: another road user o (`¬same s o`) that is either:
    - `in_path_ahead s o` with a surface gap of at most `p.queue_standstill_gap`, or
    - `closest_approach_within` with a closest-approach distance below `p.conflict_clearance`, both over `p.conflict_horizon`.
  - `police`: a `human_direction` device (police_officer, stop) governing a `travel_region` that s occupies.
  - `device`: a `travel_region` c that s occupies, where:
    - c enters an intersection x that s does not occupy;
    - s is within `p.stop_point_tolerance` of x, or of a stop line or crosswalk marking c (`st_entrance_of`);
    - c is governed by a stop sign, or by a traffic signal showing circular_red, flashing_red or red_arrow(any direction).
- `purposes := [.standingOrParking]` comes from the node's `purposes`; the skeleton did not have it.

## Choices the node left open
- **`red_arrow`:** written as the four directed spellings `red_arrow(left|right|straight|u_turn)`. They count as one enumeration leaf.
- **Approach carrier:** c ranges over `travel_region` as the record states, with no guard on which carrier counts. `st.lane_enters` says a roadway is an approach carrier only where no occupied lane enters the intersection, but the node claims no `st.lane` atom, so I could not write that guard. I recorded this as a doubt in `node_report.json`.
- **Halt-exception carrier:** read existentially. Any approach carrier with a stop indication excuses the halt.
- No narrowings were declared.

## Witnesses added beyond the plan
These branch witnesses exercise each leaf:

| Witness | Scene | Expected |
|---|---|---|
| branch_1 | door open, but the halt is longer than 60 s | violated |
| branch_2 | another vehicle at rest 2 m ahead in s's path | compliant |
| branch_3 | that vehicle 10.5 m ahead | violated |
| branch_4 | a vehicle passing 2 m to the side, reaching closest approach within 3 s | compliant |
| branch_5 | the same, 4 m to the side | violated |
| branch_6 | the same, but 100 m behind | violated |
| branch_7 | a police officer's stop direction | compliant |
| branch_8 | a stop sign, with a stop line 2.5 m ahead | compliant |
| branch_9 | a circular_red signal, with a crosswalk 2.5 m ahead | compliant |
| branch_10 | a flashing_red signal, with the intersection 1.5 m ahead and no mark | compliant |

## Why I finished
The gate returned OK on the rule as the node maps it. One doubt is left open and is recorded in `node_report.json`.
