# LVMC_11_22_070 — task result

**Final verdict: OK** (7 witnesses, 4 names, composes nothing)

## Gate runs
1. OK. This was the first run, on the rule and witnesses as first written.

(Before that run I tried to call the gate command with extra shell syntax by mistake. The harness hook refused it, so the gate never ran and no budget was used.)

## How the rule is written
- Class of `s` (s1): `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- Applicability (s3): `existsRegion "safety_zone" z (rel_occupies s z)`. The region kind carries st.safety_zone, and `rel_occupies` anchors `z` to `s`.
- Obligation (s2): `drv_motion_at_rest s` with `p.halt_speed_tolerance`, judged at every observation.
- Case `within_safety_zone` (requires halt): `shown` is the at-rest concept. `when` is `.tt` because the case's situation is the applicability itself.

## Choices left open
None. The record maps every span directly, and the record already lists its own observable-reading narrowings, so I declared no narrowing of my own.

## Witnesses
The scene is a safety-zone island (x 0–40 m, y −1–1 m) beside a lane (y 2–6 m), with one car (half-extent 2 × 1 m) heading east and three observations 1 s apart.
- **forbid:** the car drives across the zone at 10 m/s.
- **permit:** the car is at rest with its front overlapping the zone.
- **idle:** the car drives in the lane, 2 m clear of the zone.
- **blind:** the car moves beside the zone with `rel.occupies` masked.
- **halt / drive / creep:** the car is over the zone at 0, 10 and 1 m/s.

## Why I finished
The gate returned OK on the first run, and no doubt is left open, so there is no `node_report.json`.
