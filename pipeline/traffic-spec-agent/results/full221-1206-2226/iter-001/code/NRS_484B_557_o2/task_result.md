# NRS_484B_557_o2 — task result

## Final verdict
`OK` (8 witnesses, 14 names, composes nothing).

## Gate runs
1. `OK` on the first run, with the rule and witnesses as described below. Nothing changed after it.

## The rule
- **Class (x4):** `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- **Applicability (x1, x2, x3, x5, x6):** `s` is not at rest (`drv_motion_at_rest`, `p.halt_speed_tolerance`). There is a
  `railway_crossing` region `r` with kind `railroad`, lying on a `highway` `h` (`st_on_way r h`), such that
  `notYetPassed since stopInBand` holds:
  - `governedCarrierAhead`: a `travel_region` `c` on `h`, governed by a `stop_sign` `d`, occupied by `s`,
    with `prim_region_offset_along s r c > 0`.
  - `stopInBand`: `s` is at rest, `st_region_geometry_distance s r` is between 15 ft and 50 ft (both
    `Units.feet` literals), and `governedCarrierAhead` holds.
  - `notYetPassed`: either (distance ≤ 50 ft and `governedCarrierAhead`) or `rel_occupies s r`.
- **Obligation (x7, surrogate):** no road user `u` other than `s` has
  `prim_closest_approach_within s u p.conflict_horizon` together with
  `prim_closest_approach_distance s u p.conflict_horizon < p.conflict_clearance`.

## Choices the node left open
- **"Afterward":** I read it with the past `since` operator. There must be an earlier or current observation where `s` stopped in the band, and `notYetPassed` must hold at every observation after it, up to and including the one being judged. The record's applicability already states this, so I declared no narrowing.
- **The carrier `c`:** it is chosen separately inside the stop and inside each later observation, but always on the crossing's highway `h`, as the record states.

## Witnesses
- The 5 planned witnesses: `forbid`, `permit`, `idle`, `blind` (built with `Build.masked` and the manifest leaving out `kin.speed`) and `branch_1`.
- I added 3 more:
  - `branch_2` (violated): the car is on the crossing when the conflict arises. Only `rel_occupies s r` keeps "not yet passed" true there.
  - `branch_3` (not applicable): the car stops closer than 15 ft.
  - `branch_4` (not applicable): the car stops farther than 50 ft, then drives on into a conflict.

## Note
The `.not (.same u s)` leaf cannot change any verdict. When `u` is `s`, the relative velocity is zero, so `closestApproach` returns `none`. I kept the leaf because the record says "other than s", and the gate accepted it.

## Why I finished
The gate returned `OK`.
