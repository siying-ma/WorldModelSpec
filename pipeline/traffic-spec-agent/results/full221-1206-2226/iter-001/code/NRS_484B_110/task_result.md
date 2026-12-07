# NRS_484B_110 — task result

**Final verdict: OK** (7 witnesses, 4 names, composes nothing)

## Gate runs
1. OK — first run, after writing the rule and all seven witnesses. No further changes.

## Rule as written
- Class of `s` (x1): `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- Applicability (x3): `existsRegion "safety_zone" z (rel_occupies s z)`. `st.safety_zone` is the quantifier's kind and `rel.occupies` anchors `z` to `s`.
- Obligation (x2): `drv_motion_at_rest s [p.halt_speed_tolerance]`.
- Case `within_safety_zone` (requires halt): `when := .tt`, because the case's situation is the whole applicability. `shown` is the obligation.

## Choices the node left open
- None that narrow a span. "At any time" is covered by judging the duty at every observation. `narrowings` is empty. The record's own observable readings (x2, x3) are not repeated in it.

## Witnesses
- Geometry: a 40 × 4 m safety zone (region 20) with an eastbound lane (region 10) next to it. The car has a half-length of 2 m and a half-width of 1 m. Each witness has 3 observations, 1 s apart.
- forbid: the car is inside the zone at 5 m/s.
- permit: the car's footprint overlaps the zone's west edge and the car is at rest.
- idle: the car is in the lane, 1 m clear of the zone.
- blind: `rel.occupies` is masked and the car is moving.
- halt / drive / creep: the car is in the zone in all three, moving at 0, 5 and 0.5 m/s respectively. The tolerance is 0.1 m/s, so creep breaks it clearly.

## Why I finished
The gate returned OK on the first run, and I have no doubts about the node's mapping.
