# NRS_484B_270_2b_o2 — task result

## Final verdict
**OK** (gate run 1 of 6): 12 witnesses, 17 names; composes NRS_484B_213_1, NRS_484B_213_2a, NRS_484B_213_2b, NRS_484B_213_2c and NRS_484B_217_2.

## Gate runs
1. `OK`. Only change afterwards: a comment-only header in the rule file that records how each span is written.

## The rule
- Class of s: `ru_aggregate s "DEF-NRS-484A-130::motor_vehicle"`.
- Applicability: there is a road user b, other than s, that satisfies `engaged b`. That means:
  - b belongs to one of the three rider aggregates (B2).
  - b is not at rest and has the same heading as s (B3).
  - s passes alongside b (B1).
  - B7 (one lane): the lane b occupies has a lane-adjacency count of 1. If b occupies no lane, a lane s occupies has count 1.
- Obligation: for every engaged b, both of these hold:
  - `rel_bearing s b "right"` (B8).
  - `rel_surface_gap s b` (the distance) is at least the larger of 3 ft and `kin_speed s × p.bicycle_passing_clearance_per_speed`. "The larger" is written with `Term.cond` (B9/B14).
- Permits case `pass_rider_left_of_centre_or_in_no_passing_zone`:
  - `when`: some engaged b is on s's right at the safe distance, and the pass is safe (B16). Safe means no road user w other than s and b approaches s within `p.passing_completion_time` to a closest-approach distance below `p.conflict_clearance`. s must also comply with the five B12 rules (`.rule`, s ↦ s).
  - `shown`: either s occupies a lane it moves against (B17), or s occupies a travel region governed by a `no_passing` zone sign (B18).
  - The case does not lift any part of the obligation.

## Choices the node left open
None that needed a narrowing:
- The literal "one" (count) is written `.lit (Q.ofInt 1) .count`, because `Units` has no count constructor. The gate accepted it.
- The surface gap is read as the distance between the bodies (no component), as the operationalization says.

## Witnesses
- **Road:** one lane each way, with a shoulder. No highway, intersection, crest or elevated structure is built, and s's road curvature is 0. This keeps the composed rules from being engaged.
- **Planned scenarios:** forbid, permit, idle, blind, branch_1 and branch_2, as the node plans them. In permit, s straddles the centre line, which is the positive control for the case.
- **Extra scenarios:**
  - branch_3 and branch_4: an e-bike and an e-scooter rider, both violated.
  - branch_5: the rider is on the shoulder, in no lane, so the second limb of B7 applies; violated.
  - branch_6: two lanes in the rider's direction; not applicable.
  - branch_7: a no-passing zone sign and s staying in its lane, which exercises the zone limb of `shown`; compliant.
  - branch_8: an oncoming car makes the pass unsafe, so the case does not hold, but the duty is met; compliant.

## Why I finished
The gate returned OK, and I have no open doubt about the record's mapping.
