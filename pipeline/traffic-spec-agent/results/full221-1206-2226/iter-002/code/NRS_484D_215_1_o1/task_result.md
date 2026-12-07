# NRS_484D_215_1_o1 — task result

**Final verdict: OK** (12 witnesses, 18 names, composes NRS_484D_215_1_o2)

## Gate runs
1. **GATE_TIMEOUT** ("the evaluation failed twice on a resource limit (stack overflow)"). The
   obligation chose the surface deceleration with a nested `Term.cond`
   (`cond ice p_ice (cond wet p_wet p_dry)`), used four times in one comparison.
2. **GATE_TIMEOUT** (same). As a diagnostic, I removed the `.not (.ruleApplies "NRS_484D_215_1_o2")`
   exception to test for a composition cycle. The overflow stayed, so the composition was not the
   cause, and I restored it.
3. **GATE_TIMEOUT** (same). I re-ran the gate by mistake without changing anything, which wasted
   one run.
4. **OK**: I rewrote the surface choice without `Term.cond`, as three exclusive formula cases:
   (ice ∧ reach(p_ice)) ∨ (¬ice ∧ ((wet ∧ reach(p_wet)) ∨ (¬wet ∧ reach(p_dry)))). Nothing else
   changed.

So the stack overflow followed the nested `Term.cond` inside a `cmp`. Core's per-instant
`condAt` is not recursive, so the overflow must come from some part of the gate's own analysis of
`Term.cond` terms, which I cannot read. This should be reported to the harness maintainers.

## How the rule is written
- Class (e2/e7): `ru_aggregate s "DEF-NRS-484A-130::motor_vehicle"`.
- e3: `¬ drv_motion_at_rest(s; p.halt_speed_tolerance)`.
- e4: s occupies a `roadway` region that lies (`st_on_way`) on a `highway` region, or a `shoulder`
  that does.
- e5/e6: `env_darkness`, or `env_visibility < p.lamps_required_discernment_distance`, or a
  `regulatory_sign` d with code `lamps_on` where `prim_conditions_hold(d, s)` holds and d governs
  a `travel_region` that s occupies.
- e10: `¬ ruleApplies NRS_484D_215_1_o2 {s ↦ s}` in the applicability.
- e8/e9: `sig_headlamp = high_beam`, or `low_beam` with stopping distance ≤ p.headlamp_sight_distance.
  The comparison is multiplied through by 2a, written `a + a` because there is no literal 2:
  (a+a)·(v·t_pr) + v·v ≤ (a+a)·D. This avoids any division.

## Choices the node left open
- **The surface selection is written as exclusive disjuncts instead of `Term.cond`.** This was
  forced by the gate's stack overflow. With both surface atoms observed, it gives exactly the same
  result. If a surface atom is unknown, it can be unknown where `Term.cond` would have decided
  (when every selection agrees). I recorded this as a doubt in `node_report.json`.
- **No narrowing is declared.**

## Witnesses
The base scene has highway 100 with roadway 101 and shoulder 102 on it (`ways`). s is track 1,
a motor vehicle heading east, observed at three instants. Every scene records darkness,
visibility, wet road and ice.
- **Planned witnesses:** forbid, permit, idle, blind and branch_1 to branch_4, as narrated.
  - branch_2 adds track 2 oncoming, 140 m ahead and closing to 30 m.
- **Added witnesses:**
  - branch_5: wet road at 19 m/s on low beam, violated (stops in 81.6 m wet, against 68.6 m dry).
  - branch_6: ice at 15 m/s on low beam, violated (stops in 97.5 m on ice, against 47.5 m dry).
  - branch_7: daylight with a `lamps_on` sign governing the roadway (`conditions := some {}`) and
    headlamps off, violated.
  - branch_8: night, on the shoulder at 30 m/s on low beam, violated.

## Why I finished
The gate returned OK on the fourth run. The one doubt left open, the surface-selection rewrite,
is in `node_report.json`.
