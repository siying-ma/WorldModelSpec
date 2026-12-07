# LVMC_11_52_050 — task result

**Final verdict: OK** (7 witnesses, 13 names, composes nothing)

## Gate runs
1. `DECLARATION_MISMATCH` — `purposes [] ≠ ['standing_or_parking']`. The skeleton did not declare the
   node's purpose; added `purposes := [.standingOrParking]`.
2. `OK`.

(One stray shell call before run 1 was refused by the hook — it was not a gate run.)

## How the rule is written
- Class of `s`: `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- Applicability: `ru_subject s` ∧ `drv_motion_standing s [p.halt_speed_tolerance]` ∧ (some `highway`
  region or some `alley` region that `s` occupies (`rel_occupies`)).
- Obligation (s5), worked out per side (left/right of the heading of `s`):
  - An edge counts as on a side by the sign of `prim_region_lateral_offset(s, e)` (> 0 left, < 0 right).
    The edge's distance is `st_region_geometry_distance(s, e)`.
  - A road user is close when it is another road user `o` (`¬ same o s`) at rest
    (`drv_motion_at_rest`), abreast (`rel_longitudinal_overlap > 0`), on that side (`rel_bearing` left/right),
    with lateral `rel_surface_gap` under 10 ft.
  - blocked(side) = some edge on the side is under 10 ft away ∨ some road user is close on that side.
  - free(side) = some edge on the side is at least 10 ft away ∧ ¬blocked(side). Given that no edge on
    the side is closer, this is the same as the record's "at least one edge on the side, every edge ≥ 10 ft,
    every abreast road user at rest ≥ 10 ft".
  - obligation = `definedWhen (freeL ∨ freeR ∨ (blockedL ∧ blockedR)) (freeL ∨ freeR)`. This gives
    compliant where one side is free, violated where both sides are blocked, and unknown otherwise, as
    the record states.
- Ten feet is `Units.feet 10`.

## Choices left open
- An edge with a lateral offset of exactly zero (the reference point of `s` inside the edge region) has
  no sign, so it lies on neither side. This follows the record's "sign of". I declared no narrowing:
  every reading used is the record's own.

## Witnesses
- The alley is 5 m wide with edge strips on both sides. The street is 12 m wide with edge strips.
- The car's half-extents are 2.25 × 1 m and its doors are closed (`doorsOpen := some []`).
- forbid / purpose halt: car at rest in the middle of the alley, 1.5 m from each edge.
- purpose move: same scene, with the car moving at 5 m/s.
- permit: car at rest at the right curb of the street (0.2 m from the right edge, 9.8 m from the left).
- idle: car driving along the street at 10 m/s.
- blind: the forbid scene with `st.region_geometry` masked.
- branch_1: the permit scene plus a truck at rest abreast on the left, 2 m away across the heading.

## Why I finished
The gate returned `OK`. I had no doubt about the mapping that needed a `node_report.json`.
