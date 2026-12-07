# drv.interaction.follows — task result

## Final verdict: OK

## Gate runs
1. `UNUSED_CLAIM` (the skeletons as written, not counted against the budget).
2. `OK` — 3 witnesses, 4 names, reads 4 atom(s). Changed before this run: I wrote the body and the three witnesses.

## Body
`rel_ahead_behind_in_lane b a ∧ rel_same_direction a b [heading_tolerance] ∧
 ¬ ∃ road user c. (rel_ahead_behind_in_lane c a ∧ rel_ahead_behind_in_lane b c ∧
   ∃ region l of kind lane. rel_occupies a l ∧ rel_occupies b l ∧ rel_occupies c l)`

## Choices the record left open
- I added no `same` exclusion of a and b from the quantifier over third road users. A road user is never ahead of itself, so neither a nor b can satisfy "between". This is how the spelling is written, not a narrowing.
- The lane quantifier is `existsRegion (.lit "lane")`. It covers st.lane, the kinds refining it, and regions that may be lanes, as the contract says ("st.lane, or a kind refining it").
- I declared no narrowings.

## Witnesses
- **holds:** car 3 is ahead of a through crossing lane 20 and behind b through crossing lane 30. Its footprint is on neither lane 10 nor any other lane that a and b share, so it does not count as between them.
- **fails:** car 3 sits in lane 10 between a and b.
- **blind:** `rel.ahead_behind_in_lane` and `rel.occupies` are masked.

## Why I finished
The gate returned OK.
