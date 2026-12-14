# NRS_484B_403_2 — task result

**Final verdict: OK** (8 witnesses, 11 names, composes nothing).

## Gate runs
1. `WITNESS_FAIL` — every turning witness kept a cardinal heading while its yaw rate said it turned
   ("not a trace the adapter can produce"). Changed: the U-turn's heading now rotates 18° per
   observation (cos/sin to 10⁻⁶), with positions integrated along it at 0.8 m/s. The permit's
   lane-keeping correction now rotates 3°, 6°, 3°, 0°.
2. `OK`.

## The rule
- Class: `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- Applicability (f2, occasion `some_moment`, window boundary):
  `onceWithin .time p.u_turn_window s (underWay ∧ signGoverns)`, where
  - `underWay` is `|kin_yaw_rate s| > p.yaw_rate_resolution`;
  - `signGoverns` means some `regulatory_sign` d has `dev_regulatory_sign_code d no_u_turn`, `prim_conditions_hold d s`,
    and governs a `travel_region` r that s occupies (`dev_governs d r ∧ rel_occupies s r`).
- Obligation (f4): `¬(rises (drv_motion_turns_to_opposite_direction s [p.u_turn_window, p.u_turn_heading_min]) ∧ ∃ highway h, rel_occupies s h)`.
  The duty is violated at the U-turn's recognition, and only on a highway.
- `purposes := [.deviceInstruction]` (the skeleton lacked the field; the node declares it).
- No narrowings of my own.

## Choices the node left open
- **Where the recognition and the highway footprint go.** I put them in the obligation, not the
  applicability. If the turn's recognition were in the applicability, the obligation could never be
  met, and `permit` could never be compliant. The rule therefore applies while the sign governs s's
  region during yaw above the resolution. It is violated at a recognized U-turn on a highway and
  met otherwise.
- **`under_way` "in the turn's sense".** I wrote this as the magnitude of the yaw rate only. Inside
  `onceWithin`, a formula cannot refer to the sign of the heading change recognized at the judged
  observation. The node claims neither `prim.heading_change` nor the heading-since step parameter,
  so the sense could not be stated with the claimed names. I recorded this as a doubt.
- **The `permit` witness.** For the rule to apply, s's yaw rate must exceed the resolution in the
  governed lane. So "drives straight through" is built with a small lane-keeping correction
  (±3 deg/s, at most 6° of heading change). With no yaw at all, the scene would be not applicable.

## Why I finished
The gate returned OK on the second run. Two doubts remain and are recorded in `node_report.json`.
