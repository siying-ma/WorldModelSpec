# NRS_484B_307_8b — task result

**Final verdict: OK** (4 of 6 gate runs used).

## Gate runs
1. `WITNESS_FAIL` — "purpose device_instruction: the second witness holds a device". The
   `purpose_device_instruction_off` scene kept the red head (recording no crosswalk it directs, per
   the narrative). `Build.purposeControls` requires the paired scene to have no device at all, so
   the head was removed from that witness.
2. `VACUOUS` — obligation leaf `dev_governs_crossing p w` (the pedestrian head directing w) moved no
   witness. Added `branch_4` (violated): a pedestrian head showing walk directs only another
   crosswalk (104), not w, so it does not lift the duty.
3. `BUILD_FAIL` — a missing space in the scenario list from my edit; fixed.
4. `OK` — 22 witnesses; all six `no_effect` pairs checked.

## The rule
- Class: `ru_aggregate s "DEF-NRS-484A-165::pedestrian"`.
- Applicability: there is a crosswalk `w` that `s` overlaps (`rel_occupies`), a traffic signal
  head `h` directing it (`dev_governs_crossing h w`) shows `circular_red` alone, and no
  pedestrian head `p` directing `w` shows `walk` or `dont_walk_flashing` with a countdown (n5,
  `lifts_duty`, negated).
- Obligation: for every crosswalk, if that whole selection holds (re-bound, with the n5 exception
  included, per rule 3c, because the exception concerns the selected crosswalk), then
  `¬ drv_position_enters_region s w`.
- `purposes := [.deviceInstruction]` (from the node's `purposes`; the skeleton did not have it).

## Choices the node left open
- "A steady red signal alone" is written as `shows circular_red ∧ ¬(shows any other indication)`.
  The other indications form one negated disjunction over the enumeration: circular_green,
  circular_yellow, flashing_red, flashing_yellow, dark, unknown, and every arrow kind in every
  direction. This is not a narrowing. It is the record's "circular_red and no other state".
- No narrowings declared. The record's n4 narrowing is the plan's and is not repeated in the rule.

## Witnesses added beyond the plan
- `branch_3` (not_applicable): red plus a green right arrow, so the red is not alone.
- `branch_4` (violated): a walk head that directs a different crosswalk.

## Why I finished
The gate returned OK. One gap between a narrative and its witness is recorded in
`node_report.json`: `purpose_device_instruction_off` has no device, because the gate's control
requires that.
