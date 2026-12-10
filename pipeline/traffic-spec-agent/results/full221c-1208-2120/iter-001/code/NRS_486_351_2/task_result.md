# NRS_486_351_2 — task result

**Final verdict: OK** (gate run 2 of 6: "12 witnesses, 6 names, composes nothing").

## Gate runs

1. `BARE_LITERAL`: formula literals [] ≠ the node's declared literals [('2', 'count')]. Rank condition d9 was written as "no third road user c, distinct from s and b, …", so the declared literal "two" was missing.
   - **Change:** d9 now uses the declared literal. The number of road users `c` on lane `l` that are `s`, `b`, or abreast of `s` or of `b` must be at most `two` (`.lit (Q.ofInt 2) .count`; Units has no count constructor).
2. `OK`.

(A shell call besides the gate command was refused by the hook before it ran; it was not a gate run.)

## The rule

- **Class of s:** `ru_aggregate` motorcycle ∨ moped ∨ trimobile (d4).
- **Applicability:** `ru_subject s` (d3). The record's applicability is "s … at the observation". The "same lane" condition (d6) therefore goes in the obligation's antecedent: a motorcycle alone on its lane is compliant, not outside the rule.
- **Obligation:** for every road user `b` and every lane `l`:
  - **If** `b` is not `s`, `b` is a vehicle (DEF-NRS-484A-320::vehicle), and both `s` and `b` occupy `l`,
  - **then** two things must hold:
    - `drv_interaction_draws_ahead_from_behind s b` does not hold;
    - either `drv_interaction_abreast s b` (p.following_heading_tolerance, p.in_lane_abreast_lateral_gap) does not hold, or the exception does.
  - **Exception:** all of the following hold:
    - `s` and `b` are each a motorcycle or a moped (d7);
    - the consent fact is declared for (s, b) and for (b, s) (d8);
    - the rank count on `l` is at most two (d9).
  - The exceptions are `meets_duty`, so they are joined beside the duty with `.or`.

## Choices the node left open

- **Lane quantifier:** the lane is quantified with `forallRegion "lane"` rather than an existential in the antecedent. That way d9's rank reads the same lane `l`. Because the lane sits in an implication's antecedent, this is equivalent to "some common lane".
- **Direction of "c abreast of s or of b":** written as `abreast c s ∨ abreast c b`.
- **"No third":** written as count ≤ 2 over {s, b, users on l abreast of s or of b}. Since s and b are on l, this is equivalent to the record's "no third c".
- **The count's term:** the aggregated term for the count is `0` (it is not read).
- **Narrowings:** none declared.

## Witnesses

There are 12 witnesses: the 9 planned ones, plus three of my own:

- **branch_6** (violated): the rank's other road user is a car, with both consents declared.
- **branch_7** (violated): a staggered three where the third is abreast of b only.
- **branch_8** (violated): a staggered three where s is in the middle.

The three extra witnesses make every leaf of d7 and d9 move a decided verdict.

## Why I finished

The gate returned OK on run 2. One doubt about how d9 reads a staggered formation is recorded in `node_report.json`.
