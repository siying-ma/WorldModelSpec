# NRS_484B_307_4b — task result

**Final verdict: OK** (gate run 2 of 6).

## Gate runs
1. `VACUOUS` — obligation leaf `dev_governs_crossing p w` (the t5 exception re-bound in the
   obligation) moved no witness: every planned witness with a permitting pedestrian head is not
   applicable, so the obligation's copy of the exception was never read. Added `branch_6`–`branch_8`:
   two abutting crosswalks v and w, both directed by a traffic head showing green_arrow(left) alone;
   only w has a pedestrian head. A pedestrian already within v steps onto w. With w's head showing walk
   (`branch_6`) or dont_walk_flashing with countdown (`branch_7`) the result is compliant. Without the
   countdown (`branch_8`) it is violated.
2. `OK` — 26 witnesses; all six no_effect pairs checked against their rules.

## How the rule is written
- Class: `ru_aggregate s "DEF-NRS-484A-165::pedestrian"`.
- t1 "green turn arrow alone": the head `h` (kind `traffic_signal`) shows `green_arrow(d)` for one
  d ∈ {left, right, u_turn} and no other spelling of the indication enumeration. The other arrows count
  as other spellings. `green_arrow(straight)` is not a turn arrow.
- t3 "facing": `dev_governs_crossing h w` for a crosswalk `w` the pedestrian occupies
  (`rel_occupies s w`).
- t5 (lifts_duty): no pedestrian head `p` directing `w` shows `walk`, or `dont_walk_flashing` with
  `dev_pedestrian_signal_countdown`. It is part of the selection of `w` (rule 3c), so it is negated
  inside the region quantifier in both the applicability and the obligation.
- t4: `forallRegion crosswalk w (selected w → ¬ drv_position_enters_region s w)`. The whole selection
  is bound again.
- `purposes := [.deviceInstruction]`. There are no narrowings of my own; the record's t4 narrowing is
  not restated.

## Choices the node left open
- "No other state" is written as the negation of every other indication spelling. As a result, a head
  showing two green turn arrows at once (e.g. left + right) is not "alone".
- `purpose_device_instruction_off`: Core's `purposeControls` requires the paired witness to hold
  **no device**. Because of that, the corner head governing only the approach lanes in the narrative is
  omitted rather than built with an empty crosswalk record. The verdict, not applicable, is the same.
- Added branches: `branch_3` (green_arrow(left) + circular_red → n/a), `branch_4` (green_arrow(straight)
  alone → n/a), `branch_5` (green_arrow(u_turn) alone → violated), and `branch_6`–`branch_8` (above).
- `no_effect_6_broken`: the pedestrian stands still within w for 90 s under dont_walk_steady. The pause
  time value was not visible to this session, so I chose a large margin.

## Why I finished
The gate returned OK.
