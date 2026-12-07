# NRS_484B_127_3 — task result

**Final verdict: OK** (7 witnesses, composes nothing).

## Gate runs
1. `OK` on the first run. (One stray shell call before it was refused by the hook. It was not a gate run.)

## Rule as written
- Class of `s` and of the preceding member `b`: `ru_aggregate` DEF-NRS-484A-130::motor_vehicle OR DEF-NRS-484A-050::combination_of_vehicles.
- Applicability:
  - some `highway` region `h` with `rel_occupies s h`,
  - NOT `drv_motion_at_rest(s; p.halt_speed_tolerance)`,
  - NOT `asm.in_business_district`,
  - some `b` ≠ `s` of the member class with `fact.same_procession_members [s, b]` and `drv_interaction_follows(s, b; p.following_heading_tolerance)`.
- Obligation: for every `b` selected as in the applicability, `rel_surface_gap(s, b, longitudinal) ≥ p.overtaking_vehicle_length + p.overtaking_reentry_headway · kin_speed(s)`. The applicability and the obligation write the selection of `b` the same way, through the shared `precedingMember` definition.

## Choices
- None beyond what the record states. No narrowing is declared.
- I added a `branch_3` witness (violated) where both vehicles are `vehicle_combination`. It exercises the combination-of-vehicles class leaf, which the motor-vehicle witnesses cannot decide.

## Witnesses
- **Setup:** one eastbound lane inside a highway region. Both cars are 5 m long and travel at 25 m/s, so the required space is 56 m.
- **forbid:** 7 m gap.
- **permit:** 85 m gap.
- **idle:** the membership fact is declared false.
- **blind:** the gap and the vehicle extents are masked.
- **branch_1:** the other car is behind the subject.
- **branch_2:** the scene is declared to be in a business district.

## Why I finished
The gate returned OK, and I have no doubts left open.
