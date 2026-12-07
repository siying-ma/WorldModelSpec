# LVMC_11_52_300 — task result

## Final verdict: OK

## Gate runs
1. (A first shell call that was not the gate command was refused by the hook. It did not run the gate.)
2. Gate run 1: **OK**. 6 witnesses, 6 names, composes nothing. Nothing was changed after it.

## The rule as written
- Class of `s` (s4): `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- Applicability:
  - `ru_subject s` (s2);
  - `¬ ru_aggregate s "DEF-NRS-484A-130::motor_vehicle"` (s1, lifts_duty, negated);
  - `drv_motion_standing s [p.halt_speed_tolerance]` (s3);
  - `∃ h : highway, rel_occupies s h` (s5);
  - `asm.within_city_limits` (s6) and `asm.between_one_am_and_six_am` (s8).
- Obligation (s3/s7): `¬ (sinceRise (standing ∧ ∃ h : highway, rel_occupies s h) > 30 min)`.
  - The 30 minutes is `Units.minutes 30` as a `.second` literal.
  - The highway selection is written again in full inside the counted period, as hard rule 3c requires.
- `purposes := [.standingOrParking]` comes from the node's `purposes`. The skeleton did not include it.
- No narrowings of my own. The record's narrowings, including counting from the first observation where the period has held since the recording began, already cover the reading.

## Choices the node left open
- `kin.time` is carried only through `Term.sinceRise`, which reads the observations' instants. The record says "read from kin.time", and the gate accepted this without an explicit `kin_time` measure.
- Witnesses:
  - Observations are 10 minutes apart, starting at 02:00 (7 200 000 ms).
  - `forbid`/`halt`: the vehicle stands 40 minutes, which is more than 30.
  - `permit`: it stands 10 minutes.
  - `idle`: a motor vehicle, from 02:20 to 03:00.
  - `blind`: `rel.occupies` is masked.
  - `move`: the vehicle stands from 02:00 to 02:30 and moves at 3 m/s at 02:40.
  - The two purpose witnesses are judged at 02:40 (`window`), as the narratives say. Over the whole trace, `move` is compliant and not violated, which satisfies `purposeControls`.

## Why I finished
The gate returned OK. No defect in the node or in its concepts was found.
