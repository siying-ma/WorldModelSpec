# NRS_484B_113_2 — task result

**Final verdict: OK** (6 witnesses, 7 names, composes nothing)

## Gate runs
1. `WITNESS_FAIL` — branch_2: the adapter does not accept a trace where a track keeps the same
   heading while its yaw rate is 15 deg/s (the rate is held over the interval before each scene).
   Change: branch_2 is now a single scene (car reversing inside the intersection, yaw rate
   15 deg/s), so no interval exists that the yaw rate would have to turn the heading over. Since
   `rises` is false at the first observation, the entry limb (z9) cannot fire there, so the scene
   still tests the corner limb on its own.
2. `OK`.

## Rule as written
- Class: `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- Applicability: `s` occupies some intersection or some crosswalk (`rel_occupies`).
- Obligation: `¬(reversing(s, p.halt_speed_tolerance) ∧ (A ∨ B ∨ C))`, where
  - A (z9): ∃ intersection r. `rel_occupies s r` ∧ `drv_position_enters_region s r`. The
    `rel_occupies` conjunct anchors `r` explicitly. It is implied by the concept, so it changes
    no truth value.
  - B (z4): ∃ crosswalk c. `rel_occupies s c`.
  - C (z5–z7): `asm.within_city_limits` ∧ ∃ intersection r. `rel_occupies s r` ∧
    `|kin_yaw_rate s| > p.yaw_rate_resolution`.

## Choices the node left open
None beyond the record's own narrowings. I declared no narrowings of my own.

## Witnesses
forbid (reversing 1.5 m/s, enters the intersection at the 3rd scene), permit (moving forward over
the crosswalk into the intersection), idle (reversing on a distant lane), blind (over the
crosswalk with `kin.velocity` masked), branch_1 (reversing over a mid-block crosswalk), branch_2
(one scene: within the city, reversing inside the intersection at a 15 deg/s yaw rate).

## Why I finished
The gate returned OK, and I have no open doubt about how the record maps the spans.
