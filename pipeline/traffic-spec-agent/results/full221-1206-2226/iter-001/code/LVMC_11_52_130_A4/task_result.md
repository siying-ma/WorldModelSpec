# LVMC_11_52_130_A4 — task result

**Final verdict: OK** (gate run 2 of 6): 23 witnesses, 36 names, composes nothing.
The gate also printed this note: "reported, not judged: 13 witness(es) not decided with the run's library as the rule-set members". See the doubt below.

## Gate runs
1. `WITNESS_FAIL`: every witness failed because the hydrant was a `Build.point` with no boundary. Where occupancy is observed, every structure needs a polygon. Fix: I made the hydrant a 0.3 m square that keeps its reference point. I also moved the "band" placement from a centre of 7.25 m to 7.5 m, so it stays clearly between 15 ft and 20 ft against the new outline (5.38 m).
2. `OK`.

(One shell call was refused by the hook before it ran: I added an extra argument by mistake. It was not a gate run.)

## How the rule is written
- **Class of `s`:** `ru_subject s ∧ ru_aggregate s "DEF-NRS-484A-320::vehicle"` (spans a1/a3).
- **Obligation (a2):** `¬(drv_motion_at_rest s ∨ drv_motion_standing s)`, both called with `p.halt_speed_tolerance`.
- **Applicability:** `hydrantNear ∧ ¬a4 ∧ ¬a5 ∧ ¬a6`.
  - **p1/p6/p9:** `∃ fire_hydrant h. dist(s,h) ≤ cond(parallelHere, 15 ft, 20 ft)`.
  - **p5:** `parallelHere = ¬(angleHere ∨ noParkingHere)`. This is the record's complement reading.
  - **p7:** a parking space that `s` occupies, governed by an `angle_parking` sign (`dev_governs_parking_space`) or with `angle_marking` true.
  - **p8:** either a `no_parking`, `no_standing` or `no_stopping` sign whose conditions hold for `s` (`prim_conditions_hold`) and that governs a travel region `s` occupies, or a curb zone `s` occupies with kind `no_parking`, `no_stopping` or `fire_lane`, or colour `red`.
  - **a4:** another road user `o` (`¬same o s`) of `DEF-NRS-484A-285::traffic`, occupying a `highway` region, in `s`'s path ahead (`drv_interaction_in_path_ahead s o`), with `rel_surface_gap s o ≤ p.queue_standstill_gap`.
  - **a5:** `requiredBy .halt "s"`.
  - **a6:** three limbs:
    - (i) a `police_officer` human direction whose indication is `stop` and that governs a travel region `s` occupies.
    - (ii) a stop sign, or a traffic signal showing `circular_red`, `flashing_red` or `red_arrow(·)`, that governs a carrier `c` that `s` occupies. In addition, `s` must be within `p.stop_point_tolerance` of a stop line or crosswalk recorded as marking `c`'s entrance. Where neither marks it, `s` must instead be within that tolerance of the intersection `c` enters (`st_lane_enters`), with `s` not occupying that intersection.
    - (iii) a railway signal or gate whose lights are `flashing` or whose gate is `lowering` or `down`, governing a travel region `s` occupies, with `s` occupying no `railway_crossing`.
- `purposes := [.standingOrParking]`. Narrowings: none. Every reading above is the record's own.

## Choices the node left open
- **Logical form:** how the a6 limbs share structure. Stop sign and red signal share one "halt place" formula, because the record gives the same place reading for both. This is only how the formula is arranged; it does not change the reading.
- **Signal indications:** "a red_arrow" is written as the four arrow directions in one disjunction of the same atom.

## Witnesses
These are the 11 planned scenarios plus `branch_6`–`branch_17`, so that every leaf is exercised:

| Witness | Scene | Expected |
|---|---|---|
| `branch_6` | angle-marked space | violated |
| `branch_7` | `no_parking` curb zone | violated |
| `branch_8` | red curb zone | violated |
| `branch_9` | stop sign, `s` at the stop line | n/a |
| `branch_10` | red signal, `s` at the crosswalk | n/a |
| `branch_11` | stop sign, no marks, `s` near the intersection | n/a |
| `branch_12` | stop line far behind `s`, `s` near the intersection | violated |
| `branch_13` | as `branch_12` with a crosswalk | violated |
| `branch_14` | railway lights flashing | n/a |
| `branch_15` | railway gate down | n/a |
| `branch_16` | `s` on the level crossing | violated |
| `branch_17` | a member rule requires the halt | n/a |

Each witness gives `requiredBy` its own small member rules in `setMembers`: `haltNowhere` (a halt case that never holds), or `haltHere` in `branch_17`.

## Why I finished
The gate returned OK. One doubt remains about how a5 behaves with the run's real library; I recorded it in `node_report.json`.
