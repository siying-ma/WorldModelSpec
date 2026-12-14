# NRS_484B_307_8c — task result

**Final verdict: OK** (19 witnesses, 27 names, composes nothing)

## Gate runs
1. (uncounted, skeleton) DECLARATION_MISMATCH: the skeleton had no `cases`. I added the node's `turn_on_red` permits case.
2. BUILD_FAIL: a lambda in `idleTrace` had `(k : Int)`, so Lean inferred `k : Int` against `List.range`. Fixed by annotating `fun (k : Nat)`.
3. CHECK_FAIL: the other road user's carrier `k` was ranged over `travel_region` without the lanes-first guard. I added `st_lane k ∨ ¬∃ lane lk. rel_occupies u lk ∧ st_lane_enters lk x`.
4. WITNESS_FAIL: the highway structures had no boundary, and the trace lint requires one wherever occupancy is observed. I gave highways 100 and 101 rectangular boundaries.
5. (uncounted: two accidental repeat runs on unchanged files, which returned the same result)
6. VACUOUS on four obligation leaves: `st_on_way ow h` and `st_on_way md h` in the obligation's copy of the selection, and the two leaves of the lanes-first guard. I added `branch_15` (violated). In it, a median lies on the subject's own highway and a one-way roadway lies on a third highway, so both tests on the intersecting highway now decide the verdict. The other vehicle straddles a roadway approach segment on green and an exit lane, so the guard now decides as well.
7. OK.

## Choices the node left open
- **c2 "the signal"**: the rule requires some head governing the approach lane, as well as every governing head showing `circular_red` and no other indication. Without the first condition, a lane with no signal would vacuously count as "red alone".
- **Approach carrier c**: quantified over `lane` only. Both turn branches of the record require c to be a lane, so taking carriers "lanes first" over `travel_region` would select the same carriers. `st.travel_region` is still used for the other user's carrier in c19.
- **c8/c15 "occupies x having entered it from such a carrier c"**: written as "in x at every observation since the observation at which s entered x (`drv_position_enters_region`) while c's heads showed the red alone". The "from c" part comes from `halted`: since its halt on c, s has occupied c or x at every observation.
- **c4 timing**: `since (occ s c ∨ occ s x) (at_rest ∧ redAlone c ∧ occ s c ∧ markOK c x)`. The mark falls back from the stop line to the crosswalk to the edge of x, as the record orders it. Each fallback is guarded by `¬∃` of the previous mark recorded as marking c.
- **c14 "lane of ordinal 1"**: the node declares no literal, so I could not write the figure 1. Instead, the rule says no lane is c's left neighbour of the same direction (`st_lane_adjacency [c, "left", ln]`). The `st.lane_adjacency` contract makes this pair false on the left of a lane of ordinal 1, and a recorded neighbour decides it. I declared no narrowing because this is a condition span; it is listed as a doubt.
- **c10/c17 sense of the one-way direction**: the cross product of the unit lane directions, c × o, is below zero for "to the right" and above zero for "to the left".
- **c19 timing**: the green indication of the other user's carrier is read at the judged observation. For a user already in x, the carrier is the one it occupied, outside x, at the last observation before it entered x (`since (occ u x) (occ u k ∧ ¬occ u x)`).
- **Obligation**: it repeats the whole selection of (x, c) and requires `yields x` for every selected pair.
- **Case `turn_on_red`**: `when` is the yielding condition (the obligation), and `shown` is s in a selected x since its entry.

## Witnesses
These are the planned scenarios (forbid, permit, idle, blind, branch_1–3) plus my additions:
- branch_4: red with a green right arrow, so not the red alone (not applicable)
- branch_5: cross street one-way to the right (violated)
- branch_6: crosswalk as the mark (violated)
- branch_7: edge of x as the mark (violated)
- branch_8: halted beyond the tolerance from the line (not applicable)
- branch_9: at rest with a pedestrian in conflict (compliant)
- branch_10: green cross traffic on its approach lane (violated)
- branch_11: decelerating with a conflict (compliant)
- branch_12: halted with the body over the line (not applicable)
- branch_13: median on the cross street (not applicable)
- branch_14: rolled past the line without stopping (not applicable)
- branch_15: described in gate run 6 (violated)

## Why I finished
The gate returned OK. The open doubts are in `node_report.json`.
