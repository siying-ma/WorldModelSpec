# LVMC_11_52_130_A16 — task result

**Final verdict: OK** (16 witnesses, 28 names, composes nothing; the gate also noted "1 witness(es) not decided with the run's library as the rule-set members". That note is reported but not judged.)

## Gate runs
1. **VACUOUS**: the s7 device limbs were written twice, once for a lane carrier and once for a non-lane travel-region carrier. The copy over the non-lane carrier had five leaves that no witness moved (crosswalk/stop-line `st_entrance_of`, `st_lane_enters`, railway `dev_governs`). I rewrote s7 as one quantifier over `travel_region` c that s occupies, with a carrier test: c is the same region as some `lane`, or s occupies no lane and c is no `intersection`. The limbs are now written once.
2. **OK**. Afterwards I changed only the header comment.

## How the rule is written
- **Class:** `ru_subject s ∧ ru_aggregate s DEF-NRS-484A-320::vehicle`. `ru.subject` (s1) and the vehicle aggregate (s3) are both claimed.
- **Applicability (s9):** some `elevated_structure` region e with `rel_occupies s e`.
- **Obligation:** `¬at_rest(s, p.halt_speed_tolerance) ∨ s4 ∨ s5 ∨ s6 ∨ s7`. All four exceptions are `meets_duty`.
  - **s4:** ∃ road user t, not s, in the traffic aggregate, with `in_path_ahead s t`, and either the surface gap ≤ p.queue_standstill_gap, or (closest approach within p.conflict_horizon and closest-approach distance < p.conflict_clearance).
  - **s5:** `requiredBy .halt "s"`.
  - **s6:** ∃ `human_direction` device h with role police_officer and indication stop, and h `dev_governs` a `travel_region` that s occupies.
  - **s7:** as the record states. For case (a), the device is a stop sign, or a signal showing circular_red, circular_yellow, flashing_red, or a red_arrow or yellow_arrow in any of the four directions. The place is a stop line or crosswalk that marks c's entrance (within p.stop_point_tolerance), or, where every stop line and crosswalk is observed not to mark it, the intersection c enters. For case (b), a railway signal or gate with lights flashing, or gate lowering or down, governs c, and s is within p.crossing_queue_reach of a railway crossing it does not occupy.
- `purposes := [.standingOrParking]`. The skeleton left this field out; I added it as rule 6d requires.

## Choices the node left open
- `rel_surface_gap` is read without a component (2-argument measure). Its contract says this read is the distance between the bodies.
- "a travel region that is no intersection" is written as no `intersection` region being `.same` as c. "c is a lane or a kind refining it" is written as some `lane` region being `.same` as c.
- No narrowings are declared.

## Witnesses
The layout is an east–west bridge (x 0–100) with lanes 11 (eastbound) and 12 (westbound). s is a car at rest at (50, 2) unless stated otherwise.

The `requiredBy` operator ranges over one small member rule in each witness. Its halt case holds nowhere except in `branch_9`, where it holds everywhere. A member is needed in every witness: with no case requiring a halt, `requiredBy` is unknown.

Branches added:
- **2:** an oncoming car closing within the horizon.
- **3:** a stop sign and stop line.
- **4:** a red signal and crosswalk.
- **5:** a yellow signal, no mark on s's lane, and the intersection the lane enters.
- **6:** railway lights flashing.
- **7:** railway gate down.
- **8:** a police officer directing stop.
- **9:** a rule requiring a halt.
- **10:** a roadway carrier with no lane occupied.

## Why I finished
The gate returned OK. I have no open doubts about the node's mapping.
