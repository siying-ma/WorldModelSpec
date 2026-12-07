# NRS_484D_165_4 — task result

**Final verdict: OK** (5 witnesses, 4 names, composes nothing)

## Gate runs
1. `UNUSED_CLAIM drv_motion_at_rest` — the applicability called only `drv_motion_standing` (which
   itself calls `drv.motion.at_rest`); the gate requires the claimed concept to be called directly.
   Changed d3 to `drv_motion_at_rest s ∧ drv_motion_standing s`, both with `p.halt_speed_tolerance`.
2. `OK`.

(One earlier shell call was refused by the hook before reaching the gate; it was not a gate run.)

## The rule
- class of `s` (d4): `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- applicability: d3 `drv_motion_at_rest s ∧ drv_motion_standing s` (tolerance `p.halt_speed_tolerance`)
  ∧ d1 `¬ sig_headlamp s off`.
- obligation (d5): `sig_headlamp s low_beam`.
- No narrowings, residues, compositions or literals.

## Choices left open
- The record claims both `drv.motion.at_rest` and `drv.motion.standing` on d3. Standing entails at
  rest, so the conjunction is equivalent to standing alone — the record's applicability. Doing it
  this way doesn't narrow anything; the at_rest conjunct is only there because the gate requires
  every claim to be called directly. I recorded this as a doubt in `node_report.json`.

## Witnesses
A car (motor vehicle) on an east-bound roadway, observed 3 times one second apart. In the
standing scenes its speed is 0 m/s (tolerance 0.1) and no door is open. In idle it drives at 10 m/s
with high beam. Headlamp: forbid high_beam → violated; permit low_beam → compliant; blind
unobserved and masked → unknown; branch_1 off → not applicable.

## Why I finished
The gate returned OK.
