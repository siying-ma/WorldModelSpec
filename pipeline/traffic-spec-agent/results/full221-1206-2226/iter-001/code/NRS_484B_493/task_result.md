# NRS_484B_493 — task result

**Final verdict: OK** (11 witnesses, 19 names, composes nothing).

## Gate runs
1. `OK` — the first run, on the rule and witnesses as first written. No further edits.

(Before that run, I mistakenly sent one shell command that was not the gate command. The hook refused it and nothing ran.)

## How the node is written
- **Class of s (w2, w4):** `ru_subject s ∧ ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- **w6:** `asm "asm.within_city_limits"`.
- **w5:** there is a `one_way_roadway` w that s occupies. It lies (`st_on_way`) on a `highway` h. For each `road_edge` e on h, its side comes from the sign of the cross product `dir(w) × (ref(e) − pos(s))`. Here `dir(w)` is `st_lane_direction` (x, y), `ref(e)` is `st_region_geometry` (x, y) and `pos(s)` is `kin_position` (x, y). A positive value means left, a negative value means right. s is on the left-hand side when there is a left edge eL on h such that, for every right edge eR on h, `st_region_geometry_distance s eL < st_region_geometry_distance s eR`.
- **w1 (inside the same w and h):** one of two conditions holds:
  - a `regulatory_sign` d with code no_standing, no_parking or no_stopping, where `prim_conditions_hold d s` holds and d governs (`dev_governs`) a `travel_region` that s occupies; or
  - a `curb_zone` of kind no_parking or no_stopping, lying on h, that s occupies.
- **w3:** `¬ drv_motion_standing s [p.halt_speed_tolerance]`.
- **Purposes:** `[.standingOrParking, .deviceInstruction]`. The node declares both, but the skeleton's `Rule` literal had no `purposes` field, so I added it.
- **Narrowings:** none. The record fixes every reading I used.

## Choices left open
- **Placement of the w1 notice:** I put it inside the w/h quantifiers so that the curb zone's "lying on h" refers to the same highway h as the left-hand-side test.
- **Branch witness:** I added `branch_3` (violated): no sign, and a no_parking curb zone on h that s overlaps gives the notice. Without it, no witness would exercise the curb-zone limb.
- **`blind` witness:** its scenes keep w's direction, and the manifest masks `st.lane_direction`, as the node plans.

## Why I finished
The gate returned `OK`. I have no open doubt beyond what the record already discloses: the side of an edge is read from the edge's reference point, which the record names as the rule's reading.
