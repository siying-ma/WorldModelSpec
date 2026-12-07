# LVMC_11_40_180_C_o2 — task result

**Final verdict: OK** (9 witnesses, 7 planned names, composes nothing).

## Gate runs
1. `UNUSED_CLAIM`, on the skeleton as the harness wrote it (not counted against the budget).
2. `OK`, after the rule and witnesses below were written.

## The rule
- Class of `s`: `ru_aggregate s` of the three admitted ids, combined with `or` (bicycle, electric bicycle, electric scooter).
- Applicability (s2): `existsRegion (.lit "sidewalk") r (rel_occupies s r)`, the subject's footprint on a sidewalk at the judged observation.
- Obligation (s6/s7/s8): `forallUser p (ru_aggregate p pedestrian ∧ passes_from_behind s p [p.following_heading_tolerance] → since (¬WB) (WB ∧ since WB (sig_horn s ∨ sig_siren s)))`, where WB = `drv_interaction_wholly_behind s p`.
  - The outer `since` goes back from the pass, over observations where the subject is not wholly behind, to the latest observation where it is.
  - The inner `since` then searches the unbroken wholly-behind run ending there, plus the observation just before that run. It stops at that observation because WB is false there.
  - So a signal given while alongside does not count, and neither does a signal before an earlier run behind the same pedestrian. Where the run is already under way at the first observation, the search decides from what the recording holds, as the record states.

## Choices the node left open
- How to write the history bound: with two nested `since` operators (described above). They state the record's stretch exactly, so I declared no narrowing.
- `forallUser p` also ranges over the subject itself. The pedestrian-aggregate conjunct is false for it, which settles that case.

## Witnesses
Setup: the sidewalk is y 0–4 m. The pedestrian walks east at 1 m/s. The rider is 2 m long, heading east, with observations 1 s apart. In the planned scenes the rider is wholly behind at k=0..2, alongside at k=3 and has passed at k=4.

- **forbid** (violated): no signal.
- **permit** (compliant): bell at k=1.
- **idle** (not applicable): the rider is on the roadway at y=-2.
- **blind** (unknown): horn and bell masked.
- **history_boundary** (violated): the recording starts with the rider already wholly behind, and no signal is given.
- **branch_1** (violated): bell only while alongside.
- **branch_2** (compliant): electric scooter, no pedestrian in the scene.

I added two witnesses so that every leaf affects at least one verdict:
- **branch_3** (compliant): an electric bicycle sounds its horn while wholly behind. This exercises the e-bike class and `sig_horn`.
- **branch_4** (violated): two passes of the same pedestrian, with a bell only before the first. This exercises each WB occurrence and the "own signal per pass" clause.

## Why I finished
The gate returned OK. I have no doubts open about the node's mapping.
