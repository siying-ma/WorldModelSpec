# NRS_484B_283_1c — task result

**Final verdict: OK** (27 witnesses; all ten no_effect pairs were checked beside the rule).

## Gate runs
0. (Not counted: the files were still the skeletons.) The gate returned UNUSED_CLAIM because nothing had been written yet.
1. VACUOUS: applicability leaf `drv_interaction_wholly_behind` was not exercised. In every applicable witness v was at rest throughout, so where the look-back started made no difference. I added two branches:
   - `branch_2` (not_applicable): v is at rest at c only before the last observation at which s lies wholly behind it, and is moving during the overtaking.
   - `branch_3` (compliant): v stays at rest through the overtaking and moves off at the very instant of the pass.
2. **OK.**

## How the rule is written
- Classes: `ru_aggregate x "DEF-NRS-484A-320::vehicle"` for both s and v.
- "From the last observation at which s lay wholly behind v up to now": `.since (.not wholly_behind(s,v)) X`. This holds where X held at some observation j and s was not wholly behind v at any observation after j, so j is at or after the last wholly-behind observation (`Temporal.sinceAll`).
- Applicability: `passes_from_behind(s, v, p.following_heading_tolerance)` ∧ ∃ crosswalk c, since(¬wb, `at_rest(v, p.halt_speed_tolerance)` ∧ `st_region_geometry_distance(v, c) ≤ p.stop_point_tolerance`).
- Obligation (s7 is a meets_duty exception, written beside the duty): ¬passes ∨ ∀ crosswalk c, [the whole selection of c again] → ¬ since(¬wb, ∃ p, `ru_aggregate p pedestrian` ∧ `rel_occupies p c`).

## Choices the node left open
- **The exception covers every selected crosswalk.** If v is at rest within tolerance of more than one crosswalk, each one must be free of pedestrians for the exception to hold. This is the record's "that crosswalk c" applied to each c the applicability selects, so I declared no narrowing.
- **The witnesses differ from some planned narratives**, but every planned verdict holds:
  - `no_effect_5_broken`: the narrative has the pedestrian walking outside the marked crossing. That would put the scene outside NRS_484B_287_1e's applicability, which requires the pedestrian to overlap the crosswalk. I wrote it instead as a diagonal entry into the crossing against a steady don't-walk.
  - `no_effect_7_complied` and `no_effect_8_complied`: these reuse the far-away blind pedestrian scene. The 290 rules apply there and are met; I did not stage a halt-and-wait.
  - `no_effect_8_broken`: s proceeds from rest with the blind pedestrian 0.2 m ahead, still in its path.
- Margins against the unknown parameters of the other rules (horizon, clearance, reach, the guard's stop window) are large: distances of 0–0.2 m or more than 20 m, and windows of 4–9 s. The gate confirmed each pair.

## Why I finished
The gate returned OK on run 2 of 6. I left one doubt for review in `node_report.json`.
