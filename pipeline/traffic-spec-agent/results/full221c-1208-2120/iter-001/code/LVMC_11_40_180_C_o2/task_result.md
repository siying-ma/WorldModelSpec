# LVMC_11_40_180_C_o2 — task result

**Final verdict: OK** (`6 witnesses, 7 names, composes nothing`)

## Gate runs
1. Skeleton, unchanged (not counted): `UNUSED_CLAIM` — every claim unused, as expected before writing.
2. Rule and witnesses written: **OK**. Nothing changed after it.

## How the rule is written
- **Class (e1):** `ru_aggregate s` over the bicycle, electric-bicycle and electric-scooter aggregates, joined by `or`.
- **Applicability:** `s` occupies some region of kind `sidewalk` (e2, `rel_occupies`), and some road user `p` of the
  pedestrian aggregate (f6) exists such that `drv_interaction_draws_ahead_from_behind s p` (f5) holds.
- **Obligation:** for every user `p`: if `p` is a pedestrian and `s` draws ahead of `p` here, then
  `since B (since (¬B) A)`, where
  - B = `drv_interaction_wholly_behind p s`, meaning p lies wholly behind s;
  - A = `(sig_horn s ∨ sig_siren s) ∧ drv_interaction_wholly_behind s p`.

  `since` is non-strict (`ψ ∨ (φ ∧ since')`). At the event, B holds and did not hold at the observation before
  (this is in the concept's contract). So the outer `since` passes the judgment back to that earlier observation.
  From there, the inner `since` searches back through the observations where B is false until it finds the act.
  The search ends exactly at the latest earlier observation where p lay wholly behind s, or at the first observation
  of the recording. That is the record's history bound, and no parameter bounds the search. A signal from before a
  previous draws-ahead event therefore does not count for the new one. If a signal is unobserved during the search,
  the result is unknown.
- I made no reading choice of my own, so there are no narrowings. The record's own narrowings are not repeated.

## Witnesses
The sidewalk spans x from −20 to 60 m and y from 0 to 4 m. The bicycle `s` rides east at 3 m/s; the pedestrian `p`
walks east at 1 m/s. Observations are 1 s apart, and the draws-ahead event happens at t = 6000 ms.
- **forbid:** no signal → violated.
- **permit:** the bell (`siren`) sounds at k = 3, while `s` is still wholly behind `p` → compliant.
- **idle:** `s` is alone on the sidewalk → not applicable.
- **blind:** the forbid trace with `sig.horn` and `sig.siren` masked → unknown.
- **history_boundary:** the recording starts with `s` already wholly behind `p`, and no signal is recorded → violated.
- **branch_1:** the horn sounds instead of the bell → compliant. I added this so the horn leaf has its own test.

## Choices the node left open
None beyond how to express the history bound, described above. Every relation is computed from the geometry; no
witness supplies one.

## Why I finished
The gate returned OK, and I have no doubts about the node's mapping.
