# drv.motion.moves_across_carrier — task result

**Final verdict: OK** (3 witnesses, 3 names, reads 3 atoms)

## Gate runs
1. OK — first run; nothing changed after it.

## Body
`kin_speed u > speed_tolerance  ∧  |vx·dx + vy·dy| ≤ perpendicular_tolerance · kin_speed u`,
with `(vx, vy)` from `kin_velocity u` and `(dx, dy)` from `st_lane_direction c`. The accessor
already normalises the direction. The bound is written as a product, not as a division by the
speed.

## Choices the record left open
- None needed a narrowing. The contract states every comparison and which way it goes: "exceeding" is `gt`, and
  "at most" is `le`.
- Unknowns come straight from the atoms. A missing velocity, speed or direction, or a carrier
  with no direction, makes the result unknown.

## Witnesses
- Lane 100: x from 0 to 30 m, y from 0 to 4 m, direction east. Pedestrian (track 1) walks at
  1 m/s; 3 observations, 1 s apart.
- `holds`: heading north. The component along the axis is 0. Result: compliant.
- `fails`: heading (3/5, 4/5). The component along the axis is 0.6, which is more than 0.1 × 1.
  Result: violated.
- `blind`: the same trace as `holds`, with `kin.velocity` masked. Result: unknown.
- Instance values: speed_tolerance 0.1 m/s, perpendicular_tolerance 1/10.

## Why I finished
The gate returned OK on the first run.
