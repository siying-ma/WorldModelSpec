# NRS_484B_477_1b — task result

**Final verdict: OK** (gate run 1 of 6: `OK — 14 witnesses, 28 names, composes nothing`).

## Gate runs
1. `OK`. After it I changed only a comment in the witness header (a wrong body-length figure). That edit does not change the rule or any scene.

## How the rule is written
- Class (e4): `ru_aggregate s DEF-NRS-484A-320::vehicle`.
- Applicability, all joined with "and":
  - `ru_subject s` (e2);
  - s occupies an alley (e6);
  - `not asm.in_business_district` (e5);
  - `not asm.local_alley_ordinance` (e1, lifts_duty);
  - e7: too narrow on the left **and** too narrow on the right. A side is too narrow when either:
    - some road edge on that side (sign of `prim_region_lateral_offset`) has negated `drv_position_lateral_intrusion` below 10 ft (`Units.feet 10`); or
    - some other road user is at rest (`drv_motion_at_rest`, p.halt_speed_tolerance) and abreast of s (`rel_longitudinal_overlap` > 0) on that side (`rel_bearing` component `y`, same sign), with lateral `rel_surface_gap` below 10 ft.
- Obligation (e3): `at_rest(s) → (conflict ∨ police ∨ device)`, the halt exceptions of DEF-NRS-484A-260 as the record states them:
  - **conflict:** another road user of the traffic aggregate is either in s's path ahead with a `rel_surface_gap` distance ≤ p.queue_standstill_gap, or approaches s within p.conflict_horizon with a closest-approach distance < p.conflict_clearance.
  - **police:** a human_direction device (role police_officer, indication stop) governs a travel region s occupies.
  - **device:** a stop sign, or a signal showing circular_red / red_arrow(any direction) / flashing_red, governs a travel region c that s occupies and that enters an intersection x. s does not occupy x, and s's body is within p.stop_point_tolerance of x, or of a stop line or crosswalk marking c's entrance.
- `purposes := [.standingOrParking]`, which the node declares and the skeleton had left out.

## Choices the node left open
- `rel_surface_gap` with no component (the distance) for the queue gap; with component `lateral` for e7.
- `rel_bearing`'s lateral component is read through the selector `y` (Core's `comp` for vector measures).
- "red_arrow" is read as all four arrow directions, because the enumeration spells a red arrow with a direction. This is recorded as a doubt.
- The carrier guard from the st.lane_enters contract (lanes first) is not written, because `st.lane` is not claimed. This is recorded as a doubt.
- No narrowings were declared.

## Witnesses
These are the 7 planned witnesses plus branch_2 to branch_8:
- branch_2: queue behind a halted car;
- branch_3: a car closing from behind;
- branch_4: police stop direction;
- branch_5: stop sign with a stop line;
- branch_6: red signal with a crosswalk;
- branch_7: stop sign with the intersection near;
- branch_8: mirror of branch_1, with the halted vehicle abreast on the right.

## Why I finished
The gate returned OK. Two doubts that I could not settle are recorded in `node_report.json`, both on span e3.
