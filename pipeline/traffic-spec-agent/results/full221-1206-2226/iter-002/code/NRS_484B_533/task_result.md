# NRS_484B_533 — task result

**Final verdict: OK** (8 witnesses, 13 names, composes nothing)

## Gate runs
1. `VACUOUS` — obligation leaf `kin_steer_angle > p.steer_angle_resolution` (the left-turn branch of w7)
   moved no decided witness: no witness complied by turning left. Added `branch_2`.
2. `OK`.

(Before run 1 an accidental non-gate shell command was refused by the hook; it did not use a gate run.)

## Rule
- Class: `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- Applicability: `ru_occupant_count s = 0` ∧ `|st_grade s| > p.grade_resolution`.
- Obligation: `¬ drv_motion_standing(s; p.halt_speed_tolerance)` ∨ (engine not running ∧ parking
  brake set ∧ wheels turned). Wheels turned: some highway `h` that `s` occupies, some road edge `e` on `h`
  (`st_on_way`), with either (steer > res ∧ offset(e) > 0) or (steer < −res ∧ offset(e) < 0), and no road
  edge `e2` on `h` with the opposite offset sign strictly nearer s's body (`st_region_geometry_distance`).
- `purposes := [.standingOrParking]`, taken from the node's `purposes`.

## Choices the node left open
- "Its sign equals the sign of the offset" is written as the two sign cases, each with the magnitude
  bound. An edge with a zero offset has no sign, so it is never the edge turned toward. This follows
  the record's words directly, so I declared no narrowing.
- "No road edge … lies nearer" is strict, so when the edges on both sides are equally near, turning toward either complies.

## Witnesses
The scenes have a highway, a right curb 0.3 m from the car's side, and the opposite edge 8 m away.
`forbid`, `permit`, `idle`, `blind`, `branch_1` and the two purpose witnesses follow their planned
narratives. I added `branch_2` (compliant): the car stands 1 m from the left edge with its wheels turned left.

## Why I finished
The gate returned OK, and I have no doubts about the node's mapping left open.
