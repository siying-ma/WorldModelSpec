# NRS_484B_450_1l — task result

**Final verdict: OK** (14 witnesses, 28 names, composes nothing; the gate notes that 3 witnesses are
"reported, not judged" because they are not decided when the run's library is used as the rule-set
members).

## Gate runs
1. DECLARATION_MISMATCH. This was the untouched skeleton, so the run was not counted. It was missing
   `purposes` and the rule-set operator.
2. CHECK_FAIL, "units: compares m^2 with m". s11's opposite-sign test is `bearing_lat(v,s) × offset(v,e) < 0`,
   and I had compared that product with a zero in metres. Changed the zero to `zeroMetres × zeroMetres`.
3. UNUSED_CLAIM `ru_subject`. Added `ru_subject s` as the first conjunct of the applicability.
4. **OK**.

## Choices the node left open
- **s11 "highway side":** I wrote the opposite sign of the lateral bearing of s from v and of edge e's
  lateral offset from v as their product being negative. This covers either side of v, including the
  left curb of a one-way road, without an extra disjunct. It is false when either value is zero.
- **s5:** the queue gap is `rel_surface_gap s u` read without a component, which is the distance
  between the bodies.
- **s8:** "red_arrow" is written as four disjuncts, one for each arrow direction (left, right,
  straight, u_turn). The carrier ranges over `travel_region`, as the record says.
- **s6 (`requiredBy .halt "s"`):** the witnesses give a member rule in `setMembers`. It requires a halt
  when a flagger's direction "stop" governs a travel region the vehicle occupies. `branch_3` uses it,
  and it also shows that a flagger is not read as a police officer.
- **Added witnesses** so every leaf decides some witness:
  - `branch_3`: s6, requiredBy
  - `branch_4`: s5, queue in the path ahead
  - `branch_5`: s5, closest approach
  - `branch_6`: stop sign and stop line
  - `branch_7`: red signal and crosswalk
  - `branch_8`: red signal and distance to the intersection
- No narrowings were declared.

## Doubts left open
These are also in `node_report.json`:
- **s8:** I did not write the `st.lane_enters` lane-first guard for carriers taken over
  `travel_region`, because the node does not claim `st.lane`.
- **s11:** the zero I compare the product with is written in m².

## Why I finished
The gate returned OK on run 4.
