# NRS_484B_307_6a — task result

**Final verdict: OK** (8 witnesses, composes nothing). 2 of 6 gate runs used.

## Gate runs
1. `WITNESS_FAIL` — "purpose device_instruction: the second witness holds a device". The
   `purpose_device_instruction_off` trace had kept the head but made it govern only the
   neighbouring lane 11, as the node's narrative says. `Build.purposeControls` for
   `deviceInstruction` needs the second witness to have the same scenes with **no device**.
   Change: that trace now has no device at all (so no head governs c). Everything else is unchanged.
2. `OK`.

## The rule
- Class of `s`: `ru_aggregate s DEF-NRS-484A-285::traffic ∧ ru_aggregate s DEF-NRS-484A-320::vehicle`.
- `yellowAlone h`: `h` shows `circular_yellow` and none of the other spellings of the
  `dev.traffic_signal` state enumeration. The other spellings are circular_green, circular_red,
  flashing_red, flashing_yellow, dark and unknown, plus the four arrow kinds × four directions.
- `selection(c, x, h)` is the conjunction of:
  - `st_lane_enters c x`
  - `dev_governs h c`
  - `rel_occupies s c ∨ drv_position_leaves_region s c`
  - `h` shows `circular_red`
  - `since red (since yellowAlone (yellowAlone ∧ rel_occupies s c))`

  The last conjunct works as follows. Yellow alone at j rules out red at j, so the outer `since`
  puts j exactly at the observation before the current red's onset. The inner `since` puts the
  subject on c at some observation of the yellow-alone run that ends at j, while the yellow alone
  was shown. That is the record's applicability (c1, c3, c4, c7).
- Applicability: `∃ c:travel_region, ∃ x:intersection, ∃ h:traffic_signal, selection`.
- Obligation: `∀ c, x, h, selection → ¬ drv_position_enters_region s x`. Following rule 3c, the
  whole selection is repeated in the obligation.
- `purposes := [.deviceInstruction]` (the node's purpose). No narrowings, no parameters, no literals.

## Choices the node left open
- "No other state" is spelled out as every other value of the state enumeration, negated.
- `window` on every witness covers the whole trace, because the rule looks back through `since`.

## Witnesses
- **Layout:** lane 10 (c) and lane 11 both run east and enter intersection 30. Exit lane 12
  enters no intersection. Head 100 governs lane 10. The car is 4 m × 2 m and is sampled at 1 s.
- **`forbid` / `purpose_..._on` / `blind`:** yellow, then red, then the car straddles c and x.
  The `blind` witness masks `dev.governs`.
- **`permit`:** the car halts on c with its front 4 m short of x.
- **`idle`:** green throughout.
- **`branch_1`:** the car enters x under yellow, is inside x when the light turns red, and leaves
  onto the exit lane.
- **`branch_2`:** between two observations under red, the car passes wholly from c into x. This
  exercises `leaves_region`.

## Doubt
The planned narrative for `purpose_device_instruction_off` ("the head governs only the
neighbouring lane") could not be built as written. The gate's purpose control needs the device to
be absent, so the witness has no head. It is recorded in `node_report.json`.

## Why I finished
The gate returned `OK` on run 2.
