# LVMC_11_20_060_o2 — task result

**Final verdict: OK** (gate run 1 of 6: `OK — 6 witnesses, 10 names, composes nothing`).

## Gate runs
1. `OK` — first submission; nothing changed afterwards.

## How the rule is written
- Class of `s`: `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- Applicability: `asm.in_business_or_residence_district` ∧ some `sidewalk` region `w` that `s` occupies (t2)
  ∧ some `driveway_or_alley_entrance` region `e` that `s` occupies, with `e` of kind `alley` or of kind
  `property`, or recorded `private` (t1, the record's selection as stated).
- Obligation: `drv_motion_at_rest s [p.halt_speed_tolerance]` ∨ ¬∃ road user `p` (`p` ≠ `s`,
  `ru_aggregate p "DEF-NRS-484A-165::pedestrian"`, conflict), where conflict (d1) is
  `rel_surface_gap(s,p) < p.pedestrian_yield_clearance` ∨ (`prim_closest_approach_within(s,p)[horizon]` ∧
  `prim_closest_approach_distance(s,p)[horizon] < clearance`).
- The pedestrian variable is tied to `s` by the surface-gap and closest-approach comparisons. The regions are
  tied to `s` by `rel_occupies`.

## Choices left open
None beyond the record. No narrowings declared. Whether the surface gap is "below" the clearance is written
as strict `<`, which is what "below" means in the record.

## Witnesses
- `forbid` (violated): private driveway. The car moves south at 1 m/s and a pedestrian walks east along the sidewalk.
  The body gap stays at 1.85 m or more, but the centres reach 1.06 m within 2.75 s. Only the closest-approach limb decides it.
- `permit` (compliant): the car is at rest while the pedestrian passes. It moves once the pedestrian has walked
  away: no approach, and a gap above 3 m.
- `idle` (not applicable): the car is on the roadway, with no sidewalk or entrance in its footprint.
- `blind` (unknown): `kin.speed` masked, and the pedestrian is 0.85 m from the car body.
- `branch_1` (compliant): the moving car with no other road user.
- `branch_2` (violated, added): an alley entrance recorded as public. A stationary pedestrian is 0.85 m from the body,
  but the centres' closest approach is 2 m. This exercises the body-gap limb and the entrance-kind limb by themselves.

## Why I finished
The gate returned `OK` on the first run. No doubt about the node's mapping is left open.
