# NRS_484B_507_1 — task result

**Final verdict: OK** (18 witnesses, 22 names, composes nothing). 3 of 6 gate runs used.

## Gate runs
1. `DECLARATION_MISMATCH`: `purposes [] ≠ ['standing_or_parking']`. The skeleton did not include the
   node's purpose, so I added `purposes := [.standingOrParking]`.
2. `VACUOUS`: obligation leaves `st_curb_zone_kind y freight_loading` and `rel_occupies s y` (the
   "m overlaps no freight zone s is on" part of the interference test) did not affect any witness.
   I added `branch_12`: the materials truck stands on the zone itself behind the car, so it is not
   waiting to enter and the passenger stop is compliant.
3. `OK`.

## How the rule is written
- Class of s: `ru_subject s ∧ ru_aggregate s DEF-NRS-484A-320::vehicle` (a2, a4, a12).
- Applicability (a9/a14, a10): some `curb_zone` z of kind `freight_loading` with `rel_occupies s z`,
  and `asm.freight_loading_zone_hours_in_effect`.
- Obligation (a3): `¬ drv_motion_at_rest s (p.halt_speed_tolerance)`, or one of these meets_duty
  exceptions:
  - The exceptions of the defined word "stop":
    - Another road user is in s's path ahead with `rel_surface_gap ≤ p.queue_standstill_gap`.
    - Or `prim_closest_approach_within`, with the distance at closest approach below
      `p.conflict_clearance` (horizon `p.conflict_horizon`).
    - Or a device governs a `travel_region` that s occupies: a human direction showing `stop`, a
      stop sign, a traffic signal showing circular_red, flashing_red or red_arrow in any direction,
      or a railway signal or gate with lights flashing or the gate lowering or down.
  - Materials (a7/a8):
    - `fact.transporting_materials s`.
    - A door is open at some observation in the window of length `p.commercial_loading_dwell_time`
      behind.
    - s has not been at rest throughout that window.
  - Passenger stop (a13/a15):
    - A door is open within the `p.door_open_passenger_time` window behind, and s has not been at
      rest throughout that window.
    - No interferer (a16–a19), meaning no road user m ≠ s that is a motor vehicle
      (DEF-NRS-484A-130), is declared `fact.transporting_materials`, overlaps no freight_loading
      curb zone that s overlaps, and has s in its path ahead with `rel_surface_gap m s ≤
      p.curb_zone_approach_reach`.

## Choices the node left open
- "A door of s open": I used any door (`sig_door_open s` without a side), as the record states it.
  I declared no narrowing.
- `red_arrow`: all four arrow directions are listed as disjuncts.
- `kin.time` is carried by the `.time` lookback windows. The gate accepted this as a use of the
  claimed name.

## Witnesses
I built the 10 planned scenarios as the narratives describe them. I added these compliant
branches so every leaf affects a witness's verdict:
- `branch_5`: queue ahead.
- `branch_6`: a cyclist's closest approach.
- `branch_7`: a police officer's stop direction.
- `branch_8`: a stop sign.
- `branch_9`: a circular red signal.
- `branch_10`: railway lights flashing.
- `branch_11`: railway gate down.
- `branch_12`: the materials truck is already on the zone.

Each witness's `window` covers its whole trace. Lookback windows are sampled at no more than half
their length.

## Why I finished
The gate returned `OK`. I have no open doubt about the node's mapping, so I did not write a
`node_report.json`.
