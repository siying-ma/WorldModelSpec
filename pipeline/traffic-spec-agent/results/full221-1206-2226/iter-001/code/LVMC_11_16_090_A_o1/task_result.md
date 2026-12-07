# LVMC_11_16_090_A_o1 — task result

**Final verdict: OK** (6 witnesses, 7 names, composes nothing)

## Gate runs
1. `UNUSED_CLAIM ru_subject` — the claimed `ru.subject` (spans s1, o1) was not written. Added
   `ru_subject s` to the applicability.
2. `OK`.

(One stray shell call was refused by the hook before any gate run; it was not a gate run.)

## Rule
- Class of `s`: `ru_aggregate s "DEF-NRS-484A-130::motor_vehicle"`.
- Applicability: `ru_subject s ∧ ∃ region h of kind highway, rel_occupies s h`.
- Obligation: `¬(speedContest ∨ exhibition)`, where
  - speedContest = `∃ u, ¬same u s ∧ ru_aggregate u MV ∧ rel_same_direction s u [p.following_heading_tolerance]
    ∧ rel_longitudinal_overlap s u ≥ 0 m ∧ accel s ≥ p.hard_acceleration ∧ accel u ≥ p.hard_acceleration`;
  - exhibition = `accel s ≥ p.exhibition_acceleration`.

## Choices the node left open
- `ru.subject` is written as the leaf `ru_subject s` in the applicability. The gate requires every
  claimed name to be used.
- The other contestant's motor-vehicle class reuses the same aggregate atom, as the obligation text
  states.
- I added no narrowings of my own. The record's narrowings (agency, and the d1/d2 readings) were not
  restated.

## Witnesses
There is one highway rectangle. Two 4.5 m cars start side by side from rest, eastbound, and keep
equal accelerations, so their bodies overlap fully at every instant.
- forbid: both cars accelerate at 4 m/s². That is above the hard threshold (3.0) and below the
  exhibition threshold (4.5), so only the contest limb decides the verdict.
- permit: both cars accelerate at 1 m/s².
- idle: the subject accelerates at 6 m/s² off the highway. The only highway region lies 50 m away,
  so the applicability is decidedly false.
- blind: the forbid scene with `kin.accel_longitudinal` masked.
- branch_1: the subject is alone and accelerates at 6 m/s², so the exhibition limb decides.
- branch_2: the subject is alone and accelerates at 1 m/s².

## Why I finished
The gate returned OK, and I had no remaining doubt about how the record's spans map to the rule.
