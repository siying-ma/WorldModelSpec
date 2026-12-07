# NRS_484B_307_8a_o2 — task result

**Final verdict: OK** (12 witnesses, composes NRS_484B_307_8d, NRS_484B_307_8c)

## Gate runs
1. Skeleton, not counted: CHECK_FAIL, because the two exception compositions were not read yet.
2. Skeleton again, not counted. I ran it by mistake.
3. First full rule and witnesses: WITNESS_FAIL.
   - `branch_1` came out unknown with `sampling_gap:heading_since`. Its 0.1 s scene spacing is longer than `p.heading_since_step_carla_scene_graph`, which NRS_484B_307_8c's heading change reads.
   - `purpose_device_instruction_off` held a device. The purpose control requires the paired witness to hold no device at all.
   - Changes: `branch_1` was resampled at 25 ms (136 scenes). The off witness now has no device.
4. OK.

## How the rule is written
- **Class (h2):** `ru_aggregate s "DEF-NRS-484A-285::traffic"` ∧ `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- **h3, facing the signal:** some `travel_region` c and some `intersection` x where:
  - `rel_occupies s c`, `st_lane_enters c x` and ¬`rel_occupies s x`;
  - some `traffic_signal` head h has `dev_governs h c`.
- **h1, red alone:** `dev_traffic_signal_shows h circular_red`, and none of the other spellings of the state enumeration. All arrows in all four directions are included, listed in one disjunction under `not`.
- **h7/h8, halt and "until the green signal is shown":**
  `since (¬ shows h circular_green) (drv_position_halted_short_of_entrance_mark s c x [halt tol, stop-point tol] ∧ redAlone h)`
- **h6/h9:** ¬`ruleCase NRS_484B_307_8d proceed_on_unchanging_red {s↦s}` ∧ ¬`ruleCase NRS_484B_307_8c turn_on_red_after_stop {s↦s}`, both in the applicability.
- **Obligation (h7):** `drv_motion_at_rest s` ∨ `drv_motion_standing s`, both with `p.halt_speed_tolerance`.
- **Case `remain_at_rest_on_red`:** requires halt; `shown` = the obligation; `when` = `tt`, because the situation is the applicability with its exceptions.
- **Purposes:** `[.deviceInstruction]`.

## Choices the node left open
- **The `unknown` indication** is counted among the "other states". A head that also reports an unreadable state does not show red alone, so the rule is not applicable there rather than unknown. This is recorded as a doubt.
- **I declared no narrowings.**

## Witnesses added
- `branch_2` (not applicable): red plus a right green arrow is not red alone. This exercises the "no other state" leaf.
- `branch_3` (compliant): the car halts under red, green is shown, and the car is still creeping when red alone returns. The halt is not under the new red, so the later moving instants are not applicable. This exercises the "no green since" leaf.

## Why I finished
The gate returned OK. The remaining doubts are written to `node_report.json`.
