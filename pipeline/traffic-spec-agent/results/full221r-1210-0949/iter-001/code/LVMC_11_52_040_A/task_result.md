# LVMC_11_52_040_A — task result

**Final verdict: OK** (10 witnesses, composes LVMC_11_52_070), after 3 gate runs out of 6.

## Gate runs
1. `DECLARATION_MISMATCH`: `purposes [] ≠ ['standing_or_parking']`. The skeleton didn't include the node's purpose, so I added `purposes := [.standingOrParking]`.
2. `WITNESS_FAIL`: `branch_4` (occupancy recorded, outline unrecorded) is a trace the adapter can't produce: an observed occupancy needs a footprint. I rebuilt `branch_4` so that lane 3's `ways` is unrecorded instead.
3. `OK`.

(The rule and witnesses were written before run 1; there was no earlier run.)

## How the rule is written
- **Class:** `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- **Applicability:**
  - `ru_subject s`
  - `drv_motion_standing s [p.halt_speed_tolerance]`
  - some `roadway` r with `rel_occupies s r`
  - `¬ ruleApplies LVMC_11_52_070 {s↦s}` (the exception in s1).
- **Obligation:** "headed along the lane" is the dot product of `kin_heading` (x, y components, normalised by Core) with `st_lane_direction` of the lane, at least `p.curb_parallel_heading_tolerance`.
  - It must hold for every `lane` s occupies.
  - Where s occupies no lane, it must hold for the nearest lanes. The scope is: every `roadway` r s occupies, every `highway` h r lies on (`st_on_way`), and every `lane` l on h whose `st_region_geometry_distance` from s is at most that of every lane on h.
- **No narrowings:** I made no choice beyond the record. When several lanes tie for least distance, all of them are held to the bound, as the record's "every lane … whose distance is least" says.

## Witnesses
- **Street:** two-way, along x. Lane 3 runs east (y −4..0), lane 4 runs west (y 0..4), and a curb strip with no lane lies inside the roadway (y −7..−4).
- **Planned scenarios:** `forbid`, `permit`, `idle`, `blind`, `branch_1` and both purpose controls, as the narratives describe. In `branch_1`, an angle-marked parking space is governed by an `angle_parking` sign; the car's heading is (3/5, 4/5), so the exception is the only thing that removes a violation.
- **Branches I added:**
  - `branch_2` (compliant): the car stands in the curb strip heading east. This exercises the least-distance condition, because the farther lane runs west.
  - `branch_3` (violated): the car stands in the curb strip heading west.
  - `branch_4` (compliant): the car is in lane 3 and lane 3's way is unrecorded. This exercises the "occupies some lane" guard.

## Why I finished
The gate returned OK, and I have no doubt left open about the node's mapping.
