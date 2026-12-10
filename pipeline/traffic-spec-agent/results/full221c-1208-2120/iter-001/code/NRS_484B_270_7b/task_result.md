# NRS_484B_270_7b — task result

**Final verdict: OK** (gate run 1 of 6).

## Gate runs
1. `OK` — 7 witnesses, 7 names, composes nothing. First submission; nothing changed after it.

## The rule as written
- **Class of `s` (s1):** `ru_aggregate` for bicycle ∨ electric bicycle ∨ electric scooter (the three admitted ids).
- **Applicability (o1 + c1):** `∃ m. ru_aggregate(m, DEF-NRS-484A-130::motor_vehicle) ∧ drv_interaction_draws_ahead_from_behind(s, m)`.
- **Obligation (st1):** for every `m` with the same selection (aggregate + draws-ahead event),
  `since safe(m) (drv_interaction_wholly_behind(s, m) ∧ safe(m))`. Core's `since` is `ψ ∨ (φ ∧ since@prev)`, so it
  requires `safe` at every observation from the latest one where `s` lay wholly behind `m` through this one.
  `safe(m)` means:
  1. `s` is in contact (`rel_contact`) with no other road user;
  2. while abreast (¬wholly_behind(s,m) ∧ ¬wholly_behind(m,s)), `rel_surface_gap(s, m) ≥ p.bicycle_passing_clearance`;
  3. no road user other than `s` and `m` has `prim_closest_approach_within(s, w, p.conflict_horizon)` with
     `prim_closest_approach_distance(s, w, p.conflict_horizon) < p.conflict_clearance`.

## Open choices and what I chose
- **Surface gap component:** I read `rel_surface_gap` without a component, i.e. as the nearest-point distance, which is how the record names it. The parameter's convention describes a *lateral* gap. For bodies that are abreast with parallel headings the two values are the same. I recorded this as a doubt in `node_report.json`. I declared no narrowing.
- **Quantifier variables:** contact and conflict use separate quantifiers (`u` and `w`). Each is anchored to `s` through the relation it reads.

## Witnesses
The car drives east at 2 m/s, and the rider rides east at 5 m/s from 10 m behind. The rider is wholly behind the car at k=0–2, abreast at k=3–4, and draws ahead at k=5. Each sample is 1 s apart and there are 7 samples.
- forbid: lateral offset 3 m, giving a 1.7 m body gap. An oncoming car on y=4.8 has a closest-approach centre distance of 1.8 m (below 2.5) within 3 s → violated.
- permit: the same pass with no oncoming car → compliant.
- idle: the bicycle alone → not applicable.
- blind: the forbid trace with the five atoms masked → unknown.
- branch_1/2/3: a close pass (0.5 m body gap while abreast) by a bicycle, an electric scooter and an electric bicycle → violated. These exercise the gap leaf, the "abreast" leaves and each subject aggregate.

## Why I finished
The gate returned `OK` on the first run. The node maps cleanly onto claimed names, and I found nothing in it that is wrong.
