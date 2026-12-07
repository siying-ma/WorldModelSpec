# LVMC_11_60_090 — task result

**Final verdict: OK** (8 witnesses, 13 names, composes nothing)

## Gate runs
1. `WITNESS_FAIL` (counted). The rule was written, but the witnesses were still the harness skeletons: the scenes were empty and the subject track was missing. Everything before the witness stage passed. **Change:** wrote all the witnesses.
2. (Not counted.) I ran the gate again by mistake on files that had not changed. It gave the same result.
3. `WITNESS_FAIL` (counted). The trace lint rejected `permit` and `branch_1`: the cab kept its heading while its yaw rate was non-zero. **Change:** at k = 49..56 the heading now turns step by step, using rational unit vectors from Pythagorean triples, between east and south. The positions now follow the turn. X2's top edge moved to y = -25.5 so the cab no longer only touches it. I moved the `branch_1` window to match.
4. (Not counted.) Another accidental re-run on unchanged files.
5. **OK** (counted).

## How the rule is written (no narrowing of my own)
- **v1:** `ru_taxicab s`.
- **v7:** `asm.within_city_limits`.
- **Judged observation (v4/v8):** s leaves an intersection x (`drv_position_leaves_region s x`).
- **v6, the latest entry e into x:** `since (¬enters s x) (enters s x ∧ Φ)`.
- **v2/v3/v8, inside Φ:** there is a curb zone r of kind `taxicab_stand` where `rises (¬A r)` holds at e, with `A r := since (¬∃ intersection y. enters s y) (leaves s r)`.
  - `rises (¬A r)` at e means `A r` held at the observation before e and not at e.
  - Since s enters x at e, this says s left the stand at an observation strictly before e and entered no intersection between that leaving and e. This is the record's "at some earlier observation … entered no intersection between that leaving and e" exactly.
- **v5, inside Φ:** there is a `regulatory_sign` d with code `right_turn_only` that either:
  - governs a `travel_region` l that s occupies and that enters x (`st_lane_enters l x`), or
  - governs x itself.
- **v4, the obligation:** for every intersection x, the whole selection above (written again, rule 3c) implies `drv_motion_heading_change_since_entry(s, x; p.heading_since_step_carla_scene_graph) ≤ −p.turn_heading_min`.
- **Purpose:** `purposes := [.deviceInstruction]`, as the record declares. The skeleton had left it out.

## Witnesses
- **Sampling:** 50 ms, the reading's step.
- **Layout:** a taxicab stand on the curb of eastbound lane L1. L1 enters X1, and a `right_turn_only` sign governs L1.
- **forbid / purpose_on:** the cab goes straight. Heading change is 0° against the −45° bound: violated.
- **permit:** a −90° right turn, so 45° past the bound: compliant.
- **idle / purpose_off:** the same as forbid without the sign: not applicable.
- **blind:** forbid with `kin.yaw_rate` masked: unknown.
- **branch_1:** a right turn at X1, then straight through X2, whose approach L3 is also signed.
  - The window covers only X2's entry onward, so the instant judged compliant at X1 is excluded.
  - X2 is not the first intersection after the stand, so the result is not applicable.
- **branch_2 (added):** the sign governs X1 itself rather than the lane. This exercises the `dev_governs d x` leaf: violated.

## Why I finished
The gate returned OK. I have no doubts open about the record's mapping.
