# NRS_484B_477_1b — task result

**Final verdict: OK** (18 witnesses, 27 names, composes nothing)

## Gate runs
1. (uncounted, skeleton) DECLARATION_MISMATCH — `purposes [] ≠ ['standing_or_parking']`.
2. (uncounted, skeleton, accidental repeat) same verdict.
3. (counted, run 1 of 6) **OK** — after writing `purposes := [.standingOrParking]`, the class,
   applicability and obligation, and 18 witnesses.

## How the rule is written
- Class of `s`: `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- Applicability: `ru_subject s` ∧ ¬asm.local_ordinance_on_alley_halting (t1, lifts_duty) ∧
  ¬asm.in_business_district (t5) ∧ some `alley` region `s` occupies (t6) ∧ **both** sides narrow (t7/t8).
  A side is narrow where some bound on that side is below `Units.feet 10`. A bound is either a
  `road_edge` on that side (the sign of `prim_region_lateral_offset`) whose body distance
  (`st_region_geometry_distance`) is below 10 ft, or a road user other than `s` that is a member of
  traffic, at rest, abreast (`rel_longitudinal_overlap > 0`), on that side (`rel_bearing … left/right`),
  with a lateral `rel_surface_gap` below 10 ft. "The larger side's room < 10 ft" means "both sides'
  least bound < 10 ft", and that means "on each side some bound < 10 ft", so the nearest edge does not
  have to be singled out. A side with no bound is false (unbounded), as the record states.
- Obligation: ¬at_rest(s) ∨ (a) conflict (another user in path ahead with gap ≤ `p.queue_standstill_gap`,
  or closest approach within `p.conflict_horizon` below `p.conflict_clearance`) ∨ (b) police officer
  (role police_officer, indication stop) governing a travel region `s` occupies ∨ (c) halted at the
  entrance mark of a travel-region carrier into an intersection, the carrier being governed by a stop
  sign or a red signal (circular_red, flashing_red, red_arrow in every direction), or a railway
  signal/gate (lights flashing, or gate lowering/down/raising) governing a travel region `s` occupies.

## Choices the node left open
- `red_arrow` has no direction in the record, so it is written once for each direction in the
  enumeration (left, right, straight, u_turn).
- The "conflict" gap uses `rel_surface_gap` without a component (the distance between the bodies),
  as the contract allows.
- No narrowings declared: nothing was stated more narrowly than the record states it.

## Witnesses
These are the planned scenes. I added branch_6 to branch_12 so that every limb has a witness:
closest-approach conflict (6), stop sign (7), red signal (8), railway gate down (9), railway lights
flashing (10), halted traffic abreast on the left (11), local ordinance declared true (12, not
applicable).

## Why I finished
The gate returned OK on the first counted run. I have no open doubt about the record's mapping.
