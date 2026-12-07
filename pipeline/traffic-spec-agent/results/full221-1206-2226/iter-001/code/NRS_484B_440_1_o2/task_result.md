# NRS_484B_440_1_o2 — task result

**Final verdict: OK** (27 witnesses, 32 names, composes nothing).

## Gate runs
1. `BUILD_FAIL` — unbalanced parentheses in the signal/stop-sign limb (`deviceHalt`). Split it into
   `redShown` / `deviceGovernsCarrier` / `deviceHalt`.
2. `OK`.

## How the rule is written
- Class: `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- Applicability: `ru_subject s`; not `asm.in_business_or_residence_district`; some highway h s occupies
  with a roadway r s occupies lying on h; `drv_motion_standing s`; not the stop-definition exception
  (another road user in s's path ahead within p.queue_standstill_gap of body gap, or closing within
  p.conflict_horizon to a centre distance below p.conflict_clearance; a police officer directing
  stop over a travel region s occupies; s halted at the stopping place
  (`drv_position_halted_short_of_entrance_mark`) of a carrier it occupies governed by a stop sign or
  a signal showing circular_red / flashing_red / red_arrow(any direction); an active railway device
  governing a travel region s occupies); and not the disabled exception (`ru_disabled s` and not
  `holdsFor .time p.disabled_vehicle_removal_time` of `drv_motion_at_rest s`).
- Obligation: the highway selection again (h, r), and on the left or the right of s: every road edge
  lying on h on that side (sign of `prim_region_lateral_offset`) has 2·|offset| − width(s) ≥
  2·p.free_passage_width (the half-width written without division), and every other road user at rest
  (`drv_motion_at_rest`), abreast (`rel_longitudinal_overlap` > 0) on that side (`rel_bearing` y
  sign) has a lateral `rel_surface_gap` ≥ p.free_passage_width.
- `purposes := [.standingOrParking]` added, as the node declares it (the skeleton had none).

## Choices the node left open
- "Active" railway signal or gate: lights flashing, or the gate lowering or down (the bell and the
  raising/up/none gate states are not read as active).
- red_arrow: all four arrow directions, as the record says "red_arrow" without a direction.
- "The nearer of" the edge and the users: written as every edge and every abreast user on that side
  clearing the bound, which is the same as the least clear width clearing it.
- s14's selection (on the roadway of a highway) is written once, in the applicability; repeating it
  inside the exception would add nothing because the applicability already requires it.
- The stop-definition gap "within p.queue_standstill_gap" is read on the bodies' gap distance
  (`rel_surface_gap` without a component).

## Witnesses
The 7 planned witnesses plus branch_2 … branch_21: mirror scenes (users and edges on the right),
moving and non-abreast neighbours, a vehicle queued ahead / far ahead, closing conflict / passing
without conflict, police stop vs flagger stop vs police proceed, stop sign / green signal at a
junction, railway lights flashing / gate down / inactive, disabled briefly / disabled beyond the
removal time.

## Why I finished
The gate returned OK. The open readings above are recorded as doubts in `node_report.json`.
