# LVMC_11_12_080_A — task result

**Final verdict: OK** (7 witnesses, composes nothing)

## Gate runs
1. Skeleton files, unchanged (run by mistake before editing; not counted by the harness):
   `UNUSED_CLAIM` for every claimed name, as expected of the placeholders.
2. Rule and witnesses written in full: **OK**. Nothing changed after it.

## The rule
- Class of `s`: `ru_aggregate s "DEF-NRS-484A-130::motor_vehicle"`.
- Applicability: `∃ v. ¬(same s v) ∧ ru_aggregate v "DEF-NRS-484A-320::vehicle" ∧
  drv_interaction_follows s v [p.following_heading_tolerance]`.
- Obligation: for every `v` with the same selection,
  `rel_surface_gap(s, v, longitudinal) ≥ kin_speed s · H + C`, where
  - `H = cond(env_ice_or_snow, p.following_time_headway_ice, cond(env_wet_road, p.following_time_headway_wet, p.following_time_headway_dry))`, and
  - `C = cond(kin_speed s > kin_speed v, (kin_speed s − kin_speed v) · p.following_closing_time, 0 m)`.
- Declarations (laws, binders, operationalization, surrogate, residues, abstractions) are left as the skeleton had them.

## Choices left open
- The obligation repeats the applicability's full selection of `v` (other road user, vehicle aggregate, followed), quantified over every such `v`, as the record states.
- I made no reading choice of my own, so `narrowings` stays empty. The record's own narrowings (traffic is not read; the street's condition is read only through the two surface atoms) belong to the plan and are not restated.

## Witnesses
One eastbound lane. Both vehicles are 5 m long, and the gaps are measured between their bodies.
- **forbid:** dry; gap 15 m against a bound of 40 m.
- **permit:** dry; gap 80 m against a bound of 40 m.
- **idle:** `s` is alone in its lane.
- **blind:** gap 40 m, with surface gap and extents masked.
- **branch_1:** wet; gap 50 m, between the dry bound (40 m) and the wet bound (60 m).
- **branch_2:** dry; `s` at 20 m/s, `v` at 10 m/s, gap 45→43 m, between the dry bound (40 m) and the bound with the closing term (50 m).
- **branch_3:** icy, not part of the plan. I added it so the `env_ice_or_snow` leaf is exercised: gap 90 m, between the wet bound (60 m) and the ice bound (120 m).

## Why I finished
The gate returned OK on the first counted run. I found nothing wrong with the node and have no open doubts, so I did not write `node_report.json`.
