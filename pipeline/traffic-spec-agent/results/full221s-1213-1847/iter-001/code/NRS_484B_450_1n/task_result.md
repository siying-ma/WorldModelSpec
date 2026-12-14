# NRS_484B_450_1n — task result

**Final verdict: OK** (3 of 6 gate runs used: "18 witnesses, 27 names, composes nothing"; the gate reported 1 witness as "not decided with the run's library as the rule-set members", which it lists as reported but does not judge).

## Gate runs
1. **CHECK_FAIL**: `st_lane_enters` on carrier `c`, which ranges over `travel_region`, had no lane-first guard. Fix: added `laneFirst := st_lane c ∨ ¬∃ lane l. rel_occupies s l ∧ st_lane_enters l i`, as the `st.lane_enters` contract and the gate prescribe.
2. **VACUOUS**: the guard's inner leaves (`rel_occupies s l`, `st_lane_enters l i`) moved no witness. Fix: added `branch_12`. In it, s halts on a roadway recorded as the directed approach segment entering the intersection. It overlaps an auxiliary lane that enters no intersection, and an unoccupied far lane does enter it.
3. **OK**.

## How the rule is written
- **Class:** `ru_subject s ∧ ru_aggregate s "DEF-NRS-484A-320::vehicle"` (s1, s2).
- **Applicability (t1, with e5 and e6 negated):**
  - There is a `driveway_or_alley_entrance` of kind driveway, private_road or property whose distance from s's body (`st_region_geometry_distance`) is ≤ `Units.feet 5`.
  - And it is not the case that s carries `ru_official_vehicle`, has `ru_official_vehicle_kind` postal, and has `fact.on_official_business` declared.
  - The class atom is read beside the kind so that a vehicle with no official class decides e5 false; otherwise the kind being unobserved would leave the applicability unknown.
  - c1 is a residue.
- **Obligation:** `¬at_rest(s)`, or any of the following:
  - **e1:** there is some road user o ≠ s in the traffic aggregate that either
    - is in s's path ahead (`in_path_ahead`) with surface gap ≤ `p.queue_standstill_gap`, or
    - comes within `p.conflict_horizon` (`closest_approach_within`) with closest-approach distance < `p.conflict_clearance`.
  - **e2:** `requiredBy .halt "s"`.
  - **e3:** a police_officer direction with indication stop governs a travel region that s occupies.
  - **e4:** s occupies a carrier c that enters an intersection i (with the lane-first guard) and does not occupy i, and both of these hold:
    - **The instruction:** a stop sign, or a signal showing circular_red, red_arrow (any direction), flashing_red or circular_yellow, governs c or i.
    - **The mark:** s is within `p.stop_point_tolerance` of one of these:
      - a stop line recorded as marking c;
      - a crosswalk recorded as marking c;
      - the intersection i, where no stop line or crosswalk of the scene marks c.
- `purposes := [.standingOrParking]` is set, as the node declares.

## Choices left open
- **"governs" in e4:** read as governing the carrier *or* the intersection. The `dev.governs` contract says control of the intersection is read through the governed carrier, with governance of the intersection itself read only beside it.
- **Red-arrow directions:** red_arrow is written as four disjuncts, one per direction.
- **No narrowings were declared.**

## Witnesses
- The planned witnesses are forbid, permit, idle, blind, branch_1, branch_2, branch_3 and the purpose pair.
- I added these to exercise every leaf:
  - branch_4: e1 approach limb.
  - branch_5 to branch_8 and branch_12: the e4 alternatives (stop sign or signal, governing the carrier or the intersection; stop line, crosswalk, or the intersection when nothing marks the carrier; the guard).
  - branch_9: e3.
  - branch_10: e2.
  - branch_11: an alley entrance, which gives not applicable.
- Every witness carries one small set member for `requiredBy`: a halt required where a circular_red signal governs a travel region the road user occupies.

## Why I finished
The gate returned OK. Doubts I could not settle are in `node_report.json`.
