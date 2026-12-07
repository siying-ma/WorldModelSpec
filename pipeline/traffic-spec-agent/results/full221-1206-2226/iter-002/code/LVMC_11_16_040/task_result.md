# LVMC_11_16_040 — task result

**Final verdict: OK** (gate run 1 of 6: `OK — 8 witnesses, 15 names, composes nothing`).

## Gate runs
1. `OK` — first submission; nothing changed after it.

## How the rule is written
- Class (s5): `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- Applicability: there is an intersection x that s occupies now and that is not traffic-controlled (s9, negated), and a travel region c with `st_lane_enters c x` and no through-street exception (s8, negated), such that `since φ ψ` holds:
  - ψ (the start of the approach): s occupies c and not x, `st_region_geometry_distance s x ≤ 100 ft`, and the view is not clear, which means either `st_sight_distance c < distance(s, x)` (s6) or some highway h with `st_on_way x h`, not `st_on_way c h`, and `st_sight_along_way s h < 100 ft` (s7);
  - φ (at every observation since): s is on c within 100 ft of x, or on x.
- s8: some highway h with `st_on_way c h` and `drv_road_priority_way_at x h`. It is placed inside the selection of c, because it speaks of the approach carrier.
- s9: some traffic signal head that governs x or a travel region e entering x, or some travel region e entering x that is `drv_road_yield_controlled_carrier e`.
- Obligation (s1): `kin_speed s ≤ 15 mph`.
- Literals: `Units.mph 15` and `Units.feet 100`. There are no parameters.

## Choices left open
- "its place" in s6 is read as the approach carrier c that s occupies. `st_sight_distance` is read on c.
- I declared no narrowings.

## Witnesses
- The planned witnesses are forbid, permit, idle, blind (`st.sight_along_way` masked), branch_1 (stop signs on the cross lanes) and branch_2 (signals on all approaches).
- I added two witnesses so that leaves the planned ones do not reach are exercised:
  - branch_3 (violated): only the s6 view of the intersection is obstructed.
  - branch_4 (not_applicable): one signal head is recorded as governing the intersection itself.

## Doubt (also in node_report.json)
The s8 exception is logically subsumed by the s9 exception as the record maps them. `drv.road.priority_way_at x h` requires some approach into x that is yield-controlled. That makes s9's "a travel region entering x is a yield-controlled carrier" true as well. So no trace makes s8 alone decide the verdict, and in branch_1 both exceptions hold. The gate accepted this.

## Why I finished
The gate returned OK on the first run.
