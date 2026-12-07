# LVMC_11_52_130_A2 — task result

**Final verdict: OK** (gate run 1 of 6).

## Gate runs
1. `OK` — 16 witnesses, 28 names, composes nothing. The gate also said: "reported, not judged: 7 witness(es) not decided with the run's library as the rule-set members". It reports this and does not judge it.

## How the rule is written
- Class of `s`: `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- Applicability: `ru_subject s`, and some curb zone of kind `fire_lane` that `s` occupies (p1). Then the three `lifts_duty` exceptions, each negated:
  - **a4:** some road user `o` other than `s`, in the traffic aggregate, occupying a highway region, with `drv_interaction_in_path_ahead s o`, and the surface-gap distance ≤ `p.queue_standstill_gap`.
  - **a5:** `requiredBy .halt "s"`.
  - **a6**, three limbs:
    - (i) a `police_officer` directing `stop` who governs a travel region `s` occupies.
    - (ii) an occupied carrier `c` governed by a stop sign, or by a signal showing `circular_red`, `flashing_red` or `red_arrow(*)`. There must also be an intersection `i` that `c` enters and `s` does not occupy. `s` must be within `p.stop_point_tolerance` of a stop line or crosswalk recorded as marking `c`'s entrance. If no stop line or crosswalk marks it, `s` must be within that tolerance of `i`.
    - (iii) a railway signal or gate with lights `flashing`, or gate `lowering`/`down`, that governs an occupied travel region, with `s` occupying no railway crossing.
- Obligation: `¬at_rest s ∧ ¬standing s`, both with `p.halt_speed_tolerance`.
- `purposes := [.standingOrParking]`. No narrowings declared.

## Choices the node left open
- **"Not in that intersection" (a6 ii):** I apply this to every place limb, not only the no-mark limb, because the record's applicability sentence says so. The intersection is fixed through the carrier (`st_lane_enters c i`), as the `st.entrance_of` contract requires.
- **`red_arrow`:** written as one disjunct per arrow direction.
- **Railway crossing (a6 iii):** no claimed atom ties a crossing to the device, so the condition is "`s` occupies no railway crossing".
- **Set members in the witnesses:** one small member rule. A vehicle is required to halt where a flagger directing stop governs a travel region it occupies. `branch_3` exercises a5 with it: a flagger is not a police officer, so a6 (i) does not hold there.
- **Extra witnesses:**
  - `branch_3` covers a5.
  - `branch_4` to `branch_6` cover the stop line, crosswalk and no-mark limbs.
  - `branch_7` and `branch_8` (violated) have a recorded mark too far away.
  - `branch_9` and `branch_10` cover railway lights flashing and gate down.

## Why I finished
The gate returned OK on the first run. I wrote `node_report.json` for the doubts on a5 and a6 that are still open.
