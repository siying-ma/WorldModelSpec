# NRS_484B_560_3_o2 — task result

## Final verdict

`BARE_LITERAL` (1 of 6 gate runs used). The session ends here because the node is wrong: the
literal it declares cannot be written into a formula built from what the node claims.

## Gate runs

1. `BARE_LITERAL`: "formula literals [] ≠ the node's declared literals [('4', 'count')]".
   Nothing was changed afterwards. There is no honest fix (see below), and I did not add the literal
   somewhere it does no work.

## What was written

**Rule file** (`library/TrafficSpec/Rules/NRS_484B/NRS_484B_560_3_o2.lean`):
- Class of `s`: `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- f2: `requiredBy .halt "s"`.
- f3: `existsRegion railway_crossing c`, with `st_railway_crossing_kind c railroad`, and either
  `rel_occupies s c` or `st_region_geometry_distance s c ≤ p.crossing_queue_reach`.
- f8 (`lifts_duty`, negated in the applicability): `existsRegion highway h` with `rel_occupies s h`, and four
  nested `existsRegion lane l1..l4` with pairwise `not same`. Each lane has `st_on_way l h` and a painted
  `st_lane_marking` on its left or right side (broken, solid, double_solid, solid_broken or dotted).
- f7: no `v` other than `s` with `ru_aggregate v "DEF-NRS-484A-285::traffic"` that is at a railroad crossing
  `s` is at. The crossing selection from the applicability is restated in full, as rule 3c requires.
  For such a `v`, `drv_interaction_abreast s v [p.following_heading_tolerance, p.in_lane_abreast_lateral_gap]`
  must not hold.
- I declared no narrowings of my own.

**Witness file:**
- The planned witnesses: forbid, permit, idle, blind and branch_1. branch_1 has four lanes painted on the left side.
- Two extra witnesses:
  - branch_2 (violated): the crossing has no recorded outline, so occupancy alone places the vehicles at it.
  - branch_3 (not_applicable): four lanes painted on the right side.
- The set member `officerStop` is a police officer indicating stop, with a `requires .halt` case.
- None of these witnesses has been judged yet, because the gate stopped at the literal check.

## Why the node is wrong (span f8)

The node declares `literals: [{span: f8, text: "four", value: 4, unit: count}]`. The gate requires every
declared literal to appear in the rule's formulas.

The f8 element reads "marked for four or more lanes" as "four pairwise distinct lanes (`st.lane`) lying on
the highway s is on … each with a painted marking". The language has no way to compare a count of
regions with a literal:
- `Term.aggregate` ranges over road users only.
- `Formula.count` counts rising edges of a formula over time.
- The only lane-count measure, `st.lane_adjacency` count, counts lanes in one direction only, and the
  node does not claim it.

So the only way to state the record's reading is with four nested lane quantifiers and pairwise
distinctness. The figure "four" is then the number of quantifiers, not a `Term.lit`. Any place I could
put `Units`-4 `.count` in a formula would be decorative and say nothing.

**What the plan must change (choose one):**
- Drop the `four` entry from the node's `literals`. f8's element already carries the count structurally,
  as "four pairwise distinct lanes".
- Or remap f8 to an atom or concept that yields a lane count on the highway, which could then be
  compared with `4 count`. No such atom is claimed or available on the surface for the whole highway.

## Choices the node left open

None beyond the record's mapping. The f8 lane distinctness uses `.not (.same lᵢ lⱼ)` on region
variables, anchored through `st_on_way lᵢ h` and `rel_occupies s h`.

## Why I finished

The gate returned `BARE_LITERAL`, and the only way past it would be to add the literal somewhere it does
no work. Per the procedure, when `BARE_LITERAL` reflects a disagreement between the node and the
blueprint, the session ends with a report. Both files are left written as the node maps the law.
