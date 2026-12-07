# drv.road.priority_way_at — task result

## Final verdict: OK
`3 witnesses, 6 names, reads 9 atom(s); narrowings declared by the coder: 1`

## Gate runs
1. **UNUSED_CLAIM** (skeleton as written by the harness; not counted against the budget). I then wrote the body and the three scenes.
2. **WITNESS_FAIL**: blind was unknown because of `absent_atom:st_lane_enters`, not because of the masked `dev.governs`. The cause: intersection 100 (x) is itself a travel region, so both quantifiers reach it, and no entry is recorded for it.
3. **WITNESS_FAIL**: I tried recording `entersNoIntersection` on the intersection. The adapter rejects that, because only carriers may carry an entry record. I reverted it and fixed the body instead: both quantifiers now exclude x (`not (same c x)`), and I declared this as a narrowing.
4. **OK**.

## Body
`isIntersection(x) ∧ isHighway(h) ∧ st_on_way(x,h) ∧ (∀ travel_region c ≠ x. st_on_way(c,h) ∧ st_lane_enters(c,x) → ¬drv_road_yield_controlled_carrier(c)) ∧ (∃ travel_region d ≠ x. st_lane_enters(d,x) ∧ ¬st_on_way(d,h) ∧ drv_road_yield_controlled_carrier(d))`

## Choices the record left open
- **Kinds of x and h** (`st.intersection`, `st.highway`): each is a conjunct that pins a quantifier of that kind to the formal with `same`. The example concept reads a region's kind the same way.
- **Range of the quantifiers**: the contract states it (every travel region), so the quantifiers stay inside the concept.
- **Narrowing (reading)**, on "travel region that lies on h and enters x": the regions quantified exclude x itself. An intersection is a travel region but not an approach into itself, and the source can never record an entry for one. Without the exclusion, x would leave the verdict unknown whenever its own governance is unobserved.

## Witnesses
The scene is a crossroads. Intersection 100 lies on main street 101 and side street 102. There are four approach lanes (201–204), each recorded as entering 100 and lying on its own way.
- **holds:** stop signs govern the side-street lanes 203 and 204.
- **fails:** an all-way stop, with stop signs on all four lanes.
- **blind:** one stop sign by the side street; `dev.governs` is masked.

## Why I finished
The gate returned OK.
