# NRS_486_351_1 — task result

**Final verdict: OK** (10 witnesses, 7 atom names, no compositions), on gate run 2 of 6.

## Gate runs
1. `UNUSED_CLAIM ru_subject`: the claimed `ru.subject` (h1) was not written. I added `ru_subject s` as a conjunct of the class of `s`.
2. `OK`.

## How the node is written
- **Class of `s` (h1, h4):** `ru_subject s ∧ (ru_aggregate s DEF-NRS-486-041::motorcycle ∨ ru_aggregate s DEF-NRS-486-038::moped)`.
- **Applicability (h2, h3):** `¬ fact.driven_by_police_officer_on_duty [s]`, the lifts_duty exception negated, `∧ ∃ lane L, rel_occupies s L`. The second conjunct is the h3 observable reading: s's footprint is on a lane.
- **Obligation (h5):** `¬ ∃ v1 v2 (users) ∃ L1 L2 (lanes)` such that all of the following hold:
  - v1 and v2 are distinct from s and from each other, and L1 ≠ L2.
  - Both are in `DEF-NRS-484A-320::vehicle`.
  - `rel_occupies v1 L1` and `rel_occupies v2 L2`.
  - The lanes are adjacent: `st_lane_adjacency L1 left L2 ∨ st_lane_adjacency L1 right L2`, or `rel_occupies s L1 ∧ rel_occupies s L2`.
  - `rel_longitudinal_overlap s v > 0` for each of v1 and v2.
  - `rel_bearing s v1 left` and `rel_bearing s v2 right`.
  
  No motion condition is added, because the words say "moving or stationary".

## Choices the node left open
- **Where `ru_subject` goes:** I put it in the binder's class, since h1 is a subject span. It could also have gone in the applicability; the result is the same in every witness.
- **Which side the neighbour is on:** the record says "neighbours (st.lane_adjacency)" without naming a side, so both sides are written as a disjunction. This is not a narrowing.
- **Distinct lanes:** written as `¬ same L1 L2`, as the record states ("L1 and L2, distinct").
- `narrowings` is empty. I chose no reading of my own beyond the record.

## Witnesses
Besides the six planned ones (forbid, permit, idle, blind, branch_1, branch_2), I added four so that every limb of the lane test is exercised:
- **branch_3 (violated):** the lanes are neighbours only on the left side. s rides against the lanes' direction, inside one lane.
- **branch_4 (violated):** s straddles opposing lanes that have no recorded neighbour, so only the "straddles both lanes" limb holds.
- **branch_5 (compliant):** s is in the middle of three lanes, between cars in the outer two lanes, which are not neighbours.
- **branch_6 (compliant):** one of the two road users beside s is a bicycle, which is not in the vehicle aggregate.

In `blind`, occupancy is stated explicitly, so masking the heading leaves the applicability decided and only the bearing and overlap are unknown.

## Why I finished
The gate returned OK. I have no remaining doubt about the node's mapping.
