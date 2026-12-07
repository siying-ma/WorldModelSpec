# LVMC_11_40_130 — task result

**Final verdict: OK** (8 witnesses, 9 names, composes nothing; 1 narrowing declared by the coder).

## Gate runs

1. **GATE_TIMEOUT**: "the evaluation failed twice on a resource limit (stack overflow)". In the
   first version I wrote the stopping bound with no division, as `2a·v·t_pr + v² ≤ 2a·d`.
   `a` was a nested `Term.cond` over the three deceleration parameters, so it appeared four
   times in each of the two comparisons. `Semantics.evalTAll` evaluates `cond` in a simple way,
   so I could not find what overflowed. I rewrote the bound into an equivalent, smaller form:
   `v·t_pr + cond(ice, v²/(2·a_ice), cond(wet, v²/(2·a_wet), v²/(2·a_dry))) ≤ d`. Each divisor is
   a sum of reading parameters, which the rules allow because no measured atom is in a divisor.
   The verdicts are the same as before; only the term is shorter.
2. **OK**.

## How the rule is written

- **Class of `s`** (s2): `ru_aggregate s "DEF-NRS-484A-025::bicycle"`. There is no trigger or
  condition span, so the applicability is `tt`.
- **Obligation** (s1 and s3), with `v = kin_speed s`. All of the following must hold:
  - For every roadway `r` with `rel_occupies s r`: stopping distance ≤ `st_sight_distance r`.
  - Stopping distance ≤ `env_visibility`.
  - `v² · st_curvature s ≤ p.bicycle_lateral_acceleration_max`.

  The stopping distance is `v·p.bicycle_perception_reaction_time + v²/(2a)`. The surface picks
  `a`: the ice value where `env_ice_or_snow`, else the wet value where `env_wet_road`, else the
  dry value. A bound by the minimum of sight distance and visibility is written as the two
  bounds together.

## Choices the node left open

- **Which roadway's sight distance is read (s3 narrowing, declared):** the record says "the
  sight distance at the roadway the bicycle occupies" but does not say how many.
  - If the bicycle occupies several roadways, the stopping distance must fit the sight distance
    of each one (a `forallRegion` with `rel_occupies` as the guard).
  - If it occupies none, no sight distance is read. The visibility and bend bounds still apply.

## Witnesses

All on one 500 m × 10 m roadway, 3 observations 1 s apart, checked against the run's reading:

| Witness | Scene | Verdict |
|---|---|---|
| forbid | bicycle at 10 m/s, dry; stops in ≈35.2 m, sight distance 20 m | violated |
| permit | bicycle at 3 m/s; stops in ≈8.4 m, sight 200 m, visibility 1000 m, straight | compliant |
| idle | electric scooter (not a bicycle) | not applicable |
| blind | bicycle at 5 m/s, sight distance masked; visibility and bend bounds hold | unknown |
| branch_1 | ice; 6 m/s, sight 25 m: dry ≈18.7 m would fit, ice 33 m does not | violated |
| branch_2 | fog: visibility 15 m < ≈26.5 m stopping distance (sight 200 m) | violated |
| branch_3 | wet; 8 m/s, sight 30 m: dry ≈26.5 m would fit, wet ≈33.3 m does not | violated |
| branch_4 | bend with curvature 1/10 per m at 6 m/s: lateral 3.6 > 2.6 m/s² | violated |

I added branch_2 to branch_4 so that the visibility, wet-road and curvature leaves each decide
a witness.

## Why I finished

The gate returned OK on the second of 6 allowed runs. I had no remaining doubt about how the
node maps its spans. The only choice the record left open is declared as a narrowing on the
rule.
