# LVMC_11_60_030_A2 — task result

**Final verdict: OK** (19 witnesses, 26 names, composes nothing, 1 coder narrowing).

## Gate runs
1. `OK` — first run, on the rule and witnesses as first written. No changes followed.

## The rule
- Class: `ru_aggregate s DEF-NRS-484A-030::bus`.
- Applicability: vehicle aggregate (b4) ∧ ¬ tour_bus aggregate (b2) ∧ s occupies some `highway` (b5)
  ∧ `asm.within_city_limits` (b6) ∧ ¬ `fact.emergency_at_hand [s]` (b13, lifts_duty).
- Obligation: ¬(at_rest(s; p.halt_speed_tolerance) ∧ sig_door_open s), or one of these:
  - s occupies a curb zone of kind bus_stop / bus_stand / passenger_loading (b9+b10);
  - s occupies a travel region or curb zone with `fact.route_terminus_at_region [s, region]` (b9+b11);
  - DEF-NRS-484A-260 conflict: some other road user o, either in_path_ahead(s,o) with
    rel_surface_gap ≤ p.queue_standstill_gap, or closest_approach_within(s,o; horizon) with
    closest_approach_distance < p.conflict_clearance;
  - a police officer's stop direction governing a travel region s occupies;
  - a stop sign, a red or flashing-red signal head, or an active railway signal/gate governing a
    travel region c that s occupies, with a stop line or crosswalk recorded as marking c's entrance
    within p.stop_point_tolerance of s (st_region_geometry_distance).
- `purposes := [.standingOrParking]` (the node's purpose).

## Choices the node left open
- "Active" railway signal or gate: lights flashing, or gate lowering or down. Declared as a
  `reading` narrowing on b3.
- Route terminus region: b9's justification says "a travel region or curb zone s overlaps", so the
  terminus fact is read over both kinds (a curb zone is not a travel region).
- `purpose_standing_or_parking_move`: the plan says the doors are closed. I left the curb door open
  as in the halt witness, because `externalOf` keeps signals in the external situation and the
  purpose controls need the two traces to differ only in motion. The bus moves at 3 m/s, so the
  verdict is compliant either way.
- Branch witnesses added so that every leaf is exercised: branch_3 (lane terminus), branch_4 (curb
  terminus), branch_5 (queue ahead), branch_6 (approaching car), branch_7 (officer), branch_8 (stop
  sign + stop line), branch_9 (railway lights + crosswalk), branch_10 (gate down), branch_11 (doors
  closed), branch_12 (red signal, stop line beyond tolerance → violated), branch_13 (car beyond the
  queue gap → violated).

## Why I finished
The gate returned OK. Two doubts are recorded in `node_report.json`.
