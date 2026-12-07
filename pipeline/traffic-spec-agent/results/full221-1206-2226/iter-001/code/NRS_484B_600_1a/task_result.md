# NRS_484B_600_1a — task result

**Final verdict: OK** (17 witnesses, 1 coder narrowing, composes nothing).

## Gate runs
1. **GATE_TIMEOUT**: "the evaluation failed twice on a resource limit (stack overflow)". The rule then chose the deceleration with a nested `Term.cond` (ice → d_ice, else wet/precipitation → d_wet, else d_dry). That term was repeated about 20 times across the comparisons (twice in `reach`, twice in `2d·L`, in each of four stopping comparisons).
   - Two more runs on identical files gave the same result. The gate did not count them.
2. **GATE_TIMEOUT** again after I shrank the witness geometry from 3000 m to 400 m regions. So the geometry was not the cause.
3. **VACUOUS** after I replaced `Term.cond` with three exclusive implications: ice → bounds at d_ice; ¬ice ∧ (wet ∨ precip) → bounds at d_wet; ¬ice ∧ ¬(wet ∨ precip) → bounds at d_dry. The stack overflow was gone. The vacuous leaves were the visibility, headlamp and traffic comparisons in the ice and wet copies.
4. **OK** after adding witnesses branch_8 to branch_13. Each one violates exactly one of those six comparisons and nothing else.

The gate overflowed its stack on a rule that is well-formed and small, written with `Term.cond` as the surface recommends for selecting among bounds. The overflow probably comes from how the evaluation or adequacy check handles comparisons over repeated nested `cond` terms. Harness maintainers may want to look at this.

## How the rule is written
- **Class:** `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- **Applicability:** `existsRegion highway h, rel_occupies s h`, as the record has it.
- **Obligation:** the conjunction of the four bounds.
  - **Stopping bounds (1) and (2):** each is multiplied through by 2d, written `d + d`, so neither a literal 2 nor a division enters: `v·t_pr·2d + v² ≤ 2d·L`.
  - **(1) Sight:** "the least of" sight distance, visibility and headlamp distance is written as three bounds joined by "and". The headlamp bound applies only under `env_darkness`. This is equivalent to the least of the three.
  - **(2) Traffic:** for every road user b ≠ s with `drv_interaction_in_path_ahead(s, b)`: `reach ≤ 2d·rel_surface_gap(s, b) + kin_speed(b)²`.
  - **(3) Curve:** `v·v·st_curvature(s) ≤ p.curve_lateral_acceleration`.
  - **(4) Width:** for every lane l that s occupies, `2·v·k ≤ st_lane_width(l) − kin_extent(s, width)`, with 2·v·k written `v·k + v·k`.

## Choices the node left open
- **`st.sight_distance` is read on a region, but the record names none.** I read it at every highway region s occupies, which is the applicability's selection written again. This is declared as a `reading` narrowing on r3.
- **The deceleration selection is written as a formula-level case split rather than `Term.cond`.** The gate forced this (see run 1). The two are equivalent wherever the surface atoms are decided. Where `env_ice_or_snow` (or wet/precipitation) is unknown, both forms leave the verdict unknown unless the bounds that could apply all agree.

## Witnesses
Region geometry: a highway of 400 m × 20 m with a sight distance, and a 3.6 m lane (2.4 m in branch_7). The subject is a motor vehicle 1.8 m wide, driving east. The weather is fully decided in every scene.

| Witness | Expected | Bound it tests |
|---|---|---|
| forbid | violated | dry, visibility |
| permit | compliant | — |
| idle | not applicable | highway elsewhere |
| blind | unknown | speed masked |
| branch_1 | violated | ice, sight distance |
| branch_2 | violated | curve |
| branch_3 | violated | dry, traffic |
| branch_4 | violated | wet road, sight distance |
| branch_5 | violated | precipitation, sight distance |
| branch_6 | violated | dry, darkness |
| branch_7 | violated | lane width |
| branch_8 | violated | ice, visibility |
| branch_9 | violated | ice, darkness |
| branch_10 | violated | ice, traffic |
| branch_11 | violated | wet, visibility |
| branch_12 | violated | wet, darkness |
| branch_13 | violated | wet, traffic |

## Why I finished
The gate returned OK. The doubt about the gate forcing the case split is recorded in `node_report.json`.
