# NRS_484B_457_1 — task result

**Final verdict: OK** (gate run 1 of 6: `OK — 17 witnesses, 35 names, composes nothing`).

## Gate runs
1. `OK` — the first complete rule and witness set. Nothing changed after it.

## The rule
- Class: `ru_aggregate s DEF-NRS-484A-320::vehicle`.
- Applicability is `drv_motion_at_rest s` together with the negation of each of the stop definition's exceptions, and a highway condition:
  - **Conflict with traffic:** some other road user `o` of DEF-NRS-484A-285::traffic matches one of:
    - a closest approach within `p.conflict_horizon`, at a distance below `p.conflict_clearance`;
    - `o` is in s's path ahead, with a surface gap ≤ `p.queue_standstill_gap`.
  - **Police officer:** an officer showing stop governs a travel region s occupies.
  - **Stop sign or signal:** s is halted short of the entrance mark of a carrier `c` into an intersection `x`, and `c` is governed by either:
    - a stop sign; or
    - a signal head showing circular_red, red_arrow(any direction), flashing_red or circular_yellow.
  - **Railway:** a railway signal or gate governs a travel region s occupies, with its lights flashing or its gate lowering or down.
  - **Highway condition:** s occupies a highway `h` that has a lane lying on it with a left or right marking of type curb.
- Obligation has three limbs joined with `or`:
  - **Right curb, inside a fresh selection of `h` (a highway s occupies):** s occupies a lane on `h` whose right marking is curb. The dot product of s's heading and the lane direction is ≥ `p.curb_parallel_heading_tolerance`. Some road edge on `h` has a lateral offset below 0 and lies within 18 in.
  - **Left curb, in the same selection of `h`:** the assumption holds, s occupies a one-way roadway, and the right-curb conditions hold mirrored to the left curb (left offset above 0).
  - **Angle parking:** s occupies a parking space whose angle_marking is true, or that an angle_parking regulatory sign governs (`dev_governs_parking_space`).
- I added `purposes := [.standingOrParking]` (the node declares this purpose; the skeleton left the field out).

## Choices the node left open
- `st_lane_marking` uses its 3-argument form (side and type only), so a curb of any colour counts. The record names no colour.
- The angle-parking limb sits outside the selection of `h`, as the record words it.
- I declared no narrowings of my own.

## Witnesses
- **Planned scenes:** forbid, permit, idle, blind, branch_1 to branch_4, and the two purpose scenes.
- **Added scenes:**
  - branch_5: an angle_parking sign governs the space.
  - branch_6: a closest-approach conflict.
  - branch_7: a police officer's stop.
  - branch_8: a stop sign at the stop line.
  - branch_9: a red signal.
  - branch_10: railway lights flashing.
  - branch_11: railway gate down.

## Why I finished
The gate returned OK on the first run. One doubt about how s6 is mapped is recorded in `node_report.json`.
