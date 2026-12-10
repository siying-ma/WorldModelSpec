# LVMC_11_60_030_A2 — task result

**Final verdict: OK** (17 witnesses, 24 names, composes nothing)

## Gate runs
1. `OK` — first run, after writing the rule and all witnesses. No further changes.

## How the rule is written
- Class of `s`: `ru_aggregate s DEF-NRS-484A-030::bus`.
- Applicability: not `ru_aggregate s DEF-LVMC-11-02-150::tour_bus`; `ru_aggregate s DEF-NRS-484A-320::vehicle`;
  some highway region s occupies; `asm.within_city_limits`; `sig_door_open s` (any door, either side);
  `not fact.emergency_at_hand [s]` (b12, lifts_duty).
- Obligation: `not drv_motion_at_rest(s)` or (meets_duty) a curb zone s occupies of kind
  bus_stop / bus_stand / passenger_loading (b8/b10), or a travel region s occupies with
  `fact.route_terminus_at_region [s, r]` (b9), or the exceptions of the stop definition (b3):
  - another road user o (≠ s) on a highway, either in s's path ahead with `rel_surface_gap s o ≤ p.queue_standstill_gap`,
    or `prim_closest_approach_within s o (p.conflict_horizon)` with closest-approach distance `< p.conflict_clearance`;
  - a human_direction device, role police_officer, indication stop, governing a travel region s occupies;
  - `drv_position_halted_short_of_entrance_mark s c x` (p.halt_speed_tolerance, p.stop_point_tolerance) for a travel
    region c and intersection x, with a stop sign, or a signal head showing circular_red / flashing_red / red_arrow(any dir),
    governing c;
  - a railway signal or gate with lights flashing or gate lowering/down governing a travel region s occupies.
- `purposes := [.standingOrParking]` as the node declares.

## Choices the node left open
- `red_arrow` is named without a direction; written as one disjunct per arrow direction of the enumeration
  (left, right, straight, u_turn). No narrowing declared: this is the full extent of the words.
- "door open, either side" written as the side-less `sig_door_open s` (any door open).

## Witnesses
The eight planned witnesses, plus branch_3 (terminus fact true), branch_4 (car closing from behind within the
conflict horizon), branch_5 (police stop direction), branch_6 (stop sign, halted 1 m short of the stop line),
branch_7 (red signal), branch_8 (green signal: violated), branch_9 (railway lights flashing), branch_10 (railway
gate down), branch_11 (tour bus: not applicable).

## Why I finished
The gate returned OK on the first run; no doubt about the node's mapping remains open.
