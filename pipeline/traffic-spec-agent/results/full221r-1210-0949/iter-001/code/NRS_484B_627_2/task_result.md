# NRS_484B_627_2 — task result

**Final verdict: OK** (gate run 2 of 6).

## Gate runs
1. `BUILD_FAIL`: the witness file used `at` as a helper name, but `at` is a Lean keyword. I renamed it to `nth`.
2. `OK`: 15 witnesses, 12 names, composes nothing. The gate also said: "reported, not judged: 8 witness(es) not decided with the run's library as the rule-set members". Their verdicts depend on `requiredBy .halt "s"`, and that is unknown when it is read against the run's library instead of the witnesses' own `setMembers`.

## How the rule is written
- **Class of `s`:** `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- **Applicability**, all of these together:
  - `ru_subject s` (s2);
  - `drv_motion_at_rest s [p.halt_speed_tolerance]` (s3);
  - some `roadway` region that `s` occupies (s4);
  - not s7: `ru_disabled s`, or a traffic member `c ≠ s` in `s`'s path ahead with `rel_surface_gap s c ≤ p.queue_standstill_gap`, or a traffic member `c ≠ s` with `rel_bearing s c "x" > 0` that approaches `s` within `p.conflict_horizon` to a centre distance `< p.conflict_clearance`;
  - not s8: `requiredBy .halt "s"`.
- **Obligation:** there is no traffic member `b ≠ s` that occupies a `highway` region, has `s` in its path ahead (`drv_interaction_in_path_ahead b s`), and either:
  - **impedes:** closest approach within the horizon, at a distance below the clearance; or
  - **blocks:** `since` that approach, at every observation `s` has stayed in `b`'s path ahead with the body gap ≤ `p.queue_standstill_gap`.
- **Purposes:** `[.standingOrParking]`. The skeleton left this field out; the node declares it.

## Choices the node left open
- **`rel_surface_gap` is read without a component.** This gives the nearest-point distance, which matches "the gap between their bodies". I added no narrowing.
- **The longitudinal sign of `rel_bearing`** is read as the `"x"` component compared with `zeroMetres`.
- **Witness windows:** forbid, blind, branch_6 and branch_7 judge only the instants after `b`'s approach, so the block limb is tested on its own. purpose_standing_or_parking_halt has no window, so it tests the impede limb.
- **Rule-set member:** each witness carries one small rule in `setMembers`, `WITNESS_STOP_SIGN_HALT`. It says a stop sign governing the lane the road user occupies requires a halt.
- **Extra branches I added:**
  - branch_6: a car oncoming in `s`'s lane (the approach limb of s7);
  - branch_7: `b` held 6.5 m behind, beyond the standstill spacing;
  - branch_8: wide trucks laterally offset 2.55 m, so `s` is in `b`'s path ahead but no centre conflict occurs;
  - branch_9: `b` approaches from off the highway.

## Doubts (also in node_report.json)
- **s8:** with the run's own library, `requiredBy halt` leaves 8 witnesses undecided, as the gate reported.
- **s7 / s5:** the "other than s" (`same`) conjuncts do no work in practice, because a road user is never in its own path ahead.

## Why I finished
The gate returned OK. The rule states the node's elements, operationalizations and rule set without adding anything, and every planned witness, plus the extra branches above, gets its expected verdict.
