# LVMC_11_46_030_o2 — task result

**Final verdict: OK** (gate run 1 of 6: `OK — 13 witnesses, 18 names, composes nothing`).

## Gate runs
1. OK. This was the first run, made right after the rule and witnesses were written. Nothing was changed after it.

## Rule
- Class of s: `ru_aggregate(s, "DEF-NRS-484A-320::vehicle")`.
- Applicability, all conditions joined with "and":
  - `ru_subject(s)` holds.
  - There is a travel region k that s occupies, and a non-end `school_crossing` zone sign governs k.
  - The warning holds: either an active crossing warning signal governs k, or a human direction governing k shows `stop`.
  - The d9 exception is negated: no human direction governing k shows `proceed`.
  - There is a crosswalk c that lies on the same highway h as k (`st_on_way` for both k and c).
  - `prim_region_offset_along(s,c,k) ≥ 0`.
  - `prim_region_gap_along(s,c,k) < Units.feet 50`.
- Obligation: `drv_motion_at_rest(s)` with `p.halt_speed_tolerance`.
- Case `within_warned_crossing_zone` (requires halt): `shown` is the obligation, and `when` is the whole applicability.
- Purposes: `[.deviceInstruction]`.

## Choices the node left open
- **Obligation:** it reads no region, so the selection of k and c is not restated in it. The duty applies the same way for every carrier and crosswalk that is selected.
- **The d9 exception's other limbs:** "the signal has stopped, raised, or been removed" and "the person has left the locality" are not written as separate leaves. Each of them means the d6/d7 warning no longer holds, which matches the record's applicability text.
- **Case `when`:** it is the full applicability, because the record's situation states the same selection.
- **Narrowings:** none of my own.

## Witnesses
There are 13 witnesses: the 9 planned ones plus 4 branch witnesses, all expecting `not_applicable`:
- `branch_1`: an active warning signal, but the guard shows `proceed`. This exercises the d9 leaf.
- `branch_2`: s is beyond fifty feet upstream of the crosswalk.
- `branch_3`: s is past the crosswalk.
- `branch_4`: the zone sign is an end sign.

## Why I finished
The gate returned OK on the first run. I have no open doubt about the node's mapping, so I wrote no `node_report.json`.
