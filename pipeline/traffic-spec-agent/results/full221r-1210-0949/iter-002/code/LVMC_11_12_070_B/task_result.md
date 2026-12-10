# LVMC_11_12_070_B — task result

**Final verdict: OK** (7 witnesses, 10 names, composes LVMC_11_12_070_A_o2)

## Gate runs
1. **VACUOUS**: the `st_lane_enters l x` leaf of the lanes-first guard (applicability and obligation) was not exercised by any witness.
   Fix: changed `branch_3`. In it, s approaches x on a roadway segment of h that is recorded as entering x, with no eastbound lane. s rides on the centre line, so it also overlaps a westbound lane of h that is recorded as entering no intersection.
2. **OK.**

After run 2, I changed only the rule's header comment. No formula changed.

## Rule
- Class: `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- Applicability (b5): ∃ intersection x, ∃ highway h such that:
  - `st_on_way x h`
  - `drv_road_priority_way_at x h`
  - s occupies an approach carrier c of h into x, taken lanes first: either a lane, or a travel region while no lane s occupies enters x.
- Obligation (b6, b7, b2, b1): for every x and h selected the same way (the whole selection re-bound), if `drv_position_enters_region s x` holds, then there is no w that meets all of:
  - w is not s and is a vehicle.
  - `since (rel_occupies w x) (...)`, where the inner part holds at one observation:
    - w enters x;
    - w occupies a travel region cw that enters x and does not lie on h;
    - `.rule "LVMC_11_12_070_A_o2" [("s","w")]` holds.

## Choices
- The node left no choice open, so I declared no narrowings.
- I applied the lanes-first guard to s's carrier, as the `st.lane_enters` contract requires and as the b5 claim of `st.lane` supports.
- I wrote w's carrier exactly as b7 maps it: `st.travel_region`, with no guard, because b7 claims no `st.lane`. This is recorded as a doubt in `node_report.json`.

## Witnesses
- **Planned:** forbid, permit, idle, blind, branch_1, branch_2.
- **Added:** branch_3 (violated), which exercises the roadway branch of the guard and the guard's lane leaf.
- **Spacing:** forbid, permit and blind use 5 s steps. When w enters x, s is 148.5 m from x at 10 m/s, so w's entry complies with A_o2 for any critical gap below 14.85 s.
- **branch_1:** puts s 8.5 m from x at 10 m/s, which violates A_o2 for any critical gap above 0.85 s.
- **Reading value:** I could not see the run's value of p.yield_critical_gap. The margins above assume it lies between those bounds.

## Why I finished
The gate returned OK.
