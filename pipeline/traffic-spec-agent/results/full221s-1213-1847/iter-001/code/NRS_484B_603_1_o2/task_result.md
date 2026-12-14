# NRS_484B_603_1_o2 — task result

**Final verdict: OK** (14 witnesses, 14 names, composes nothing). Gate runs used: 5 of 6.

## Gate runs

1. **GATE_TIMEOUT** ("the evaluation failed twice on a resource limit (stack overflow)"). The rule chose the
   stopping deceleration with a nested `Term.cond` (ice → wet-or-precipitation → dry), used four times in
   the comparison. The witnesses were the 4 planned ones plus 9 branches.
2. **GATE_TIMEOUT** (same). To narrow it down I cut the witnesses to the 4 planned ones. It still
   overflowed, so the rule caused it, not the branches.
3. **GATE_TIMEOUT** (same). I reordered the conjunctions so that the tie of `u` to `s` comes before
   `rel_occupies u w`, guessing at an anchoring cycle. That was not the cause.
4. **VACUOUS**: obligation leaf `drv_position_enters_region u w`. Before this run I replaced the
   `Term.cond` with the same selection written as a case split at the formula level (below) and restored
   the branch witnesses. The overflow went away, so `Term.cond` (or how the gate's tooling handles it) is
   what caused it. **Please report this to whoever maintains the harness/Core:** a rule using a nested
   `Term.cond` inside a comparison made the gate's evaluation overflow the stack. Core's `evalTAll`/`condAt`
   look harmless, so the problem is probably in a gate-side analysis.
5. **OK**: after I added `branch_10`, a car off every highway in a serious conflict with a non-braking
   `s`, while a pedestrian on the highway engages the rule.

## How the rule is written

- **Class of s**: `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- **Applicability**: `s` overlaps a highway region (`existsRegion highway h`, `st_highway h`,
  `rel_occupies s h`), and some road user `u` qualifies:
  - `u` is in `s`'s path ahead (`drv_interaction_in_path_ahead s u`), or `u` is in a serious conflict:
    `prim_closest_approach_within s u p.conflict_horizon` and
    `prim_closest_approach_distance s u p.conflict_horizon < p.conflict_clearance`;
  - `u` is not `s`, and is of the traffic aggregate or the vehicle aggregate (t13);
  - `u` overlaps a highway region `w` (`st_highway w`, `rel_occupies u w`) or enters one
    (`drv_position_enters_region u w`) (t14).
- **Obligation**: for every `u` (repeating the applicability's whole selection of `u`):
  - If `u` is in the path ahead, the stopping distance is at most `rel_surface_gap s u` (the distance,
    with no component). It is written as products: 2a·(v·t_r) + v·v ≤ 2a·gap, with 2a as `a + a`. One such
    bound applies per surface case, each under its case's condition:
    - ice where `env_ice_or_snow`;
    - wet where it is not icy and the road is wet (`env_wet_road`) or precipitation falls (`env_precipitation`);
    - dry otherwise.
  - If `u` is in a serious conflict, `s` must be at rest (`drv_motion_at_rest s p.halt_speed_tolerance`)
    or have `kin_accel_longitudinal s ≤ −p.conflict_response_deceleration`.
- **Narrowings added**: none. Writing the surface selection as a case split instead of `Term.cond` states
  the same selection the record gives, so it is not a narrowing.

## Choices the node left open

- **Gap to the road user**: `rel_surface_gap` is read as the distance (no component), which is what
  "the surface gap between their bodies" says.
- **Dividing by 2a**: done by multiplying both sides by 2a, as the record asks ("written as products").
  2a is written `a + a` because no literal 2 is declared.
- **Surface selection**: one bound per case under the record's priority (ice first, then
  wet-or-precipitation, then dry). This replaced `Term.cond` only because of the gate overflow above.

## Witnesses

The geometry is in the witness file's header. There are three observations 100 ms apart, the bodies move
at constant velocity, and the weather is observed dry unless a branch says otherwise.

- **`forbid`**: 15 m/s, gap 10 m.
- **`permit`**: 3 m/s, gap 10 m, and no conflict within 3 s.
- **`idle`**: `s` is alone.
- **`blind`**: 15 m/s, gap 46 m (would be violated), no conflict; `rel.surface_gap` and `kin.extent` are masked.
- **Branches**:
  - 1 / 2 / 3: a crossing conflict where `s` doesn't brake / brakes at 3 m/s² / is at rest.
  - 4: a pedestrian beyond the highway's end.
  - 5 / 6 / 7: wet / precipitation / ice, each broken where dry (or wet) would keep the bound.
  - 8: a dry road that keeps the bound.
  - 9: a car parked to the side, whose closest approach stays above the clearance.
  - 10: an off-highway conflict alongside an engaging pedestrian.

## Why I finished

The gate returned `OK`. One doubt about the record's mapping of t14 is left for review in `node_report.json`.
