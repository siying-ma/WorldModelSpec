# NRS_484B_413_3 — task result

## Final verdict: OK

## Gate runs
1. Skeletons unchanged: `UNUSED_CLAIM`. The harness did not count this run because the files were still the skeletons. It confirmed that the skeletons build.
2. Rule and 10 witnesses written: **OK** ("10 witnesses, 7 names, composes nothing").

## How the rule is written
- **Class of `s`:** `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- **Applicability:**
  - `ru_subject s` (s1);
  - and either the stop, `rises (drv_motion_at_rest s p.halt_speed_tolerance)` (s2), or the onset of a sudden decrease, `rises (kin_accel_longitudinal s ≤ −p.sudden_deceleration)` (s3, the operationalization);
  - and `existsUser t`: t is not s, t is a vehicle of the aggregate, and `drv_interaction_follows t s p.following_heading_tolerance` holds (s6). t is anchored to `s` through the concept.
- **Obligation (s5, meets_duty):**
  - S = `sig_brake_lamp s ∨ sig_hand_signal s stop_or_slow`.
  - slowing = `kin_accel_longitudinal s ≤ −p.deceleration_resolution`.
  - X = `since slowing S`.
  - The obligation is `X ∨ rises (¬X)`. This is exactly "S here, or X at the previous observation". The record asks for slowing "at every observation up to the previous one", and the language has no previous-observation operator, so I used this encoding. The header comment gives the derivation.

## Choices the node left open
- **Slowing at the judged observation itself is not required.** The record says "up to the previous one", and a vehicle's sampled acceleration may read zero at the observation where it comes to rest.
- **Slowing at the signal's own observation is not required.** "From which s has been slowing" is read as the observations after the signal, up to the previous one, because the signal may be given at the onset.
- Neither choice narrows a span, so I declared no narrowings.

## Witnesses
- The planned forbid, permit, idle, blind, branch_1 and branch_2.
- Extra witnesses to exercise every leaf:
  - **branch_3** (compliant): an arm signal at the onset of braking, then slowing until the stop.
  - **branch_4** (compliant): brake lamps lit through the braking and off at the rest observation.
  - **branch_5** (violated): the signal is given, then s coasts for one observation (which breaks the chain), then brakes suddenly with no signal.
  - **branch_6** (not applicable): the road user to the rear is a bicycle.

## Why I finished
The gate returned OK. One doubt about the "previous observation" encoding remains and is recorded in `node_report.json`.
