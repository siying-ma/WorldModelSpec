# NRS_484B_560_3_o2 — task result

## Final verdict

No gate run (0 of 6 used). I stopped the session because the node's mapping is wrong at span **y9**, the `lifts_duty` exception. I did not change the rule file or the witness file. They are still the harness skeletons.

## Why I finished

The record's y9 element is "unless the highway is marked for four or more lanes of traffic". The applicability reads it as:

> the number of lanes (st.travel_region) lying on it delimited by a painted lane marking (st.lane_marking), **counting those whose direction agrees with s's heading (kin.heading, cosine at least p.following_heading_tolerance) and those of the opposite direction**, is at least the literal four.

To say that a lane's direction agrees with, or is opposite to, s's heading, the formula needs the lane's own designated direction. That is the atom **`st.lane_direction`** (measure `st_lane_direction r "x"|"y"`), and the node does not claim it. With only the claimed names (`st.travel_region`, `st.lane_marking`, `st.highway`, `st.on_way`, `rel.occupies`, `kin.heading`), the cosine between a lane and s's heading cannot be written:
- `kin.heading` gives s's heading vector, but no claimed atom gives a vector for the lane to compare it with.
- `prim.region_offset_along` (claimed for y3) reads a carrier's direction internally. It returns only the signed offset of s from a region along that direction, never the direction itself, so it can't state "agrees with s's heading".

So there are only two ways forward, and both are ruled out:
- Using `st_lane_direction` would be an unclaimed atom, which hard rule 2 forbids and the gate would reject as UNCLAIMED_ATOM.
- Dropping the direction condition and counting every marked lane on the highway would leave `kin.heading` unused (UNUSED_CLAIM). It would also write an exception span with a weaker fact than the record states, and rule 2 says an exception span may never be narrowed or weakened. Any other "use" of `kin.heading` (for example, only requiring that s's heading is observed) would be a reading written around a missing atom.

Under hard rule 2, words that a surface atom could carry but the node does not claim are a mapping defect to report. They are not mine to work around or to declare as `no_atom`.

## What the plan agent must change

- **Span y9**: add `st.lane_direction` to the y9 element's atoms. The direction test is then the cosine between `st_lane_direction r` and `kin_heading s`: at least `p.following_heading_tolerance` for lanes of s's direction, or at most its negation for lanes of the opposite direction. Keep the rest as is.
- The rest of the record looks writable with what it claims. This is the form I planned, for the repair session:
  - **Class of s:** `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
  - **y2:** `.requiredBy .halt "s"`. Witnesses would supply `setMembers`, a small rule requiring a halt at a flashing railroad crossing.
  - **y3:** `existsRegion "railway_crossing" r`, with
    - `st_railway_crossing_kind r "railroad"`, and
    - either `rel_occupies s r`, or `existsRegion "travel_region" l` with `rel_occupies s l`, `prim_region_offset_along s r l > 0` and `st_region_geometry_distance s r ≤ p.crossing_queue_reach`.
  - **y9, negated:** `existsRegion "highway" w` with `rel_occupies s w`, then four nested `existsRegion "travel_region"` variables r1–r4. The six pairs are kept apart with `.not (.same ri rj)`. Each ri has:
    - `st_on_way ri w`,
    - a painted marking on its left or right side (`st_lane_marking ri side t`, with t one of broken, solid, double_solid, solid_broken or dotted), and
    - the direction test above.

    The language has no count over regions (`Term.aggregate` ranges over road users only), so "four or more" has to be written as four pairwise-distinct lanes. The plan should be aware of this.
  - **Obligation (y8):** `.not (existsUser u (¬ same s u ∧ ru_aggregate u "DEF-NRS-484A-285::traffic" ∧ drv_interaction_abreast s u [p.following_heading_tolerance, p.adjacent_line_lateral_gap] ∧ (rel_bearing s u "left" ∨ rel_bearing s u "right")))`.

## Choices left open

None made, because the session stopped on the defect.
