# NRS_484B_400_1_o2 — task result

**Final verdict: OK** (6 witnesses, 10 names, composes nothing).

## Gate runs
1. Skeleton as written by the harness → `UNUSED_CLAIM` (not counted against the budget).
2. Rule and the five planned witnesses written → `VACUOUS`: the leaves of c1 restated inside the
   obligation's selection of x (turn-lane side, its entry into x, the approach lane's occupancy and
   entry, the direction dot product) moved no witness. With a single intersection, a scene where c1
   is true makes the applicability false, so the obligation's copy is never read.
3. Added witness `branch_2` (compliant): two adjacent intersections entered at once, both declared
   right-turn targets; one has no right turn lane on the approach and is entered from the extreme
   right lane, the other has a right turn lane on the approach and is entered from a non-extreme
   lane, so the duty is not owed there → **OK**.

## How the rule is written
- Class: `ru_aggregate(s, "DEF-NRS-484A-320::vehicle")`.
- Applicability: there is an intersection x such that `drv_position_enters_region(s, x)`,
  `intent int.right_turn s x` (read at the judged observation), and no region of kind `turn_lane`
  t with `st_turn_lane_side(t, right)`, `st_lane_enters(t, x)` and a direction dot product
  (`st_lane_direction` x/y components, unit vectors) of at least `p.following_heading_tolerance`
  with an approach lane a. An approach lane is a `lane`, turn lanes included, that s occupies and
  that enters x.
- Obligation: for every intersection x with that same selection (restated whole, per rule 3c),
  s occupies a `lane` c that enters x and whose `st_lane_adjacency` ordinal equals its count.

## Choices left open
- I declared no narrowing. The record states the direction comparison, the approach-lane
  definition and the ordinal = count reading, and I wrote them as stated.
- The dot product is written as the sum of component products of the two normalised directions.
- Lane kinds: `lane` quantifiers cover turn lanes (refinement), as the record's "approach lane"
  does not exclude them.

## Witnesses
Northbound approach lanes entering an intersection at y = 0. s is 4.8 m × 1.8 m at 5 m/s and
first overlaps the intersection at t = 2 s.
- forbid: s is in the left lane (ordinal 1 of 2).
- permit: s is in the right lane (2 of 2).
- idle: `int.right_turn` is declared false.
- blind: as forbid, with `st.lane_adjacency` masked.
- branch_1: a right turn lane (3 of 3) is beside the through lane s uses.
- branch_2: described above.

## Why I finished
The gate returned OK, and I have no doubt left open about the node's mapping.
