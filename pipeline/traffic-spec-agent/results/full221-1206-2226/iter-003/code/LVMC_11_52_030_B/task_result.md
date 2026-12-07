# LVMC_11_52_030_B — task result

**Final verdict: OK** (9 witnesses, 10 names, composes nothing).

## Gate runs
1. `DECLARATION_MISMATCH` — `purposes [] ≠ ['standing_or_parking']`. The skeleton had no `purposes` field; I added `purposes := [.standingOrParking]`.
2. `OK`.

## Rule
- Class: `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- Applicability (s2/s3/s4): there is a `curb_zone` region `z` with `rel_occupies s z` and `st_curb_zone_colour z yellow`.
- Obligation (s1 duty, with the s7/s8 meets_duty exception beside it):
  `¬ drv_motion_standing(s; p.halt_speed_tolerance) ∨ (ru_aggregate s "DEF-LVMC-11-02-140::taxicab" ∧ ∀ zone_sign d. (kind d = parking_restricted ∧ ∃ travel_region r. dev_governs d r ∧ rel_occupies s r) → prim_conditions_hold d s)`.
- s5/s6 are residues and are not written. No narrowings of my own: the record fixes every reading.

## Witnesses
Geometry: an eastbound lane, a yellow curb zone (white in `idle`) on its south edge, and a car whose footprint overlaps both. A parking_restricted zone sign posts weekday hours 07:00–18:00, and the civil time is Monday 20:00. The planned witnesses are built as narrated. I added one: `branch_3` (violated), a trailer standing during the posted hours. The sign's conditions hold, but the trailer is outside the taxicab aggregate, so the taxicab exception fails on membership. This is the only scene where the taxicab leaf is decided.

## Choices left open
- Doors are stated as `some []` (closed) wherever the narrative says closed. In `blind` the field is `none`, and the manifest also masks `sig.door_open`.
- The zone sign's legend is read and recorded as weekday hours.

## Doubt (written to node_report.json)
- s8: with no parking_restricted sign, the "every sign" reading is vacuously true. A taxicab standing in a yellow zone with no accompanying sign would then meet the exception, or under this run's reading come out unknown, since the taxicab aggregate is unresolved for every class. Whether "in accordance with the conditions and times posted on an accompanying sign" requires such a sign to exist is for the reviewer.

## Why I finished
The gate returned OK.
