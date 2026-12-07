# LVMC_11_16_030 — task result

**Final verdict: OK** (gate run 1 of 6).

## Gate runs
1. `OK` — 8 witnesses, 17 names, composes nothing. After this run I changed only the rule file's header comment, to record how each span is written. No formula changed.

## Rule as written
- Class (s5): `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- Applicability:
  - s2: some `railway_crossing` x and some `railway_track` t, both occupied by s.
  - s4, s6, s7: `since (dist(s,x) ≤ 100 ft ∨ occupies s x) (¬occupies s x ∧ dist(s,x) ≤ 100 ft ∧ (s6 ∨ s7))`.
    - s6: the `st_sight_distance` of a travel region s occupies is less than `st_region_geometry_distance s x`.
    - s7: `st_sight_along_way s t < 400 ft`.
  - Exceptions, both negated:
    - s8: a `railroad_flagger` governs a travel region s occupies.
    - s10, s9, s11: a `railway_signal_or_gate` device governs a travel region s occupies, and:
      - `env_visibility ≥ p` and the sight distance at s's place `≥ p` (the s9 operationalization);
      - its lights are dark, its gate is up or none, and its bell is silent.
- Obligation (s1): `kin_speed s ≤ 15 mph`.

## Choices the node left open
- **"s's place" (s6 and s9):** I read this as a travel region s occupies, bound by `existsRegion travel_region` and `rel_occupies`. The record names no region for it. This is the only kind I could use: the claimed names include `st.travel_region`, and `st.sight_distance` reads a region.
- **The s9 sight distance:** I used its own existential over the travel regions s occupies, separate from the region the device governs.
- **Narrowings:** none.

## Witnesses
All share one geometry: a northbound lane, a railroad track and the crossing where they overlap. s takes 4 observations, 15 m apart; it is outside 100 ft at the first, inside at the second and third, and on the crossing at the fourth.

| Witness | Scene | Expected |
|---|---|---|
| forbid | sight along the track 40 m; s at 15 m/s | violated |
| permit | same as forbid; s at 5 m/s | compliant |
| idle | sight along the track 300 m; lane sight 200 m | not applicable |
| blind | forbid with `st.sight_along_way` masked | unknown |
| branch_1 | forbid plus a flagger | not applicable |
| branch_2 | forbid plus a quiet signal, with visibility 1000 m and lane sight 200 m | not applicable |
| branch_3 | forbid plus a flashing signal with ringing bell and gate down | violated |
| branch_4 (added) | sight along the track clear, but the lane's sight distance (10 m) is less than the distance to the crossing; s at 15 m/s | violated |

I added branch_4 so the s6 limb is exercised.

## Why I finished
The gate returned OK. I left one open doubt on the reading of "s's place" in `node_report.json`.
