# NRS_484B_263_o1 — task result

**Final verdict: OK** (6 witnesses, 9 names, composes nothing).

## Gate runs
1. Skeleton (by mistake, before editing): UNUSED_CLAIM, not counted (files identical to skeleton).
2. Skeleton again (accidental re-run): UNUSED_CLAIM, not counted.
3. After writing rule and witnesses: **OK** (first counted run).

## How the rule is written
- Class of s: `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- Applicability (t2): ∃ controlled-access region ca with `rel_occupies s ca`; ∃ lane L with
  `drv_position_enters_region s L`; ∃ lane L0 with `rel_occupies s L0`; exactly one of L, L0 is
  `st_ramp_lane`. The ramp-lane test is the class atom `st_ramp_lane` on the region variable.
- Obligation (t3, t4, t5): `drv_motion_at_rest s (p.halt_speed_tolerance)` ∨ ¬∃ ca (`rel_occupies s ca`)
  ∃ v (vehicle aggregate, v ≠ s, `rel_occupies v ca`, ∃ lane L1 `rel_occupies v L1`,
  `prim_closest_approach_within s v (p.yield_critical_gap)`, closest-approach distance ≤ p.conflict_clearance).

## Choices the node left open
- L ≠ L0 is not written: it follows from the formula, because an entered lane is occupied and no region is both a ramp lane and not one.
- ca is selected again in the obligation by `rel_occupies s ca`. That is the relation that selected it in the applicability; the lane conditions do not involve ca.
- Primitive argument order is (s, v). The primitives are symmetric in the two centres.
- I declared no narrowings.

## Witnesses
All heading east. Lanes are rectangles: the ramp lane is at y ∈ [-4, 0] and the through lanes at [0, 4] and [4, 8]. The controlled-access region covers all of them. s's entry is at instant 1, when its footprint straddles y = 0. The witness file header gives the figures for each scenario.

## Doubt recorded
`node_report.json`, t4: "approaching" is read by the record as a mutual closest approach, so a slower vehicle ahead that s closes on also counts.

## Why I finished
The gate returned OK on the first counted run.
