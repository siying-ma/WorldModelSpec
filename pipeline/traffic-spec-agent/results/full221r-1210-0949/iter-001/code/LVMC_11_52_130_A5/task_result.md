# LVMC_11_52_130_A5 — task result

**Final verdict: OK** (3 gate runs of 6)

## Gate runs
1. **VACUOUS**: four leaves were never exercised: `rel_occupies s l` in the "occupies no lane" guard (applicability and obligation), and the two `forallRegion … not st_entrance_of` leaves of the intersection fallback. The scenes had no lane besides the one-way roadway, and no stop line or crosswalk in `branch_8`. Change: added an unoccupied lane 12 to `branch_11`/`branch_12`, and a stop line and crosswalk that do not mark the carrier to `branch_8`.
2. **WITNESS_FAIL**: in `branch_8`, the new marks named lane 13, which wasn't in the scene. Change: added lane 13, the westbound approach that enters intersection 40.
3. **OK**: 18 witnesses. The gate also said: "reported, not judged: 1 witness(es) not decided with the run's library as the rule-set members". That is expected, because each witness carries its own set member (`flaggerRule`) for `requiredBy .halt`. With the real library in its place, one witness's `requiredBy` is not decided.

## How the rule is written
- **Class:** `ru_aggregate s DEF-NRS-484A-320::vehicle`. `ru_subject s` is placed in the applicability.
- **Applicability (s9):** there is an obstruction `e` of kind `sidewalk_elevator_or_chute` such that:
  - the distance from s's body to `e` (`st_region_geometry_distance`) is at most `p.curbside_feature_reach`;
  - `prim_region_gap_along s e c` is at most `Units.feet 5`, through some carrier `c` that s occupies.
  
  The carrier is a lane. Where s occupies no lane, it is a travel region that is not an intersection.
- **Obligation:** `not at_rest`, or any of four exceptions (all `meets_duty`):
  - **s4:** some other road user `t` in the traffic aggregate is in s's path ahead, and either the surface gap is at most `p.queue_standstill_gap`, or `t` approaches within `p.conflict_horizon` and the closest-approach distance is below `p.conflict_clearance`.
  - **s5:** `requiredBy .halt "s"`.
  - **s6:** a police officer's `stop` direction governs a travel region s occupies.
  - **s7:** through the same carrier selection, either:
    - (a) a stop sign, or a signal showing a stop indication, governs the carrier, and s is within `p.stop_point_tolerance` of a stop line or crosswalk marking the carrier's entrance. If every stop line and crosswalk is observed not to mark it, s must instead be that close to the intersection the carrier enters.
    - (b) a railway signal or gate is active over the carrier (lights `flashing`, or gate `lowering` or `down`), and s is within `p.crossing_queue_reach` of a railway crossing it does not occupy.
- `purposes := [.standingOrParking]` (from the node).

## Choices the node left open
- **"Is no intersection":** written as no region of kind `intersection` being the same region as `c`. The record's obligation states this guard. I applied the same guard in the applicability, because the record's applicability names "a roadway, one-way roadway or shoulder", and an intersection has no direction anyway.
- **"A red_arrow or yellow_arrow of any direction":** written as a disjunction over the four `ArrowDir` spellings.
- **Witness set member:** `requiredBy` needs a library, so every witness carries a small rule, `WITNESS_FLAGGER_STOP`. It has a case requiring a halt when a flagger directs `stop` over a region s occupies. This makes s5 false in every witness except `branch_4`, where it is true.
- I declared no narrowings of my own.

## Why I finished
The gate returned OK. The one doubt I couldn't settle is recorded in `node_report.json`.
