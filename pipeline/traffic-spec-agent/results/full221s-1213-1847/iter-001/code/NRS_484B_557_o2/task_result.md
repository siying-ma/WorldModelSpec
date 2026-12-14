# NRS_484B_557_o2 — task result

**Final verdict: OK** (9 witnesses, 13 names, composes nothing).

## Gate runs
1. Skeletons unchanged, so the run was not counted: DECLARATION_MISMATCH (cases and purposes missing).
   Then I wrote the rule, the case `conflict_after_stop` (requires halt), the purpose `deviceInstruction` and all nine witnesses.
2. VACUOUS: applicability leaf `rel_occupies s c` (the "or on c" half of "within 50 ft of c or on c").
   I added a `branch_1` witness: at the last instant s's outline is not recorded but its occupancy is.
3. WITNESS_FAIL: the adapter cannot produce a trace where occupancy is observed but the footprint is not.
   So the disjunct can never decide. By `st.region_geometry`'s contract the distance is zero where the footprint overlaps the region, and occupancy exists only where the footprint, and so the distance, is defined.
   I dropped the disjunct, which is an equivalent form and not a narrowing, and removed `branch_1`.
4. **OK.**

## How the rule is written
- Class: `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- Applicability: there is a `railway_crossing` region c of kind `railroad`, and `since (dist(s,c) ≤ 50 ft) halt`.
  - `halt` = `drv_motion_at_rest s` ∧ 15 ft ≤ dist(s,c) ≤ 50 ft ∧ a `stop_sign` device d governs a `travel_region` r that s occupies.
  - r lies on a `highway` h on which c also lies.
- Obligation: `at_rest s ∨ ¬ ∃ o ≠ s. prim_closest_approach_within(s,o,horizon) ∧ prim_closest_approach_distance(s,o,horizon) < clearance`.
- Case `conflict_after_stop`: `shown` = `at_rest s`, `when` = the conflict.

## Choices the node left open
- **"Afterward" as `since`**: the halt observation counts, and so does the present one. This follows the record's applicability exactly.
- **"Or on c" dropped**: written as the distance bound alone, as explained in gate run 3. This is equivalent, so no narrowing is declared.
- **No narrowings of my own.**

## Witness geometry
Full detail is in the witness header.
- **The stop trio:** the conflicting road user is a rail vehicle whose constant-velocity line runs through s's centre.
  - The primitives read centres only, and a train on the crossing track can never come within the 2.5 m centre clearance of a body halted 15 ft or more back.
  - So a real train's conflict would depend on s's own motion, which the stop controls forbid.
  - The forbid and purpose witnesses use a realistic westbound train on the track, which meets s at the crossing.
- This is recorded as a doubt in `node_report.json`.

## Why I finished
The gate returned OK. The doubts I could not settle are in `node_report.json`.
