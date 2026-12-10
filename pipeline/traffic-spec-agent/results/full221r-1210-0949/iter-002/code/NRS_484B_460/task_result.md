# NRS_484B_460 — task result

**Final verdict: OK** (16 witnesses, 32 names, composes nothing)

## Gate runs
1. **VACUOUS**: the obligation leaves `dev_regulatory_sign_code`, `dev_governs_parking_space` and `prim_conditions_hold` (the sign limb of the b1 selection, re-bound in the b5 `atAngle` quantifier as rule 3c requires) moved no witness. Added `branch_8` (sign governs only the marked space), `branch_9` (a no_parking sign) and `branch_10` (angle_parking sign under a bus-only legend). In each, s stands astride a marked space it is aligned with and an unmarked space next to it.
2. **WITNESS_FAIL**: in `branch_9` I had a no_parking sign carrying `governsParkingSpace`, and the trace lint does not admit that. I changed it to `governsParkingSpace := none`, which leaves the sign's governance of the space unknown and its code decided false.
3. **OK**.

## How the rule is written
- Class: `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- Applicability: `ru_subject s ∧ ∃ parking_space p. angleSpace p`. `angleSpace p` holds when s occupies p, p lies (`st_on_way`) on a highway h that s occupies, and either p's `angle_marking` is true or an angle_parking regulatory sign governs p (`dev_governs_parking_space`) with `prim_conditions_hold d s`.
- Obligation: `¬(at_rest s ∧ ¬haltExcepted) ∨ atAngle`.
  - `haltExcepted` has three limbs:
    - **Conflict with other traffic:** another road user is in s's path ahead with a surface gap ≤ p.queue_standstill_gap, or a closest approach within p.conflict_horizon at a distance < p.conflict_clearance.
    - **Police direction:** a police officer's stop direction governs a travel region s occupies.
    - **Halting device:** a stop sign, or a traffic signal showing circular_red / flashing_red / red_arrow(any direction), governs a travel region c that s occupies. c enters an intersection x that s does not occupy, and s is within p.stop_point_tolerance of a stop line or crosswalk marking c's entrance, or of x.
  - `atAngle`: for every parking space p that satisfies the whole `angleSpace` selection, `definedWhen (angle_marking p) (|heading·axis| ≥ p.stall_axis_heading_tolerance)`.
- `purposes := [.standingOrParking]`. The node declares this purpose and the skeleton had left it out.

## Choices the node left open
- The record says only "red_arrow", with no direction. I wrote it for all four arrow directions, since they are one leaf of one enumeration. I declared no narrowing.
- Branch witnesses 1–10 exercise the exception and sign leaves:
  - branch_1: the sign selects the space in the applicability.
  - branch_2: a vehicle ahead within the standstill gap.
  - branch_3: a closest-approach conflict.
  - branch_4: a police officer.
  - branch_5: a stop sign with a stop line.
  - branch_6: a red signal with a crosswalk.
  - branch_7: a stop sign near the intersection.
  - branch_8 to branch_10: the sign limbs in the obligation.

## Why I finished
The gate returned OK. I wrote the open doubts to `node_report.json`.
