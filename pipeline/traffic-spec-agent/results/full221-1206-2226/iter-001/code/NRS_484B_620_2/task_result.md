# NRS_484B_620_2 — task result

**Final verdict: OK** (10 witnesses, 13 names, composes nothing; 1 narrowing declared by the coder). The gate was run 2 times out of a budget of 6.

## Gate runs
1. `VACUOUS`: obligation leaf `dev_governs b r` (the beacon's governance in the obligation) changed no decided witness. Every beacon in the witnesses governed the car's own lane. **Fix:** I added `branch_6` (violated). In it a dark beacon governs only the neighbouring lane 11, so the limit on the car's lane stays in effect.
2. `OK`.

## How the rule is written
- **Class:** `ru_aggregate s "DEF-NRS-484A-130::motor_vehicle"`.
- **Applicability:** it is the conjunction of three parts:
  - `ru_subject s`
  - `¬ asm.within_city_limits`
  - some `travel_region r` and some `speed_limit_sign d` such that:
    - `rel_occupies s r`
    - a `zone_sign z` governs `r`, with `dev_zone_sign_kind z speed_zone`
    - `dev_governs d r`
    - `d` is of kind maximum, structure_maximum or zone
    - every `speed_limit_beacon b` governing `r` is flashing
- **Obligation:** for every `travel_region r` and `speed_limit_sign d` that meet the same whole selection, `kin_speed s ≤ dev_speed_limit_sign_value d`.

## Choices the node left open
- **f8, beacon linkage** (declared as a `reading` narrowing): the ontology's beacon is "mounted with a speed sign", but no atom ties a beacon to a sign. I read a beacon as belonging to the speed limit sign that governs the same region. The limit is therefore in effect unless a beacon governing that region is not flashing; with no beacon it is in effect.
- **Zone sign `end` attribute:** the record does not mention it, so it is not read. Any `speed_zone` zone sign governing the region places it in the zone. Adding an exclusion the record does not state would break rule 3c.

## Witnesses
| Witness | Scene | Verdict |
|---|---|---|
| forbid | 25 m/s, limit 20 m/s | violated |
| permit | 18 m/s | compliant |
| idle | zone sign of kind `school` | not applicable |
| blind | `kin.speed` masked | unknown |
| branch_1 | declared within city limits | not applicable |
| branch_2 | dark beacon on the car's lane | not applicable |
| branch_3 | flashing beacon on the car's lane | violated |
| branch_4 | speed sign states a minimum | not applicable |
| branch_5 | both signs govern the neighbouring lane | not applicable |
| branch_6 | dark beacon on the neighbouring lane only | violated |

## Why I finished
The gate returned OK. Two doubts remain open and are recorded in `node_report.json`.
