# LVMC_11_30_130_o1 — task result

**Final verdict: OK** (6 witnesses, 8 names, composes nothing)

## Gate runs
1. `UNUSED_CLAIM` on the untouched skeletons (not counted: files identical to the skeletons).
2. `OK` — after writing the class, applicability, obligation and six witnesses.

## How the rule is written
- Class of `s`: `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- `pedOnRoadway p` (a5 + a6): `ru_aggregate p "DEF-NRS-484A-165::pedestrian"` and
  `existsRegion (.lit "roadway") r (rel_occupies p r)`.
- `conflict p` (a4): `prim_closest_approach_within s p [horizon]` and
  `prim_closest_approach_distance s p [horizon] < clearance`.
- `contact p`: `rel_contact s p`.
- Applicability: `existsUser p (pedOnRoadway p ∧ (conflict p ∨ contact p))`.
- Obligation: `forallUser p (pedOnRoadway p → ¬contact p ∧ (conflict p → at_rest(s, halt_speed_tolerance) ∨ accel_longitudinal(s) ≤ −conflict_response_deceleration))`.

## Choices the node left open
- The road-user quantifier ranges over every road user, `s` included. I wrote no `same` exclusion
  because the record states none, and a vehicle `s` is never of the pedestrian aggregate.
- I declared no narrowings; the record's formulas fixed every span.

## Witnesses
forbid (violated), permit (compliant), idle (not applicable), blind (unknown, accel masked),
branch_1 (violated: contact at the side of a braking `s` with no centre approach, so the contact
leaf alone engages and breaks the rule), and an extra branch_2 (compliant: `s` at rest while a
pedestrian crosses just ahead, which exercises the at-rest limb). Contact and occupancy come from
the geometry; no relation is supplied.

## Why I finished
The gate returned OK. I have no open doubts about the node's mapping.
