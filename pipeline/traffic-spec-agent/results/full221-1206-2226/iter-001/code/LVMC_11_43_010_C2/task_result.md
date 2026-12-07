# LVMC_11_43_010_C2 — task result

**Final verdict: OK** (6 witnesses, 8 names, composes nothing). 3 of 6 gate runs used.

## Gate runs
1. **WITNESS_FAIL** — The trace lint rejected the turning traces because the heading stayed east while the yaw rate was −100 deg/s (a parallel heading at consecutive scenes must have a whole-turn yaw). **Fix:** on turning traces the heading now alternates between east and the exact unit vector (399/401, −40/401), about 5.7° right of east. The idle trace (yaw 0) keeps a constant heading.
2. **VACUOUS** — The applicability's `rel_occupies s r` leaf inside the intention search was never exercised, because intent was declared at the exit scene itself. **Fix:** intent is now declared only at k = 2…5, just after the entry, so the occupancy chain carries it to the exit. Added `branch_2`: intent is true only before the entry and false after, so the rule does not apply.
3. **OK**

(A stray shell command with `--help` was refused by the hook and did not run the gate.)

## How the rule is written
- **Class:** `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- **Applicability:** `∃ roundabout r`, with three conditions:
  - s leaves r here: `drv_position_leaves_region s r`.
  - It turned right: `drv_motion_heading_change_since_entry s r [p.heading_since_step_carla_scene_graph] ≤ −p.turn_heading_min`.
  - It declared the intent during this visit: `since (occ s r ∨ leaves s r) (intent int.exit s r ∧ (occ ∨ leaves))`. The intent is read only in the past, at some observation of the visit that ends at this exit.
- **Obligation:** `∀ roundabout r`, if r meets that whole selection again (rule 3c), then this must hold: `¬ since (occ ∨ leaves) (occ s r ∧ ¬ ∀ lane l, occ s l → ordinal l = count l)`. In words: at no observation of the visit at which s was on r did s overlap a lane that is not the rightmost. If no lane is mapped under the vehicle, nothing is read against it.

## Choices the node left open
- **Where the history starts:** "from the latest entry" is written as the run of continuous occupancy of r going back from the exit. `drv.position.enters_region` is not claimed, and spelling out its body would copy a concept. One edge case differs: if s leaves r and re-enters at the very next observation, the search runs on into the earlier visit. This is recorded in `node_report.json` as a doubt.
- **Rule 3c:** the obligation quantifies over every roundabout that meets the full selection, so the duty applies to each selected region.
- **Narrowings:** I added none. The record's own c7 reading (every overlapped lane must be the rightmost) is written exactly as stated.

## Witnesses
The setup:
- Roundabout 10 is the rectangle [0,40]×[0,20].
- Lane 11 (ordinal 1 of 2) covers y 10–14 and lane 12 (ordinal 2 of 2) covers y 6–10; both run east.
- s is a motor vehicle sampled every 50 ms. It enters at k = 2 and leaves at k = 24.
- On turning traces the yaw rate is −100 deg/s, about −110° from entry to exit against the 45° threshold.

| Witness | Setup | Verdict |
|---|---|---|
| forbid | s drives in lane 11 | violated |
| permit | s drives in lane 12 | compliant |
| idle | yaw 0 | not applicable |
| blind | `kin.yaw_rate` masked | unknown |
| branch_1 | intent declared false throughout | not applicable |
| branch_2 | intent declared only before the entry | not applicable |

## Why I finished
The gate returned OK. One doubt about where the history starts is left open and recorded in `node_report.json` for review.
