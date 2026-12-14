# NRS_484B_440_1_o3 — task result

**Final verdict: OK** (15 witnesses, 30 names, composes nothing), after 3 gate runs out of 6.

## Gate runs
1. **CHECK_FAIL**: `st_lane_enters` was read on a `travel_region` carrier taken from s's occupancy without the lane-first guard of the st.lane_enters contract. I added the guard
   `st_lane c ∨ ¬∃ lane ln. rel_occupies s ln ∧ st_lane_enters ln i`.
2. **VACUOUS**: no witness exercised the three guard leaves. I added `branch_9` (violated): s occupies a lane that enters the intersection; the stop sign governs only the roadway segment beneath it, so the lane decides the approach.
3. **OK**.

After the OK run I only edited a header comment in the rule file, to describe the guard.

## Rule
- **Class**: `ru_aggregate s DEF-NRS-484A-320::vehicle`.
- **Applicability** is the conjunction of these conditions:
  - s is at rest (`drv_motion_at_rest`, p.halt_speed_tolerance).
  - s occupies some roadway that lies on a highway (g2, g8).
  - `asm.in_business_or_residence_district` is not declared (g3, negated).
  - s is not recorded disabled (`ru_disabled`, g15, lifts_duty, negated).
  - The halt is not one the definition of stopping excepts. Each excepted case is negated:
    - **Queue**: a traffic-aggregate user is in s's path ahead with surface gap ≤ p.queue_standstill_gap.
    - **Conflict**: a traffic-aggregate user's closest approach to s is within p.conflict_horizon, at a distance below p.conflict_clearance.
    - **Police**: a police officer's stop direction governs a travel region s occupies.
    - **Device**: a carrier s occupies enters an intersection (with the lane-first guard). It is governed by one of:
      - a stop sign;
      - a signal showing circular_red, flashing_red or a red arrow of any direction;
      - a railway signal or gate with lights flashing or gate lowering/down.

      s's body is within p.stop_point_tolerance of that carrier's stop line or crosswalk, or of the intersection.
- **Obligation**: for every roadway that s occupies and that lies on a highway, `st_sight_distance ≥ Units.feet 200`.
- **Purposes**: `[.standingOrParking]`, as the node declares. The skeleton did not include it, so I added it.

## Choices the node left open
- **"Active" railway signal or gate**: I read it as lights `flashing` or gate `lowering`/`down`. The bell is not read.
- **Red arrow**: I accept all four arrow directions.
- **"Short of" the mark**: I read it as ground distance ≤ tolerance, with no check of which side of the mark s is on.
- **Obligation range**: it covers every roadway s occupies that lies on a highway. "At s's place" could involve several roadways, and the duty must hold on each.
- **No narrowings declared.** These choices fall on condition/exception content (the stopping-definition limbs of g13's element), which the rules say may not be narrowed.

## Witnesses
These are the planned six, plus `branch_1`–`branch_9`:

| Witness | Scene | Expected |
|---|---|---|
| `branch_1` | queue | not_applicable |
| `branch_2` | conflict | not_applicable |
| `branch_3` | police | not_applicable |
| `branch_4` | stop sign + stop line | not_applicable |
| `branch_5` | red signal + crosswalk | not_applicable |
| `branch_6` | railway lights + intersection | not_applicable |
| `branch_7` | railway gate + stop line | not_applicable |
| `branch_8` | s disabled | not_applicable |
| `branch_9` | lane guard | violated |

## Why I finished
The gate returned OK. One doubt remains, recorded in `node_report.json`: the gate required `st.lane` for the lane-first guard, but the node does not claim it.
