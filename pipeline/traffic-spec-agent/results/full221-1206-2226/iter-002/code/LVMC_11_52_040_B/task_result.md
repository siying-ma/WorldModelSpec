# LVMC_11_52_040_B — task result

**Final verdict: OK** (7 witnesses, 7 names, composes LVMC_11_52_070)

## Gate runs
1. `DECLARATION_MISMATCH` — `purposes [] ≠ the node's ['standing_or_parking']`. The skeleton did not
   set `purposes`; added `purposes := [.standingOrParking]`.
2. `OK`.

## The rule
- Class of `s` (s4): `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- Applicability: `ru_subject s` (s2) ∧ `drv_motion_standing s [p.halt_speed_tolerance]` (s3) ∧
  some `roadway` region `r` with `rel_occupies s r` (s5) ∧ `¬ ruleApplies LVMC_11_52_070 {s↦s}` (s1, exception).
- Obligation (s6): some `road_edge` region `e` with `st_region_geometry_distance s e ≤ Units.inches 18`,
  so the rule is violated only where every road edge lies more than eighteen inches away (the record's
  own narrowing), and unknown where the distance is unobserved.

## Choices left open
None beyond the record. Its two reading narrowings (the body stands in for the wheels; the nearest
road edge counts) are the plan's and are not repeated in `narrowings`. As the record says, the road
edges range over every road edge in the scene. Each one is anchored to `s` through the distance it measures.

## Witnesses
A roadway (y 0–10 m), a near curb strip and a far edge strip. Car: half-width 0.9 m, doors observed closed.
- forbid / purpose halt: at rest, body 2 m from the curb → violated.
- permit: at rest, body 0.25 m from the curb → compliant.
- idle / purpose move: driving at 10 m/s or 5 m/s, 2 m from the curb → not applicable. The external situation is the same as in halt.
- blind: same as forbid, with `st.region_geometry` masked → unknown.
- branch_1: at rest at an angle (heading 3/5, 4/5) in an angle-marked parking space, body 1.62 m
  from the curb. LVMC_11_52_070 applies → not applicable.

## Why I finished
The gate returned OK on the second run, and I had no open doubt about the mapping.
