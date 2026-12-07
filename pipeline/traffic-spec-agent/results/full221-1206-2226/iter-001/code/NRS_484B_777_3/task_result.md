# NRS_484B_777_3 — task result

**Final verdict: OK** (11 witnesses, 6 names, composes nothing)

## Gate runs
1. `BARE_LITERAL` — the obligation was the record's existential over two others (u1, u2), so the
   declared literal "two" (count) appeared nowhere. Rewrote the obligation as a count of the rank.
2. (Not counted: the files were unchanged, and the gate re-reported `BARE_LITERAL`. I ran it by
   mistake. A separate stray command was refused by the shell hook and never ran.)
3. `BUILD_FAIL` — two doc comments in a row, left over from the edit. Removed one.
4. `OK`.

## How the rule is written
- Class of `s` (w1): the three admitted aggregates OR-ed together, each as `ru_aggregate` with its id.
- Applicability: `s` not `drv_motion_at_rest` (p.halt_speed_tolerance), as the record's
  applicability says; `s` occupies a `roadway` region (w2); `s` occupies no
  `bicycle_lane_or_path` region (w4, lifts_duty, negated).
- Obligation (w3): `not (count{u | inRank u} > 2)`, where the 2 is written as
  `.lit (Units.ratio 2 1) .count` and `inRank u` holds when either:
  - u is `s`, or
  - u is another moving rider of the aggregates that is abreast of `s`, or abreast of another
    such rider v (v ≠ u) that is itself abreast of `s`.

  This is the same as the record's "two distinct others u1, u2 with abreast(s,u1) ∧
  (abreast(s,u2) ∨ abreast(u1,u2))". If both counted riders are directly abreast of `s`, take
  them as u1 and u2. If one is counted through a rider v, take v as u1 and that rider as u2.
  The aggregated term is `zeroMetres`, a constant that is always defined; only the count is read.

## Choices the node left open
- Writing the obligation as a count. The gate requires the literal to appear, and the record's
  existential form has nowhere to put it. The count is logically equivalent to the record's
  formula. I declared no narrowing.
- `Units` has no count constructor, so the literal is written as `Units.ratio 2 1` with the
  unit tag `.count`.

## Witnesses
`forbid`, `permit`, `idle`, `blind` as planned, plus:
- `branch_1`: on a shoulder only → N/A.
- `branch_2`: all riders at rest → N/A.
- `branch_3`: the third rider at rest → compliant.
- `branch_4`: the third rider is a motorcycle → compliant.
- `branch_5`: subject is an e-bike, with mixed classes → violated.
- `branch_6`: subject is an e-scooter, with mixed classes → violated.
- `branch_7`: subject in the middle of the rank; the outer two are not abreast of each other → violated.

## Why I finished
The gate returned OK. The one open doubt (the count form) is recorded in `node_report.json`.
