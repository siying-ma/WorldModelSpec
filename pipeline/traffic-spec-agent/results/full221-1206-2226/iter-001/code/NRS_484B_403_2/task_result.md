# NRS_484B_403_2 — task result

**Final verdict: OK** (12 witnesses, 13 names, composes nothing).

## Gate runs
0. (skeletons, not counted) DECLARATION_MISMATCH — `purposes [] ≠ ['device_instruction']`. Added `purposes := [.deviceInstruction]`.
1. WITNESS_FAIL — "purpose device_instruction: the second witness holds a device". Core's
   `purposeControls` requires `purpose_device_instruction_off` to have **no device at all**, but the
   node's narrative says that witness holds a regulatory sign of another code. I took the device out of
   `purpose_device_instruction_off` and moved the narrative's scene (a no_left_turn sign on s's lane,
   the same turn, not_applicable) into a new witness, `branch_3`.
2. VACUOUS — in the direct "under the device" disjunct of the applicability, the intersection leaves
   (`st_lane_enters`, `rel_occupies s x`, `drv_position_enters_region`) were never exercised. Whenever
   s turns, the window disjunct also holds, so it hides them. I added `branch_4` (compliant): s enters
   x through the governed approach and drives straight across, and only instants wholly inside x are
   judged (window 4–7 s).
3. OK.

## How it is written
- s1: `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- c1 (`underDevice`): `existsDevice regulatory_sign d` with `dev_regulatory_sign_code d no_u_turn`,
  `prim_conditions_hold d s`, `existsRegion travel_region r` with `dev_governs d r`, and either
  `rel_occupies s r` or `existsRegion intersection x` where `st_lane_enters r x`,
  `rel_occupies s x`, and `since (rel_occupies s x) (drv_position_enters_region s x ∧ rel_occupies s r)`.
- Occasion (window, c1 some_moment): U = `|kin_yaw_rate s| > p.yaw_rate_resolution`. Applicability =
  `underDevice ∨ onceWithin time p.u_turn_window s (U ∧ underDevice)`.
- o1: `¬(rises(drv_motion_turns_to_opposite_direction s [p.u_turn_window, p.u_turn_heading_min]) ∧
  onceWithin time p.u_turn_window s (U ∧ underDevice))`. The obligation restates the whole device and
  region selection.
- I added no narrowings: the record left no choice open.

## Choices the node left open
- The witness geometry and figures are mine (described in the witness header). A U-turn is five
  samples at 36 °/s; it is recognized at 144 °, 9 ° past the 135 ° bound. The permit turn is −90 °.
- `occasion_c1_outside` is judged only at t ≥ 4 s, once s is wholly in the ungoverned lane. Before
  that, s is on the governed lane without turning, and the rule applies there and is complied with.
- `purpose_device_instruction_off` holds no device, as Core's paired control requires. The narrative's
  other-code-sign scene is `branch_3`. This is recorded as a doubt in `node_report.json`.

## Why I finished
The gate returned OK on run 3 of 6.
