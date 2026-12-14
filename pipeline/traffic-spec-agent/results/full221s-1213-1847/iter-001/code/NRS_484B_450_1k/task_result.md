# NRS_484B_450_1k — task result

**Final verdict: OK** (22 witnesses; the gate notes, without judging them, that 6 witnesses are not decided when the run's library stands in for the rule-set members).

## Gate runs
1. **CHECK_FAIL**: `st_lane_enters` on the s7 carrier `c`, which ranges over `travel_region`, was missing the lane-first guard. I added `st_lane c ∨ ¬∃ lane lx. rel_occupies s lx ∧ st_lane_enters lx x` and the witness `branch_14` (the carrier is a shoulder approach segment and s occupies no lane).
2. **VACUOUS**: two guard leaves were never exercised: `st_on_way l2 h` (the s9 "occupies no lane" guard) and `st_lane_enters lx x` (the s7 lane-first guard). I added `branch_15`, where s is on the north shoulder overlapping a lane that lies on a different highway, and `branch_16`, where s straddles a lane that enters no intersection and a shoulder that does enter one.
3. **OK**.

## How the rule is written
- **Class of s:** `ru_aggregate s DEF-NRS-484A-320::vehicle`. The applicability also includes `ru_subject s`, which is the s1 claim.
- **Applicability (s9 + s10):**
  - s occupies some highway h, and an obstruction o of any kind lies on h.
  - s is abreast of o: `prim_region_gap_along s o l = 0` for a lane l on h that s occupies. Where s occupies no lane on h, the same test is made on a travel region r on h that s occupies.
  - A halt there would obstruct traffic: s occupies a lane on h, or `st_region_geometry_distance s o < p.free_passage_width`.
- **Obligation:** `¬ at_rest(s)`, joined by `.or` with four meets_duty exceptions:
  - **s4:** another road user in the traffic aggregate is in s's path ahead within `p.queue_standstill_gap`, or approaches s within `p.conflict_horizon` to a closest-approach centre distance below `p.conflict_clearance`.
  - **s5:** `requiredBy .halt "s"`.
  - **s6:** a police officer directing stop governs a travel region s occupies.
  - **s7:** either of two cases:
    - A stop sign, or a signal head showing circular red, a red arrow or flashing red, governs s's approach carrier c, which enters intersection x. s's body is within `p.stop_point_tolerance` of a stop line or crosswalk recorded as marking c's entrance, or of x itself, and s does not occupy x.
    - A railway signal with lights flashing, or a gate lowering or down, governs a travel region s occupies.
- `purposes := [.standingOrParking]` comes from the node. The harness skeleton had left it out.
- I declared no narrowings.

## Choices the node left open
- **Lane-first guard on the s7 carrier:** the record does not state it, but Core's `st.lane_enters` contract requires it and the gate enforces it.
- **"s's footprint not overlapping x":** I read it as applying to all three marks (stop line, crosswalk and intersection), as the record's sentence places it. It is filed as a doubt in `node_report.json`.
- **Rule-set member for `requiredBy`:** every witness carries the same small member rule, which requires a halt in a lane governed by a temporary traffic control device. Without it the operator would be unknown. `branch_5` exercises it.

## Why I finished
The gate returned OK, all witnesses pass and every leaf is exercised.
