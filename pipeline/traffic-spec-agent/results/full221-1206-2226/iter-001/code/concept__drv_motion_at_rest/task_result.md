# drv.motion.at_rest — task result

**Final verdict: OK** (3 witnesses, 1 name, reads 1 atom).

## Gate runs
1. `OK` — first run. Body and witnesses as written below; nothing changed after it.

## Body
`.cmp (.measure "kin_speed" [aS]) .le (.param "speed_tolerance")`: the sampled speed of `s` is at
most the tolerance. "at most" → `le`; "exceeds" is its negation; an unobserved speed leaves the
comparison unknown. The only claimed atom, `kin.speed`, is used; no concept is called.

## Choices the record left open
None. No narrowings were declared: the contract fixes both the comparison (`≤`) and its operands.

## Witnesses
- Instance: `speed_tolerance` = 0.1 m/s (`Units.micrometresPerSecond 100000`).
- Scene: an eastbound lane `10` and a stop line `20` (x from 0 to 1 m). Car 1 is a motor vehicle heading east. There are three observations, 1 s apart.
- `holds` (compliant): car 1 stands at the stop line with its centre at x = −3 m and speed 0.
- `fails` (violated): car 1 rolls through at 5 km/h, which is well above the tolerance.
- `blind` (unknown): the same scene as `holds`, with `kin.speed` masked by the manifest.

## Why I finished
The gate returned `OK` on the first run.
