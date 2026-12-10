# NRS_484B_267_1c — task result

## Final verdict: WITNESS_FAIL (node defect: the declared purpose `device_instruction` cannot be met)

## Gate runs
1. **WITNESS_FAIL** —
   `purpose device_instruction: the two witnesses differ in more than their devices`;
   `purpose device_instruction: the first witness holds no device`.
   Every other check passed: build, static checks, anchoring, declarations, claims, all 13
   witnesses' verdicts, the case controls and the stop controls (halt / drive / creep).
   I made no further change: no rule written as the node maps it can pass this control (see below).

## What was written
- Class of `s` (c5): `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- Applicability: `∃ e ≠ s` such that `holdsFor .time p.pull_over_time s (approach e s)`, and no
  police officer's direction (`human_direction` device with role `police_officer`) governs a
  travel region s occupies (c6, lifts_duty, negated).
  `approach e s` = (`ru_aggregate e AEV` ∨ (`ru_official_vehicle e` ∧ kind `regulatory_agency`)) ∧
  `sig_warning_lamp e red flashing front` ∧ `prim_closest_approach_within e s horizon` ∧
  closest-approach distance < `p.siren_warning_clearance`.
- Obligation: `drv_motion_at_rest s p.halt_speed_tolerance` ∧ `.rule "NRS_484B_267_1b_o1" [(s,s)]`.
- Case `until_passed` (requires halt): `when := .tt`, `shown := at_rest`. Purposes: `[.deviceInstruction]`.
- Choices the node left open: e is quantified outside the window, so the same vehicle's approach
  must hold throughout `p.pull_over_time` (as the record's applicability says). I declared no
  narrowings.
- Witnesses: one scene family on a four-lane eastbound carriageway. e decelerates from behind in
  the adjacent lane, so its immediate approach holds at every observation from t = 0 to t = 9 s,
  whatever s does. s is at rest until t = 7 s and then moves at the witness's speed. There are
  four branch witnesses: a regulatory-agency official vehicle; a police officer directing the
  lane s is in; e too far to the side to come within the clearance; e ahead and drawing away.

## Why I finished — the node is wrong (span c7, `purposes`)
The node declares the purpose `device_instruction` on c7 / `until_passed`. Core's control for that
purpose (`Scenario.purposeControls`, `Evidence/Builders.lean`) needs two witnesses that are the
same scenes except for their **devices** (`sameButDevices`). The first must hold a device and be
violated; the second must hold no device and not be violated.

In this rule the instruction is the emergency vehicle's **lit red flashing front warning lamp**
(`sig.warning_lamp` on road user e). That is a road user's signal, not a `Device`. The only device
the rule reads is the police officer's direction (c6), which *lifts* the duty. Removing every
device therefore can never turn a violation into a non-violation. The planned
`purpose_device_instruction_off` witness ("e shows no lit warning lamp") differs from the `on`
witness in a road user's signals, not in devices, so it fails `sameButDevices` by construction. No
formula faithful to the record can satisfy both controls.

**What the plan agent must change:** drop the `device_instruction` purpose and its two paired
witnesses from this node. A lamp on an emergency vehicle is no traffic-control device. If the
library needs a purpose for "an instruction given by another road user's warning signal", that is
a Core/ontology question, not something to express through `deviceInstruction`.

## Second point for the planner (c8, composition with NRS_484B_267_1b_o1)
The obligation conjoins `.rule "NRS_484B_267_1b_o1" {s↦s}`, which is evaluated at the same
observation. 1b_o1 is engaged only at an observation where the approach **rises**. This rule
applies only where the approach has **held for `p.pull_over_time`**. So, for the same emergency
vehicle, 1b_o1 is never engaged where this rule applies, and the conjunct is satisfied whenever
1b_o1 is not engaged. It can be falsified only by a second emergency vehicle whose approach rises
at that very observation.

"In such position" is therefore effectively not checked. The gate did not flag it, but the plan
should decide whether c8 needs a different composition, for example a position-only rule or
concept evaluated at the judged observation.
