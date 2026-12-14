# NRS_484B_503 — task result

**Final verdict: OK** (13 witnesses, 20 names, composes nothing)

## Gate runs
1. `BUILD_FAIL` — the witness file wrote speeds as the bare numeral `0`, which is not a `Q`. Fixed by adding `def still : Q := Q.zero` and using it.
2. `OK`.

(One mistaken shell call with extra arguments was refused by the hook before it ran; it used no gate run.)

## How the rule is written
- Class of `s`: `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- Applicability: `ru_subject s`, and some `curb_zone` region `z` with `rel_occupies s z` and `st_curb_zone_kind z passenger_loading`, and `asm.passenger_loading_zone_hours_in_effect`.
- Obligation: `not at_rest(s)` OR any one of these:
  - **Loading passengers (s5, meets_duty):** s is at rest, `sig_door_open s` (any side), and `sinceRise at_rest ≤ p.door_open_passenger_time`.
  - **Avoiding conflict:** some road user `o ≠ s` either
    - lies in s's path ahead (`drv_interaction_in_path_ahead`) with `rel_surface_gap` (distance) ≤ `p.queue_standstill_gap`, or
    - satisfies `prim_closest_approach_within` with horizon `p.conflict_horizon`, with `prim_closest_approach_distance` < `p.conflict_clearance`.
  - **Complying with directions:** a device that governs a `travel_region` that s occupies, and is one of these:
    - a `human_direction` device with role police_officer and indication stop;
    - a `stop_sign`;
    - a `traffic_signal` showing circular_red, flashing_red or red_arrow(left/right/straight/u_turn).
- `purposes := [.standingOrParking]`, as the node declares. `narrowings := []`.

## Choices the node left open
- **Red arrow direction.** The record says "red_arrow" with no direction, so I wrote all four directions. I did not narrow it. This is recorded as a doubt in `node_report.json`.
- **"Expeditious" timing.** I read it with `Term.sinceRise` of at-rest. This counts the time from the start of the halt; where s is at rest from the first observation, it counts from the start of the recording. The gate accepted this as the use of `kin.time`.
- **Door side.** I used the one-argument `sig_door_open s` (any door open), which fits "either side" in the record.

## Witnesses
The planned witnesses are `forbid`, `permit`, `idle`, `blind`, `branch_1` (queue) and the pair `purpose_standing_or_parking_halt` / `purpose_standing_or_parking_move`. I added these branches:

| Witness | Scene | Expected |
|---|---|---|
| `branch_2` | a car closes on s from behind | compliant |
| `branch_3` | a police officer directs s to stop | compliant |
| `branch_4` | a stop sign governs s's lane | compliant |
| `branch_5` | the signal shows circular red | compliant |
| `branch_6` | s's door is open for 90 s, longer than `p.door_open_passenger_time` | violated |
| `branch_7` | a car passes s 4 m to the side, so the closest approach stays above the clearance | violated |

## Why I finished
The gate returned OK, and I found no defect in the node.
