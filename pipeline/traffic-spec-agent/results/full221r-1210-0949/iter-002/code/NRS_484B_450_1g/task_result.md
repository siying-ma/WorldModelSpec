# NRS_484B_450_1g — task result

**Final verdict: OK** (23 witnesses, 30 names, composes nothing; the gate notes "1 witness(es) not
decided with the run's library as the rule-set members", reported, not judged).

## Gate runs
1. (Run by mistake on the untouched skeletons; the harness did not count it.) DECLARATION_MISMATCH:
   `purposes` and the `requiredBy halt` rule-set operator were missing. Fixed by writing the rule
   and adding `purposes := [.standingOrParking]`.
2. GATE_TIMEOUT (stack overflow). The s11 distance used `Term.cond` for the positive part of each
   component's excess, so one comparison held four `cond`s, and the case split blew up. Rewrote the
   positive part as `e + |e|`, with no `cond`.
3. VACUOUS on three leaves inside the lane-first carrier guards: `rel_occupies s l` in the
   applicability guard, and `rel_occupies s l` / `st_lane_enters l x` in the s8 guard. Added
   branch_16 and branch_17, both with a roadway written with lanes (no direction, no entrance
   record) beneath s's lane. That is the situation the guards exist for: without the guards the
   roadway would make the verdict unknown.
4. **OK.**

## Choices the node left open
- **s11 distance.** "Ground distance from s's body outline to d's position" is computed from
  kin.position, kin.heading and kin.extent. The point is resolved into components along and across
  the heading, and each component's excess over half the length or width gives the
  outline-to-point distance. To avoid any bare figure, both sides are multiplied by four, and the
  bound is written as 30 ft added four times and squared.
- **s12 carrier guard.** The record says "a lane, or where it overlaps no lane another travel
  region". This is written as `st_lane c ∨ ¬∃ lane l (rel_occupies s l)` inside one travel-region
  quantifier.
- **s8 carrier guard.** The record gives no guard here. The `st.lane_enters` contract requires one
  for a quantifier over `travel_region`, so it is written as that contract states it: `c` is a lane,
  or no lane s occupies enters `x`.
- **s8 red indications.** These are circular_red, flashing_red and red_arrow for all four arrow
  directions ("a red_arrow" names no direction).
- **s6.** `requiredBy halt s`. The witnesses carry one small member rule in `setMembers`: a flagger
  directing stop who governs a region the road user occupies requires a halt (branch_5). Without a
  member the operator is unknown and forbid would not be decided.
- No narrowings were declared.

## Witnesses added beyond the plan
- branch_5: flagger stop → compliant (s6).
- branch_6: police stop → compliant (s7).
- branch_7: lane-less roadway → violated.
- branch_8: railway signal → violated.
- branch_9: crossing pedestrian, closest approach → compliant.
- branch_10: car 8 m ahead → violated.
- branch_11: stop sign at stop line → compliant.
- branch_12: crosswalk → compliant.
- branch_13: intersection edge → compliant.
- branch_14: front inside the intersection → violated.
- branch_15: stop line of a lane-less roadway → compliant.
- branch_16 and branch_17: the roadway-beneath guard tests.

## Why I finished
The gate returned OK, and I found nothing wrong with the node. The `st.lane_enters` guard on s8 is
written as that contract requires and changes nothing the record states.
