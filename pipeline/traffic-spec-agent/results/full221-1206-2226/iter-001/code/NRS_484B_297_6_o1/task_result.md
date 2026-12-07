# NRS_484B_297_6_o1 — task result

**Final verdict: OK** (8 witnesses, 11 names, composes nothing)

## Gate runs
1. `CHECK_FAIL` — `units: compares m^2 with m`. The "one sign" test of p13 was written as
   `offset_x · offset_w > 0 m`, and the product has unit m². Rewrote it as
   `|offset_x + offset_w| > |offset_w − offset_x|`, which is the same condition (it holds exactly
   when the product is > 0), in metres.
2. `OK`.

After run 2 I changed only the rule's header comment, so the formulas the gate judged did not change.

## Rule
- Class: `ru_aggregate s "DEF-NRS-484A-165::pedestrian"`.
- Applicability:
  - s overlaps no sidewalk; and
  - for some highway h:
    - s occupies a travel region lying on h; and
    - `since (s overlaps no sidewalk) (leftAtObstruction h)`. Here `leftAtObstruction h` means that at that observation:
      - s left a sidewalk lying on h (`drv_position_leaves_region`); and
      - s's body was within `p.obstruction_reach` (`st_region_geometry_distance`) of an impassable section lying on h.
- Obligation: for every highway h, if h is selected as in the applicability (the whole selection, written again), then either:
  - the distance from s to some sidewalk or impassable section lying on h is at most `p.detour_side_offset`; or
  - the (c) exception holds:
    - s occupies a bicycle lane or path lying on h; and
    - some impassable section and some sidewalk lying on h have `prim_region_lateral_offset`s from s of one sign, with the section's magnitude at most the sidewalk's.
- Case `travel_in_bicycle_lane` (permits):
  - `when`: some selected highway h on which the exception holds.
  - `shown`: s occupies a bicycle lane or path.

## Choices left open
- I declared no narrowings. The record's selection and exception are written as it states them.
- The record says the pedestrian "overlaps no sidewalk at the observation". I wrote this as its own conjunct beside the `since`. It only decides the verdict at the observation where the pedestrian leaves the sidewalk.
- The "one sign" test is written without a product, as described under gate run 1.

## Witnesses
The six the node plans: forbid, permit, idle, blind, branch_1 and branch_2. I added two more so that leaves the planned ones don't reach are exercised:
- `branch_3` (expects compliant): the pedestrian makes the detour, returns to the sidewalk, then steps off far from the obstruction. This exercises the `since` condition that s has stayed off every sidewalk.
- `branch_4` (expects not applicable): the pedestrian leaves the sidewalk at the obstruction onto a curb extension, which is another sidewalk. This exercises the conjunct "no sidewalk at the observation".

The permit trace has one observation decided only by the distance to the impassable section and another decided only by the distance to the sidewalk.

## Why I finished
The gate returned OK, and I have no open doubt about the node's mapping.
