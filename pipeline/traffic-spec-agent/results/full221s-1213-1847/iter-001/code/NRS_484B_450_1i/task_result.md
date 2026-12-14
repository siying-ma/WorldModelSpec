# NRS_484B_450_1i — task result

**Final verdict: OK** (gate run 3 of 6)

## Gate runs
1. `CHECK_FAIL`: the s7 carrier `c` (taken over `travel_region` from s's occupancy) lacked the
   lane-first guard the `st.lane_enters` contract states. Fix: added `laneFirst`, written as the
   gate gave it: `st_lane c ∨ ¬∃ lane ln. rel_occupies s ln ∧ st_lane_enters ln x`.
2. `VACUOUS`: the guard's leaves `rel_occupies s ln` and `st_lane_enters ln x` did not change the
   verdict of any witness. Fix: added witness `branch_9`. In it, s occupies a roadway approach
   segment that enters the intersection and a lane recorded as entering none. A lane beside it,
   which s does not occupy, enters the intersection.
3. `OK`: 15 witnesses. Note from the gate: "1 witness(es) not decided with the run's library as the
   rule-set members" (reported, not judged; this is the s5 `requiredBy` witness `branch_4`, which
   depends on the witness's own set member).

## How the rule is written
- **Class (s1, s3):** `ru_subject s ∧ ru_aggregate s DEF-NRS-484A-320::vehicle`.
- **Applicability (s9):** some region of kind `railway_track` with `st_railway_track_kind = railroad`,
  at a `st_region_geometry_distance` of at most `Units.feet 50`.
- **Obligation (s2 + meets_duty exceptions s4–s7, joined with `or`):** `¬ drv_motion_at_rest(s, p.halt_speed_tolerance)`
  - s4: some traffic user u ≠ s either
    - lies in s's path ahead with a surface gap ≤ `p.queue_standstill_gap`, or
    - approaches s within `p.conflict_horizon` to a closest-approach centre distance < `p.conflict_clearance`;
  - s5: `requiredBy .halt "s"`;
  - s6: a police officer directing stop governs a travel region s occupies;
  - s7: either
    - an active railway signal or gate (lights flashing, or gate lowering or down) governs a travel region s occupies, or
    - a stop sign, or a red, red-arrow or flashing-red signal, governs an approach carrier c of an intersection x. In that case s does not occupy x, and s is within `p.stop_point_tolerance` of one of: a stop line or crosswalk recorded as marking c's entrance, or x itself.
- **Purposes:** `[.standingOrParking]`.
- **Narrowings:** none.

## Choices the node left open
- **Where `ru.subject` goes:** I put it in the class formula, together with the vehicle aggregate.
- **Rail track kind:** the "railroad" kind is read through the attribute atom `st_railway_track_kind`. The region itself is reached with a quantifier over the kind `railway_track`.
- **Surface gap (s4):** `rel_surface_gap` is read without a component, which gives the distance between the bodies, as the record says.
- **Lane-first guard (s7):** the gate required it (see run 1). It reads `st.lane` (`st_lane` and a quantifier over `lane`), which the node does not claim. The gate accepted this without `UNCLAIMED_ATOM`.
- **s5 witnesses:** `requiredBy` ranges over one small set-member rule in the witness file. It requires a halt where a railroad flagger directs stop on a travel region the road user occupies. `branch_4` uses it, and the same scene also shows that a railroad flagger is not read as a police officer.

## Why I finished
The gate returned OK. Two doubts about whether the rule says what the record means are in `node_report.json`.
