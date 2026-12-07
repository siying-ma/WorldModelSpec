# NRS_484B_477_2 — task result

## Final verdict
**OK** (gate run 1 of 6): 16 witnesses, 26 names, composes nothing.

## Gate runs
1. `OK`. No changes needed after it.

## How the rule is written
- **Class (u1, u3):** `ru_subject s ∧ ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- **Applicability (u4–u6):** some alley `s` occupies, and some `driveway_or_alley_entrance` `e`
  of kind driveway, private_road or property that `s` blocks. "Blocks" means `s` occupies `e`, or for
  some travel region `c` that `s` occupies: `prim_region_gap_along s e c = 0` and
  `st_region_geometry_distance s e ≤ p.curbside_frontage_reach`. It is existential over `c`, as the
  record says.
- **Obligation (u2):** `¬ drv_motion_at_rest(s)`, or one of the excepted halts:
  - (a) Some other road user `o` (`¬ same o s`) is either in `s`'s path ahead with
    `rel_surface_gap ≤ p.queue_standstill_gap`, or approaches `s` within `p.conflict_horizon`
    with a closest-approach distance `< p.conflict_clearance`.
  - (b) A `human_direction` with role police_officer and indication stop governs a travel region
    `s` occupies.
  - (c) `drv_position_halted_short_of_entrance_mark(s, c, x)`, with `c` governed by a stop sign or
    by a traffic signal showing circular_red, flashing_red or red_arrow (any direction).
  - (c′) A railway signal or gate governs a travel region `s` occupies, with its lights flashing
    or its gate lowering, down or raising.
- `purposes := [.standingOrParking]`, from the node's `purposes`.

## Choices the node left open
- **Directed carrier:** "a carrier with a designated direction" is not a separate leaf.
  `prim_region_gap_along` already reads unknown where `c` has no direction, which matches the
  record's "unknown where … a carrier's direction … is unobserved". No other atom is claimed
  for it.
- **Red arrow:** "red_arrow" is written as the four spellings `red_arrow(left|right|straight|u_turn)`,
  because the enumeration needs a direction.
- **"Other than s":** written as `¬ same o s`.
- No narrowings were added.

## Witnesses
The 10 planned witnesses are there, plus `branch_5` to `branch_10`, which exercise the exception leaves:
- `branch_5`: a conflicting approach from behind.
- `branch_6`: a police officer directs `s` to stop.
- `branch_7`: a stop sign at the lane's stop line, before an intersection.
- `branch_8`: a red signal in the same place.
- `branch_9`: railway lights flashing.
- `branch_10`: railway gate down, lights dark.

## Why I finished
The gate returned OK, and no doubt is left about how the node's spans are written.
