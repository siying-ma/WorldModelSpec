# NRS_484B_560_3_o2 — task result

**Final verdict: OK** (7 witnesses; the gate notes, without judging them, that 5 witnesses are not decided when the run's library replaces the witness's own set members)

## Gate runs
1. **BARE_LITERAL**: the formula held the literal 2 but not the declared literal 4. The record writes "four or more" as four pairwise distinct lanes, so the number 4 appeared nowhere in the formula. Fix: the pairwise-distinctness test became `.cmp (.cond coincide 0 4) .ge 4`. Here `coincide` is the disjunction of the six `.same` checks over l1..l4.
2. **VACUOUS**: the `st_lane_marking` variants and the two direction comparisons were exercised by no witness. The four-lane search is symmetric over l1..l4, so changing one lane's leaf never moved `idle`. Fix: two new witnesses. Each has three qualifying lanes plus a fourth lane that fails on exactly one condition: `branch_2` (no painted marking) and `branch_3` (the lane runs east, across s's line of travel). Both expect violated.
3. **OK**.

## How the rule is written
- Class of s: `ru_aggregate s DEF-NRS-484A-320::vehicle`.
- y2: `requiredBy .halt "s"`.
- y3: there is a railway crossing r with `st_railway_crossing_kind r railroad`, and either:
  - `rel_occupies s r`, or
  - there is a travel region l with `rel_occupies s l`, `prim_region_offset_along s r l > 0` and `st_region_geometry_distance s r ≤ p.crossing_queue_reach`.
- y9 (lifts_duty), negated in the applicability: there is a highway w that s occupies, with four distinct lanes l1..l4. Each lane:
  - lies on w (`st_on_way`);
  - has a painted marking: `st_lane_marking` with side left or right and type broken, solid, double_solid, solid_broken or dotted;
  - runs along s's line of travel: the dot product of its direction (`st_lane_direction` x/y) with s's heading (`kin_heading` x/y) is ≥ `p.following_heading_tolerance` or ≤ its negation.
- y8, the obligation: the count of road users u is below the literal 2. u is counted when it is s itself, or when it is of `DEF-NRS-484A-285::traffic`, is not s, and satisfies `drv_interaction_abreast s u (p.following_heading_tolerance, p.adjacent_line_lateral_gap)`.
- No narrowings of my own. Residues, operationalizations and the other declarations are as the skeleton wrote them.

## Choices the node left open
- The literal four had to appear in the formula, so I encoded distinctness as a comparison with it (see run 1). This doubt is recorded in `node_report.json`.
- The term counted inside `Term.aggregate count` is a zero literal; `count` only counts members.
- **Set members.** Each witness supplies one small rule, `member_flashing_railway_signal_halt`, for `requiredBy` to range over:
  - binder v;
  - applies when v occupies a lane that a railway signal with flashing lights governs;
  - it has a `requires .halt` case whose `shown` is speed = 0.

## Witnesses
- **Layout:** a northbound highway with a railroad crossing at y 20–30 m. Cars are 5 m × 2 m and at rest. The subject's front is 10 m before the crossing (the reach parameter is 30 m).
- **forbid:** another car stands 1 m to the left (the lateral-gap parameter is 3 m) on a two-lane two-way road.
- **permit:** the other car is queued 4 m behind the subject.
- **idle:** four painted lanes, two each way.
- **blind:** the same trace as forbid, with `kin.heading` and the three `rel.*` atoms masked. The verdict is unknown: the obligation's count is unknown, and the distance to the crossing (which reads the footprint) is unknown.
- **branch_1:** the subject stands on the crossing itself (violated).
- **branch_2** and **branch_3:** see run 2.

## Why I finished
The gate returned OK. One doubt is left for the reviewer, about how the literal four is encoded (in `node_report.json`).
