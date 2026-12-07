# NRS_484B_307_7a_o2 — task result

**Final verdict: OK** (gate run 3 of 6): "11 witnesses, 14 names, composes nothing; reported, not
judged: 4 witness(es) not decided with the run's library as the rule-set members".

## Gate runs
1. **WITNESS_FAIL**
   - `blind` was unknown for `absent_atom:st_lane_enters` as well as for the masked `dev.governs`. The cause: the `travel_region` quantifier also reaches intersection 10, which has no approach record. While the car was in x, that leaf was undecided next to the masked governance.
   - `purpose_device_instruction_off` still held a device. The paired control needs the same scenes with no device at all.
   - Changes: I first tried giving the intersection a lane record "enters no intersection". I rebuilt `purpose_off` with no devices and added `branch_5` to carry its original narrative (the arrow governs only lane 21).
2. **WITNESS_FAIL**: the adapter refuses a lane record on an intersection. Changes:
   - Removed that record.
   - Rebuilt `blind` so the car is still on lane 20, about to turn, and never in x. The pedestrian crosses a new south crosswalk 41, which is recorded as marking the entrance of lanes 20 and 21.
   - Shortened lanes 20 and 21 to end at y = −14.
   - Moved the turning car's t0 to (2.5, −12), so it still overlaps lane 20 and x.
3. **OK**. After this run I edited only the witness header comment.

## How the rule is written
- **Class (e2/e5):** `ru_aggregate` with `DEF-NRS-484A-285::traffic` and `DEF-NRS-484A-320::vehicle`.
- **Applicability (e1, e3):** ∃ traffic_signal h, ∃ intersection x, ∃ travel_region c, such that:
  - `st_lane_enters c x`
  - `dev_governs h c`
  - facing: `rel_occupies s c`, or (`rel_occupies s x` and `since (occ s x) (occ s c)`). The `since` part is "having last entered it from such a carrier".
  - h shows `flashing_yellow_arrow` with left, right or u_turn.
- **Obligation:** for every h, x, c satisfying the same whole selection (rule 3c), and every road user o, if all of the following hold:
  - o is a `DEF-NRS-484A-165::pedestrian` and not s
  - o occupies x, or occupies a crosswalk k with `st_entrance_of k c2` and `st_lane_enters c2 x`
  - `lawful (purpose deviceInstruction) o`
  - `prim_closest_approach_within s o H`
  - `prim_closest_approach_distance s o H < clearance`

  then s must be `drv_motion_at_rest` (halt tolerance) or have `kin_accel_longitudinal ≤ −p.conflict_response_deceleration`.
- **Other fields:** `purposes := [.deviceInstruction]`. No narrowings; the record left no reading open that I had to choose.

## Witnesses
- Planned: forbid, permit, idle, blind, purpose_on, purpose_off, branch_1.
- Added:
  - `branch_2`: the pedestrian is against a steady don't-walk, so not lawful; compliant.
  - `branch_3`: the car is still on c and the pedestrian is within x; violated.
  - `branch_4`: the car decelerates at the conflict; compliant.
  - `branch_5`: the arrow governs only the neighbouring lane; not applicable.
- `setMembers` holds a small pedestrian-signal rule (purpose deviceInstruction), so `lawful` is decided without the library.
- **Deviations from the planned narratives (required by the gate or adapter):**
  - `purpose_device_instruction_off` has no devices at all; its planned narrative is carried by `branch_5`.
  - In `blind` the car is approaching the turn, not yet turning, and the pedestrian is in the crosswalk across its approach.
  - In `branch_1` the pedestrian who closes on the halted car is walking within the intersection, not in the crosswalk.

## Why I finished
The gate returned OK. I've recorded the remaining doubts in `node_report.json`.
