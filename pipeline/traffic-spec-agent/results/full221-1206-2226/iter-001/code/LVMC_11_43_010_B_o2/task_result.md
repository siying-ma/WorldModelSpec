# LVMC_11_43_010_B_o2 — task result

**Final verdict: OK** (6 witnesses, 5 names, composes nothing)

## Gate runs
1. Ran against the unmodified skeletons by mistake: `UNUSED_CLAIM` (every claim). The harness did not count it against the budget because the files were still identical to the skeletons.
2. After writing the rule and the witnesses: **OK**.

## How the rule is written
- **Class of s (b2, b4):** `ru_aggregate(s, "DEF-NRS-484A-320::vehicle")`.
- **Applicability (b3, b5, b10):** `existsRegion "roundabout" r (drv_position_enters_region(s, r))`. This is the observation of entry into a roundabout region. The concept reads `rel.occupies`, and the region quantifier's kind carries `st.roundabout`.
- **Obligation (b7, b8, b9):** for every road user t with `¬ same(t, s)` and `ru_aggregate(t, "DEF-NRS-484A-285::traffic")`, it must not be the case that `prim_closest_approach_within(s, t; p.yield_critical_gap)` holds and `prim_closest_approach_distance(s, t; p.yield_critical_gap) < p.conflict_clearance`.
  - Where the centres do not approach within the horizon, the first conjunct is false, so there is no conflict and the undefined distance is never needed.
  - t is anchored to s through the two closest-approach primitives.

## Choices left open
None beyond the record. I declared no narrowings.

## Witnesses
The layout is an approach lane leading east into a 40 × 40 m roundabout region, with a crosswalk inside it. The subject drives east at 5 m/s, and its footprint first overlaps the roundabout at the third observation.
- **forbid:** a pedestrian walks south across s's path. Closest approach comes after 2 s at 0 m → violated.
- **permit:** s is alone → compliant.
- **idle:** s stands at x = −10 and never overlaps r → not applicable.
- **blind:** the forbid trace with `rel.occupies` masked → unknown.
- **branch_1:** a vehicle drives east, faster than s, away from it. There is no approach → compliant.
- **branch_2 (added):** a vehicle heading west approaches within 2 s but passes 10 m away, above the clearance → compliant. This exercises the distance comparison leaf.

## Why I finished
The gate returned OK, and no doubt about the node's mapping remains.
