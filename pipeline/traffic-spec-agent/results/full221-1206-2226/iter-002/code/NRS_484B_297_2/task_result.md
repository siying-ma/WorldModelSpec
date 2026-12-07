# NRS_484B_297_2 — task result

**Final verdict: OK** (10 witnesses, composes NRS_484B_297_6_o1, NRS_484B_297_6_o2)

## Gate runs
1. `VACUOUS` — obligation leaf `st_on_way w h` (the sidewalk test inside the obligation's re-bound
   selection) was moved by no witness. That test only matters when the rule applies through one
   highway while the pedestrian also walks along a carrier of another highway that has a sidewalk
   within reach. Added `branch_6`: two overlapping ways, L on h (east, sidewalk W on h within 3 m)
   and L2 on h2 (west, no sidewalk), with the pedestrian on both.
2. `WITNESS_FAIL` — `branch_6` came out violated. The scene was wrong: the pedestrian walked west on
   the west-directed L2, which is *with* traffic. Changed it to walk east: against L2, and with L,
   where the sidewalk on h removes the duty.
3. `OK`.

(One earlier shell call that was not the gate command was refused by the hook before it ran. It
did not run the gate.)

## How the rule is written
- Class: `ru_aggregate s "DEF-NRS-484A-165::pedestrian"`.
- Applicability: some `highway` h, and some carrier c of kind `lane`, `shoulder` or
  `bicycle_lane_or_path` (one region quantifier per kind, joined by `or`), such that
  `st_on_way c h ∧ rel_occupies s c ∧ drv_motion_moves_along_carrier s c (p.halt_speed_tolerance,
  p.pedestrian_along_way_tolerance)`. Also every `sidewalk` w with `st_on_way w h` has
  `st_region_geometry_distance s w` not at most `p.sidewalk_reach`. Each of NRS_484B_297_6_o1/o2
  enters as `.not (.ruleApplies … [("s","s")])`.
- Obligation: for every highway h and every carrier c of each of the three kinds, the whole
  selection (c on h, s occupies c, s moves along c, no sidewalk on h within reach) implies
  `drv_motion_moves_against_carrier s c`, with the same parameters.

## Choices left open
- None beyond the record's own reading. No narrowing declared.
- The three carrier kinds are separate quantifiers rather than one quantifier over a shared parent
  kind: the record names exactly these three, and `travel_region` would also cover other kinds.

## Witnesses
`forbid`, `permit`, `idle`, `blind` (masks `st.lane_direction`), `branch_1` and `branch_2` follow
the plan. The extra branches cover the remaining leaves:
- `branch_3`: bicycle lane, walking with its direction → violated.
- `branch_4`: shoulder, walking with its direction → violated.
- `branch_5`: bicycle lane, walking against its direction → compliant.
- `branch_6`: the two-highway scene above → compliant.

## Why I finished
The gate returned OK and the rule writes the node as it maps it. No doubt is left open.
