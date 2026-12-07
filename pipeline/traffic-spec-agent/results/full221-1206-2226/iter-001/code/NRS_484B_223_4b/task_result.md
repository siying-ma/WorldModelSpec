# NRS_484B_223_4b — task result

**Final verdict: OK** (9 witnesses, composes nothing)

## Gate runs
1. (uncounted, ×3) UNUSED_CLAIM — I ran the gate on the untouched skeletons. Two of these runs were accidental; none counted against the budget.
2. **VACUOUS**: obligation leaf `st_turn_lane_side n right` (the neighbour's side in the "single" test) did not change any witness's verdict. I added `branch_5`, where lane 11 beside the right turn lane is a *left* turn lane, so lane 12 is still the single right turn lane and a straight crossing is violated.
3. **OK**.

## How the rule is written
- **Class**: `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- **Applicability**: some region `x` of kind `intersection` such that `drv_position_leaves_region s x` holds here, and
  `since (¬ enters s x) (enters s x ∧ ∃ l:turn_lane. rel_occupies s l ∧ st_turn_lane_side l right ∧ st_lane_enters l x ∧ single l)`.
  - `single l` is: no region `n` of kind `turn_lane` with `st_lane_adjacency l left n ∨ st_lane_adjacency l right n` and `st_turn_lane_side n right`.
- **Obligation**: for every intersection `x` with the same full selection,
  `|drv_motion_heading_change_since_entry s x [p.heading_since_step_carla_scene_graph]| ≥ p.turn_heading_min`.
- **Choices the node left open**:
  - I used the past operator `since` for "the observation at which s last entered x". Its semantics are standard: ψ at some earlier observation, φ at every one after it up to now.
  - Any qualifying lane occupied at entry raises the duty, following st.lane_enters' contract.
- **Narrowings**: I declared none. Every reading is the record's own.

## Witnesses
The approach has two lanes: 11 (through) and 12 (right turn), both entering intersection 20. The vehicle has half-length 2 m and half-width 1 m. There is a scene every 50 ms (equal to the step bound), at 0.5 m per scene.

| Witness | Expected | What happens |
|---|---|---|
| forbid | violated | Straight from lane 12; heading change is 0°. |
| permit | compliant | Quarter-circle right turn: 20 scenes at −90 deg/s, so −90° in total. |
| idle | not applicable | Straight from lane 11. |
| blind | unknown | The permit trace with `kin.yaw_rate` masked. |
| branch_1 | not applicable | Dual right turn lanes; s comes from 12, whose left neighbour is also a right turn lane. |
| branch_2 | not applicable | Dual right turn lanes; s comes from 11, whose right neighbour is also a right turn lane. |
| branch_3 | not applicable | Lane 12 is a left turn lane. |
| branch_4 | not applicable | Lane 12 is recorded as entering no intersection. |
| branch_5 | violated | The neighbour is a left turn lane, so lane 12 is still single. |

## Why I finished
The gate returned OK, and I found no defect in the node.
