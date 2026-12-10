# NRS_484B_560_3_o1 — task result

**Final verdict: OK** (7 witnesses; composes nothing; the gate notes that 6 witnesses were "reported, not judged" with the run's library standing in as the rule-set members, which is informational only).

## Gate runs
1. `WITNESS_FAIL`: branch_3 (crossing with no boundary and occupancy stated explicitly) is not a trace the adapter can produce, because when occupancy is observed, every structure needs a boundary. I switched to a car with no outline.
2. `WITNESS_FAIL`: the adapter can't produce a track with observed occupancy but no footprint either. I removed branch_3 to see whether the leaf was needed.
3. `VACUOUS`: applicability leaf `rel_occupies s c`. Any trace the adapter can produce that observes occupancy also defines the ground distance, which is zero on overlap. So the "overlaps" disjunct can only decide where the distance is unobserved. I added branch_3 back with `st.region_geometry` absent from its manifest: the car is halted on the crossing in the left lane and the occupancy alone puts it at the crossing. Expected result: violated.
4. `OK`.

## How the rule is written
- Class (f4): `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- Applicability (f2 ∧ f3): `requiredBy halt s` ∧ ∃ region `c` of kind `railway_crossing` with `st_railway_crossing_kind c railroad` ∧ (`rel_occupies s c` ∨ `st_region_geometry_distance s c ≤ p.crossing_queue_reach`).
- Obligation (f5, f6): ∃ lane `l` occupied by s, lying (`st_on_way`) on a highway `h` that s occupies, such that either
  - (a) no lane is `l`'s right neighbour (`st_lane_adjacency l right r` is false for every lane `r`), and for every left neighbour `ll`, `drv_position_lateral_intrusion s ll ≤ p.lane_intrusion_tolerance`; or
  - (b) some right neighbour `rr` of `l` is occupied by a road user `o ≠ s` with `rel_longitudinal_overlap s o > 0`.

  Using ∃ over the occupied lanes gives the record's rule that, across several lanes, the duty is met where it is met for one of them.
- Choices: none beyond the record's own readings, so `narrowings` is empty. I read "the highway on which it is" as a highway region that s occupies.

## Witnesses
- The setup is two eastbound lanes (11 on the left, 12 on the right) on highway 1, with a railroad crossing 17.75 m ahead of the car's front (the reach is 30 m). A police officer directing stop governs both lanes.
- `setMembers` holds a small rule, `member_officer_stop`, whose `requires halt` case holds for a road user in a lane governed by a stop direction from a person directing traffic.
- forbid: car in the left lane, right lane empty → violated.
- permit: car in the right lane → compliant.
- idle: no officer, car driving over the crossing → not applicable.
- blind: forbid with `st.lane_adjacency` masked → unknown.
- branch_1: car in the right lane reaching 0.7 m into the left lane → violated (exercises the intrusion bound).
- branch_2: forbid plus another car abreast in the right lane → compliant (exercises `rel_longitudinal_overlap`).
- branch_3: car on the crossing with `st.region_geometry` absent → violated (exercises the `rel_occupies s c` disjunct).

## Why I finished
The gate returned OK. One remark, not a defect: the f3 disjunct "footprint overlaps the crossing" is implied by "within the reach" wherever geometry is observed. It only adds anything for a source that records occupancy without region geometry, and that is what branch_3 shows.
