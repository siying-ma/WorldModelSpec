# NRS_484B_490 — task result

**Final verdict: OK** (13 witnesses, 18 names, composes nothing).

## Gate runs
1. `OK` on the first run. Nothing changed after it.

(One earlier shell call was a malformed attempt that the hook refused before the gate ran. It was not a gate run.)

## The rule
- Class of `s`: `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- Applicability (v3, v6, v2, v1):
  - `ru_subject s`, and
  - there is a highway `h` that `s` occupies, and a travel region `r` lying on `h` (`st_on_way r h`) that `s` occupies, such that:
    - a zone sign of kind `narrow_highway` that is not an end sign governs `r`, and
    - either a regulatory sign coded `no_parking`, `no_standing` or `no_stopping` governs `r` and its conditions hold for `s` (`prim_conditions_hold`), or `s` occupies a curb zone of kind `no_parking` or `no_stopping` lying on `h`.
- Obligation (v4): `¬at_rest ∨ (doorDuringHalt ∧ sinceRise(at_rest) ≤ p.commercial_loading_dwell_time)`.
  - `at_rest` is `drv_motion_at_rest s [p.halt_speed_tolerance]`.
  - `doorDuringHalt` is `since at_rest (door ∧ at_rest) ∨ until at_rest (door ∧ at_rest)`. This covers a door open now, earlier in the current halt, or later before `s` moves on.
  - `door` is a door open on either side.
- `purposes := [.standingOrParking, .deviceInstruction]`, as the record lists them. The skeleton had no `purposes` field, so I added it.

## Choices left open
- No narrowing was declared. Every formula follows the record's applicability and obligation text.
- The curb-zone limb sits inside the travel-region quantifier, so the narrow-highway zone sign must govern a region `s` occupies in that limb too. The record's applicability states it this way.

## Witnesses
- The planned scenarios: forbid, permit, idle, blind, the four purpose pairs, and branch_1 to branch_3.
- I added two more:
  - **branch_4** (compliant): the door is open only at the first observation of the halt. This exercises the `since` limb.
  - **branch_5** (compliant): the door opens only at the last observation. This exercises the `until` limb.

## Why I finished
The gate returned `OK`, and I found no open doubt about the node's mapping.
