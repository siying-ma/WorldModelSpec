# NRS_484B_450_1a — task result

## Final verdict: OK

## Gate runs
1. **OK**: 15 witnesses, 23 names, composes nothing. The gate also said: "reported, not judged: 4 witness(es) not decided with the run's library as the rule-set members". The witnesses are judged against their own `setMembers`. Against the run's library, `requiredBy` cannot decide 4 of them, so they were reported but not judged.

## How the rule is written
- **Class (s4):** `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- **Applicability:** `ru_subject s` (s2) ∧ some `sidewalk` region s occupies (s12). s11 and s14 are residues with scope none, so nothing is written for them.
- **Obligation:** `¬ at_rest(s, p.halt_speed_tolerance)` ∨ the four exceptions. All four are `meets_duty`, placed beside the duty.
  - **s5 (conflict):** some road user o ≠ s of `DEF-NRS-484A-285::traffic` that satisfies one of two limbs:
    - `in_path_ahead(s, o)` ∧ `rel_surface_gap(s, o)` ≤ p.queue_standstill_gap. The gap is read as a distance, using the two-argument form of the measure.
    - `prim_closest_approach_within(s, o, p.conflict_horizon)` ∧ `prim_closest_approach_distance(s, o, p.conflict_horizon)` < p.conflict_clearance.
  - **s6 (law):** `requiredBy .halt "s"`.
  - **s7 (police officer):** some travel region s occupies is governed by a `human_direction` device whose role is police_officer and whose indication is stop.
  - **s8 (device):** some travel region c that s occupies meets all of the following:
    - It is governed by a stop sign, or by a traffic signal showing circular_red, red_arrow (all four directions, in disjuncts) or flashing_red.
    - s occupies no intersection that c enters, and no crosswalk that marks c's entrance.
    - s is within p.stop_point_tolerance (`st_region_geometry_distance`) of one of these: a stop line marking c's entrance, a crosswalk marking c's entrance, or the intersection c enters.
- `purposes := [.standingOrParking]` is from the node.

## Choices the node left open
- **No narrowing was declared.**
- **red_arrow:** the record names it without a direction, so all four arrow directions are written.
- **ru_subject (s2):** placed in the applicability.

## Witnesses
The scenes are on a sidewalk strip, with a lane south of it or a southbound approach lane. The required `requiredBy` member is `flaggerHalt`, written in the witness file: a vehicle must halt where a flagger's stop direction governs a travel region it occupies.

Beyond the planned scenarios, I added these branch witnesses:

| Witness | Scene | Expected |
|---|---|---|
| branch_3 | The law exception: the flagger member applies, and no police officer directs s | compliant |
| branch_4 | Stop sign; s is near the stop line | compliant |
| branch_5 | A car closes on s; the closest-approach limb decides | compliant |
| branch_6 | Red signal; s is near the crosswalk | compliant |
| branch_7 | Red signal; s's front stands on the crosswalk | violated |
| branch_8 | Stop sign; s is near the intersection | compliant |
| branch_9 | Stop sign; s's front is in the intersection | violated |

## Doubt left open (also in node_report.json)
- **s8 carrier choice:** the device exception quantifies existentially over the carrier c, as the record states. The `st.lane_enters` contract says something different: where a road user occupies several approach carriers, the duty is owed through each one, and lanes come before roadways. The record does not state that guard, so I did not write it.

## Why I finished
The gate returned OK on the first run.
