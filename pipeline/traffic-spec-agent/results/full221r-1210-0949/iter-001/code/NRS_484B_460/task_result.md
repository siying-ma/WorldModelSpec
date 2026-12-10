# NRS_484B_460 — task result

## Final verdict: WITNESS_FAIL (node defect: purpose `device_instruction` cannot be witnessed under the node's reading)

## Gate runs
1. (uncounted, skeleton files) `DECLARATION_MISMATCH`: purposes [] ≠ ['device_instruction', 'standing_or_parking'].
   Changed: added `purposes := [.deviceInstruction, .standingOrParking]`; wrote the class, applicability and
   obligation; built all 8 planned witnesses plus `branch_1`…`branch_7`.
2. `WITNESS_FAIL`:
   - purpose device_instruction: the two witnesses differ in more than their devices
   - purpose device_instruction: the first witness holds no device

   No other witness was reported: forbid, permit, idle, blind, both standing_or_parking purpose witnesses
   and every branch witness got their expected verdicts.

## How the rule is written
- Class (b4): `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- Applicability (b1, b2): `ru_subject s` ∧ ∃ parking_space p: `angleSpace p`. `angleSpace p` is: s occupies p,
  p lies on a highway h that s occupies (`st_on_way p h`), and either p's `angle_marking` is true, or an
  `angle_parking` regulatory sign governs p (`dev_governs_parking_space`) and its conditions hold for s
  (`prim_conditions_hold`).
- Obligation (b3 + b5, meets_duty): ¬ `drv_motion_at_rest`(s, p.halt_speed_tolerance), or one of these holds:
  - conflict exception: some other user is in s's path ahead (`drv_interaction_in_path_ahead`) with
    `rel_surface_gap` ≤ p.queue_standstill_gap, or approaches s (`prim_closest_approach_within`,
    p.conflict_horizon) to a closest-approach distance < p.conflict_clearance;
  - police exception: a police_officer giving `stop` governs a travel region s occupies;
  - device exception: a stop sign, or a signal showing circular_red / red_arrow(any direction) / flashing_red,
    governs a travel region c that s occupies and that enters an intersection x (`st_lane_enters`). s is off x,
    and s's body is within p.stop_point_tolerance of x, or of a stop line or crosswalk marking c (`st_entrance_of`);
  - indicated-angle exception: for every parking space selected as above (the selection is restated in full),
    `definedWhen angle_marking(p)`, |heading(s)·axis(p)| ≥ p.stall_axis_heading_tolerance.
- Choices the record left open (also in the rule's header):
  - b5 is written for **every** selected space (∀ … →), not for some.
  - The lane-first guard of `st.lane_enters` is not written, because `st.lane` is not claimed.

## Why I finished: the node is wrong (purpose `device_instruction`, spans b1/b5)
The purpose's paired controls need two witnesses in identical scenes apart from devices:
- with the devices: violated;
- with no device: not violated.

The node's reading makes that impossible:
- b5's narrative and obligation read the indicated angle **only** from the space's `angle_marking`, a
  structure attribute ("defined only where p's angle_marking is true (definedWhen: unknown where it is not)").
  The angle_parking sign (a `Device`) only selects the space (b1).
- If `angle_marking` is true, removing every device leaves the space selected by its marking. The halt across the
  axis is still violated, so the "off" witness cannot be non-violated.
- If `angle_marking` is false or unobserved, a space selected only by the sign gives `definedWhen` → unknown, so
  the "on" witness can never be violated.
- No device-only difference therefore turns violated into not violated. The planned
  `purpose_device_instruction_off` narrative changes the space's angle_marking, not a device, so the gate
  rejects it ("the two witnesses differ in more than their devices", "the first witness holds no device").

What the plan agent must change (one of these):
- **Read the indicated angle from the sign as well.** Claim `dev.regulatory_sign` `legend_angle`
  (`dev_regulatory_sign_legend_angle`, with `legend_angle_stated`) for b5, so that a space governed by an
  angle_parking sign whose legend states an angle has a decidable indicated angle without the marking. Plan
  `purpose_device_instruction_on` as: angle_marking false, sign present with a stated legend angle, s at rest at
  another angle. Plan `_off` as the same scenes with no device, which makes the rule not applicable.
- **Or drop the `device_instruction` purpose.** As mapped, the instruction is carried by the pavement marking
  (a structure attribute), not by a traffic-control `Device`.

Other open points for the plan (not blocking):
- b5 does not say whether the duty is owed through every selected space or through some. I wrote "every".
- The `st.lane_enters` lane-first guard needs `st.lane` claimed if the plan wants it.
