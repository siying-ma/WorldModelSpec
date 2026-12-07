# NRS_484B_460 — task result

**Final verdict: OK** (gate run 1 of 6: `OK — 17 witnesses, 34 names, composes nothing`).

## Gate runs
1. `OK` on the first pass: the rule and 17 witnesses as written. Nothing changed after it.

## How the node was written
- **Class (s2, s4):** `ru_subject s ∧ ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- **Applicability (s1):** there is a highway h that s overlaps (`rel_occupies`), and on h (`st_on_way`) a parking space q whose `angle_marking` is true, or that a regulatory sign with code `angle_parking` governs (`dev_governs_parking_space`).
- **Obligation (s3, with s5 as `meets_duty` beside it):** `¬(at_rest ∨ standing)` (both with `p.halt_speed_tolerance`), or one of the exceptions the definition of "stop" carries:
  - **Conflict:** some other road user o where `prim_closest_approach_within` holds and `prim_closest_approach_distance` is below `p.conflict_clearance` (both with `p.conflict_horizon`); or `drv.interaction.in_path_ahead s o` holds and `rel_surface_gap` is at most `p.queue_standstill_gap`.
  - **Police officer:** a human direction with role police_officer and indication stop that governs a travel region s overlaps.
  - **Device:** `drv.position.halted_short_of_entrance_mark s c x`, where travel region c is governed by a stop sign, or by a traffic signal showing circular_red, red_arrow (any direction), flashing_red or circular_yellow.
  - **Railway:** a railway signal or gate with lights flashing or the gate lowering or down, governing a travel region s overlaps.
  - **s5, at the indicated angle:** the highway/space selection from s1 is written again, with s overlapping q, and either:
    - q's `angle_marking` is true and |heading·axis| ≥ `p.stall_axis_heading_tolerance`; or
    - an angle_parking sign governs q, and `definedWhen` (the legend states no angle, or |legend − q.angle| ≤ `p.parking_angle_tolerance`) the same parallel test holds.
- `purposes := [.standingOrParking]` as the node declares.

## Choices the node left open
- I declared no narrowings. Every choice above follows the record's applicability and obligation text.
- "Red arrow" is written as the four directional spellings, each as its own disjunct of one atom.
- The obligation needs `drv.motion.standing` alongside `drv.motion.at_rest`, because the node claims it ("stop, stand or park"). Standing implies at rest, so the disjunct is redundant on every trace. It does not change any verdict.

## Witnesses
- The 8 planned witnesses.
- `branch_3` to `branch_11`, one for each exception limb:
  - `branch_3`: a car approaching from behind.
  - `branch_4`: queued behind a car.
  - `branch_5`: a police officer.
  - `branch_6`: a stop sign at the stop line.
  - `branch_7`: a red signal at the stop line.
  - `branch_8`: railway lights flashing.
  - `branch_9`: the railway gate down.
  - `branch_10`: a space indicated by a sign whose legend states 45°.
  - `branch_11`: a space indicated by a sign whose legend states no angle.
- The `blind` witness records the sign's governed spaces in the trace. The manifest masks `dev.governs_parking_space`, so that atom alone is what leaves the verdict unknown.
- One case has no witness: a sign whose legend disagrees with the stall's angle. It makes the verdict unknown, and a branch witness has to expect a decided verdict.

## Why I finished
The gate returned `OK` on the first run.
