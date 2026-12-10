# NRS_484B_307_7a_o3 — task result

**Final verdict: OK** (10 witnesses, 14 names, composes nothing).

## Gate runs
1. (uncounted, skeletons unchanged) `DECLARATION_MISMATCH`: `purposes [] ≠ ['device_instruction']`.
   The skeleton did not declare the node's purpose. Added `purposes := [.deviceInstruction]` (rule 6d),
   then wrote the formulas and the witnesses.
2. `OK`.

## How the rule is written
- **Class (c3/c8):** `ru_aggregate s "DEF-NRS-484A-285::traffic"` ∧ `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- **c1 (+c2 residue):** a `traffic_signal` device `d` with `dev_traffic_signal_shows d "flashing_yellow_arrow(<dir>)"`,
  one disjunct for each of the four directions. Other indications shown with it are not read (c2 is the residue).
- **c4:** a `travel_region` carrier `c` that `s` occupies, with `st_lane_enters c x`, the contract's guard
  (`st_lane c`, or no `lane` `l` that `s` occupies enters `x`), and `dev_governs d c`.
- **c6:** a single `since`:
  `since (occ s x ∧ ¬enters s x) (facing(x) ∧ (¬occ s x ∨ enters s x))`. This holds in two cases. In the
  first, `s` is on the approach under the arrow, outside `x`. In the second, `s` is inside `x`: it entered
  at an observation where it occupied such a carrier under the arrow, and it has been in `x` with no new
  entry since then. Both cases match the record's applicability. I chose this form so that the
  approach condition appears only once.
- **c11:** `o` is another road user (`¬ same o s`) of the traffic aggregate with `rel_occupies o x`. This is
  the record's observable reading, so it is not restated as a narrowing.
- **c10:** for each such `o`, the following must not all hold at once:
  - `prim_closest_approach_within s o p.conflict_horizon`
  - `prim_closest_approach_distance s o p.conflict_horizon < p.conflict_clearance`
  - `s` is not at rest (`drv_motion_at_rest s p.halt_speed_tolerance`)
  - `s` is not braking hard: `kin_accel_longitudinal s ≤ -p.conflict_response_deceleration` is false.
- **Obligation:** follows rule 3c. For every `intersection` `x`, it re-applies the full selection from the
  applicability and then states the c10 condition for every `o`.
- **Narrowings added:** none.

## Choices the node left open
- **When "entered it from such a carrier" is checked:** at the observation of entry. At that observation
  the footprint overlaps both the carrier and the intersection, and the arrow is displayed. This follows
  the record's words "at an observation at which a head governing that carrier displayed …".
- **"Slowing at a deceleration of at least p":** written as signed longitudinal acceleration
  `≤ -p.conflict_response_deceleration`.

## Witnesses
These are the planned ones (forbid, permit, idle, blind, branch_1, purpose on/off) plus three extra
branches:
- **branch_2 (violated):** the duty applies while `s` is still on the approach lane, outside the intersection.
- **branch_3 (violated):** the approach carrier is a roadway segment, not a lane. `s` also straddles a lane
  that enters no intersection, and another lane on the roadway does enter it. This exercises both leaves
  of the lane guard.
- **branch_4 (compliant):** `s` brakes at 3 m/s² during a close approach, which exercises the deceleration
  leaf.

The purpose pair uses the same scenes and differs only in whether the device is present.

## Why I finished
The gate returned OK. One doubt is left open and is recorded in `node_report.json`: c6 is checked only
at the sampled entry observation.
