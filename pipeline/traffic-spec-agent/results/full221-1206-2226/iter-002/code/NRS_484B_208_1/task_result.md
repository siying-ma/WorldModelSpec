# NRS_484B_208_1 — task result

**Final verdict: OK** (35 witnesses, 41 names, composes nothing). Three doubts are filed in `node_report.json`.

## Gate runs
1. **UNUSED_CLAIM**: run on the untouched skeletons by mistake. The harness did not count it against the budget.
2. **VACUOUS**: the rule and the first 21 witnesses built and passed. The applicability leaf `dev_governs d2 L` was not exercised. In the obligation, which restates C(s) inside `holdsFor`, many leaves of the multi-leaf exceptions were not exercised: left turn, beacon, HOV lane, right-neighbour blocked or closed, the `ru_aggregate v vehicle` leaf of the passing exception, and `fact.on_official_business`. I added `branch_18`–`branch_31`. Each exception except the HOV, sign and cones cases (branches 21, 27, 28) holds for the first 5 observations and then lapses, so the rule is compliant. Those three use a split geometry: the left and right lanes end at x = 100 m, and the designation or device covers only the first segment. `branch_20` expects violated: a flashing beacon on the left lane and a second speed sign (a minimum) that governs only lane 12.
3. **OK**.

## How the rule is written
- **Applicability** is C(s). **Obligation** is `¬ holdsFor .time p.left_lane_continuation_time s C(s)` (s4 "continue"). The time window carries `kin.time`.
- **C(s):** some lane L that s occupies, with:
  - ordinal < 2 (that is, 1) and a lane count of at least 2;
  - L on a highway h and on a controlled-access region c;
  - a painted right marking;
  - a governing maximum speed sign whose limit is in effect, with s below it. The beacon rule uses `definedWhen` on "the only speed sign governing L", so it is unknown where two signs govern L;
  - a faster motor vehicle b in L following s;
  - none of the exceptions. They are negated: (a)(2) and (a)(4) inside h's scope, (a)(3), (b) and (c) inside L's scope, and (a)(1), (d) and (e) at the top.
- **s19 standard:** the record's gap-acceptance limbs.
  - "Within the right lane's width beyond its half-width" is written with no figure: 2·|offset| ≤ 2·width(L2) + width(s), with each doubled term written as a sum.

## Choices the node left open
- **s2:** Core's kinds `highway` and `controlled_access` are disjoint, so no single region can be both. I read the span as L lying on both a highway region and a controlled-access region (doubt filed).
- **s6:** "leftmost" is written as ordinal < the text's literal two, because no literal 1 is declared (doubt filed).
- **s19 hose:** written as ¬`st_obstruction_protected`, which is unknown where protection is not recorded (doubt filed).
- I added no narrowings.

## Why I finished
The gate returned OK. The remaining doubts concern how the record's mapping fits Core's kind hierarchy, not the reading of the law, so they are reported for review rather than treated as a broken node.
