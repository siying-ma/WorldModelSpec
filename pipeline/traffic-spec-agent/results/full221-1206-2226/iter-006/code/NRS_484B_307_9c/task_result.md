# NRS_484B_307_9c — task result

**Final verdict: OK** (26 witnesses; all six no_effect pairs checked beside their rules).

## Gate runs
1. `DECLARATION_MISMATCH` (skeleton, not counted): `purposes` was empty. Set `purposes := [.deviceInstruction]` and wrote the formulas and all witnesses.
2. `WITNESS_FAIL`: "purpose device_instruction: the second witness holds a device". `purpose_device_instruction_off` had the head present with an empty `governsCrossing` record, as its narrative says. The purpose control wants the `_on` scenes with no device, so I removed the device from that trace.
3. `OK`.

## How the rule is written
- Class: `ru_aggregate s "DEF-NRS-484A-165::pedestrian"`.
- `selected w`: `s` overlaps crosswalk `w`, **and** some `traffic_signal` head `h` with `dev_governs_crossing h w` shows `circular_red` plus a green arrow pointing `left`, `right` or `u_turn` (c1+c3), **and** no `pedestrian_signal` head `d` with `dev_governs_crossing d w` shows `walk`, or `dont_walk_flashing` with its countdown (c5, `lifts_duty`, negated).
- Applicability: `∃ crosswalk w, selected w`.
- Obligation: `∀ crosswalk w, selected w → ¬ drv_position_enters_region s w`. The whole selection is re-bound here, as rule 3c requires. The c5 exception sits inside the selection because it speaks of the selected crosswalk.
- I made no reading of my own, so `narrowings` is empty. Reading "enter the highway" as entering the crosswalk is the record's own narrowing on c4.

## Witnesses added beyond the plan
- `branch_3`: red with a straight arrow, expected not_applicable. This exercises the turn-arrow leaves.
- `branch_4`: green with a left arrow, expected not_applicable. This exercises the `circular_red` leaf.
- `branch_5` to `branch_8`: two crosswalks, all expected compliant. The pedestrian stays in w and steps into a second crosswalk v that is not selected, so the leaves of the obligation's re-bound selection get exercised. The four ways v is not selected:
  - v has a pedestrian head showing walk.
  - v has a pedestrian head showing dont_walk_flashing with countdown.
  - v's own head shows circular_green with a left arrow.
  - v's own head shows red with a straight arrow.
- In `no_effect_6_broken` the pedestrian stands still for 88 s. I could not read `p.pedestrian_crossing_pause_time`, so I picked a long margin.

## Why I finished
The gate returned OK. One doubt remains about the purpose-off witness; it is recorded in `node_report.json`.
