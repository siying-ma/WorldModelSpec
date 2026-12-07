# drv.position.halted_short_of_entrance_mark — task result

## Final verdict: OK

The gate reported `5 witnesses, 10 names, reads 11 atom(s)`.

## Gate runs

1. Three runs on the untouched skeletons gave `UNUSED_CLAIM`. They were not counted against the
   budget. Two of them were accidental: I meant to read files and ran the gate instead.
2. **First counted run: `VACUOUS`.** I had written the body and the three record witnesses
   (holds, fails, blind). The build, the checks and the claims all passed. Leaves 9–16 were flagged:
   the crosswalk place and the intersection-edge place. With only the stop-line narratives, those
   leaves never change a decided verdict. Only `holds` and `fails` count, because `blind` expects
   unknown.
   - **What I changed:** I added two compliant witnesses and left the record's three as they were.
     - `holds_crosswalk`: no stop line. The car is at rest with its body 0.5 m short of a
       crosswalk recorded as marking c.
     - `holds_edge`: no mark is recorded for c. The only stop line and crosswalk mark a westbound
       approach on the far side of x. The car is at rest with its body 0.5 m short of x's edge.
3. **Second counted run: `OK`.**

## Body

```
at_rest(u; speed_tolerance)
∧ st_travel_region(c) ∧ st_intersection(x) ∧ rel_occupies(u,c) ∧ ¬rel_occupies(u,x) ∧ st_lane_enters(c,x)
∧ ( ∃ stop_line l. st_entrance_of(l,c) ∧ ahead(l) ∧ near(l)
  ∨ ∃ crosswalk w. st_entrance_of(w,c) ∧ ¬rel_occupies(u,w) ∧ ahead(w) ∧ near(w)
  ∨ (∀ stop_line l. ¬st_entrance_of(l,c)) ∧ (∀ crosswalk w. ¬st_entrance_of(w,c)) ∧ ahead(x) ∧ near(x) )
```

- `ahead(p)` means `prim_region_offset_along(u,p,c) ≥ 0`.
- `near(p)` means `st_region_geometry_distance(u,p) ≤ stop_point_tolerance`.

## Choices the record left open

- **Kind atoms on the formals.** The element says c is of a kind `st.travel_region` gathers and x is
  an `st.intersection`. I wrote these as the unary kind atoms `st_travel_region c` and
  `st_intersection x`.
- **Stop line overlap.** A stop line taken as the place has no occupancy condition, because the
  contract says "a stop line may be overlapped".
- **x's non-overlap.** It is stated once, in the approach. The edge place does not repeat it.
- **"No mark recorded for c".** I wrote this as universal quantifiers over the scene's stop lines
  and crosswalks with `¬ st_entrance_of`. It is unknown wherever a list of entrances is
  unobserved.
- **No narrowings were declared.**

## Note for the plan

The record's three narratives exercise only the stop-line place. The other two places can only be
exercised by additional decided witnesses. A future record for this concept should plan a
crosswalk-place scenario and an intersection-edge scenario.

## Why I finished

The gate returned OK.
