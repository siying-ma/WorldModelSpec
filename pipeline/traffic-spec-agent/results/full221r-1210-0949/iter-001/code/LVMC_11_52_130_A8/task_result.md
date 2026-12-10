# LVMC_11_52_130_A8 — task result

**Final verdict: OK** (21 witnesses, 29 names, composes nothing). The gate also printed: "reported, not judged: 1 witness(es) not decided with the run's library as the rule-set members".

## Gate runs
1. **VACUOUS**: three leaves were not exercised by any witness. Two were `st_entrance_of` in the "no stop line / no crosswalk marks c" fallback, and one was `rel_occupies s l` in the "s occupies no lane" guard. The rule built and every witness held. I added:
   - `branch_14` (compliant): a stop line and a crosswalk in the scene mark another lane's entrance. The halt short of the intersection that L enters still counts.
   - `branch_15` (violated): s is in a lane that lies on a roadway. The stop sign and stop line belong to the roadway, so the roadway is not a carrier.
2. **OK**.

## Rule as written
- **Class:** `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- **Applicability:** `ru_subject s` and some `railway_track` k with `st_railway_track_kind k railroad` and `st_region_geometry_distance s k ≤ Units.feet 50`.
- **Obligation:** `¬at_rest` or one of these exceptions (s4, s5, s6, s7), each meets_duty and joined with `.or`:
  - **s4:** some traffic-aggregate road user t ≠ s that is in s's path ahead, where either:
    - the surface gap is ≤ `p.queue_standstill_gap`, or
    - the closest approach comes within `p.conflict_horizon` and its distance is < `p.conflict_clearance`.
  - **s5:** `requiredBy .halt "s"`.
  - **s6:** a police officer's stop direction governs a travel region that s occupies.
  - **s7:** the carrier is a lane s occupies; or, where s occupies no lane, it is a travel region that is not an intersection. Then either:
    - **(a)** a stop sign governs the carrier, or a signal governs it while showing a halting indication. s must be within stop-point tolerance of the stop line or crosswalk that marks the carrier's entrance. If no stop line or crosswalk marks it, s must instead be that close to the intersection the carrier enters.
    - **(b)** a railway signal or gate governs the carrier, with lights flashing or the gate lowering or down. s must be within `p.crossing_queue_reach` of a railway crossing it does not occupy.
- **Purpose:** `purposes := [.standingOrParking]`, as in the node.

## Choices the node left open
- **Where `ru.subject` goes:** I put it in the applicability, as a conjunct `ru_subject s`.
- **Spellings of "red_arrow or yellow_arrow of any direction":** I wrote all four directions for each, as separate `dev_traffic_signal_shows` disjuncts.
- **"No intersection" guard:** written as `¬ ∃ intersection j, same j c`. I used this form so that `same` is not negated inside j's own quantifier.
- **s5 in the witnesses:** each witness carries one small set-member rule (a flagger's stop direction requires a halt). This lets `requiredBy` decide in every witness. `branch_4` exercises it, and also shows that a flagger is not read as a police officer.
- **Narrowings:** I declared none.

## Why I finished
The gate returned OK.
