# NRS_484B_633_2 — task result

**Final verdict: OK** (10 witnesses, 1 coder narrowing, composes nothing).

## Gate runs
1. `VACUOUS`: the beacon leaves in the obligation (`dev_governs b r` and `dev_speed_limit_beacon_flashing b`) moved no witness, because the obligation only reads them where the applicability already holds through some sign.
   Fix: I added `branch_5` and `branch_6`. In both, the car straddles two lanes on the bridge. Lane 102 has a 50 mph structure maximum and no beacon. Lane 103 has a 25 mph structure maximum and a beacon. The car does 35 mph. With the beacon dark the verdict is compliant; with it flashing the verdict is violated.
2. `OK`.

## How the rule is written
- **Class (t3):** `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- **Applicability (t1, t4, t6–t8):**
  - `ru_subject s`;
  - some `elevated_structure` `e` that `s` occupies and that `st_on_way` places on some `highway` `h`;
  - some `travel_region` `r` that `s` occupies, governed by a `speed_limit_sign` `d` of kind `structure_maximum` whose limit is in effect.
- **Obligation (t5):** for every travel region `r` and every speed limit sign `d` chosen the same way as in the applicability (rule 3c), `kin_speed s ≤ dev_speed_limit_sign_value d`.
- **t2 ("to drive"):** I wrote it through `kin_speed` in the obligation only. The record's applicability statement names no condition on motion.

## Choices the node left open
- **Beacon reading (t5), declared as a `reading` narrowing:** a sign's limit counts as in effect at `r` when every `speed_limit_beacon` governing `r` is flashing. With no beacon governing `r`, the posted limit is in effect. No atom ties a beacon to one particular sign, so the rule uses the beacon that governs the same region. I also recorded this as a doubt in `node_report.json`.

## Witnesses
- **Planned:** forbid (violated), permit (compliant), idle (not applicable; the sign is of kind `maximum`), blind (unknown; `kin.speed` masked).
- **Branches:**
  - branch_1: the beacon is dark, so the rule does not apply (n/a).
  - branch_2: the bridge is recorded on no highway (n/a).
  - branch_3: the car is on the governed lane but short of the bridge (n/a).
  - branch_4: the road user is a bicycle (n/a).
  - branch_5 / branch_6: the straddling pair described above (compliant / violated).

## Why I finished
The gate returned `OK` on the second run, using 2 of the 6 runs in the budget.
