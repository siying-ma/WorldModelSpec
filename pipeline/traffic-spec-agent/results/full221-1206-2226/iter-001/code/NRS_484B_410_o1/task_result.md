# NRS_484B_410_o1 — task result

**Final verdict: OK** (gate run 1 of 6: `OK — 16 witnesses, 14 names, composes nothing`).

## Gate runs
1. `OK`. This was the first run, so no edits came before it.

## The rule
- Class of `s`: `ru_subject s ∧ ru_aggregate s "DEF-NRS-484A-320::vehicle"` (s1, s4).
- Applicability: `prev(at_rest s ∧ ∃highway h. occupies(s,h) ∧ ¬noParkingSign ∧ ¬noParkingCurb)` (s5, plus s2 as a negated lifts_duty exception).
  - `noParkingSign`: a regulatory sign with code no_parking, no_standing or no_stopping, whose `prim_conditions_hold(d, s)` is true, and which `dev_governs` a travel region that `s` occupies.
  - `noParkingCurb`: a curb zone of kind no_parking, no_stopping or fire_lane that `s` occupies.
- Obligation: `at_rest s ∨ (¬A ∧ ¬rises ¬A)`, where A means: some user u with u ≠ s has `prim_closest_approach_within(s,u,horizon)` and a `prim_closest_approach_distance` below the clearance. Given ¬A, the second disjunct says ¬A now and ¬A at the previous observation.
- Case `unsafe_to_start` (requires halt): `when := prev A`, `shown := at_rest s`.

## Choices the node left open
- **"At the previous observation".** The language has no previous-observation operator. I wrote `prev φ := (φ ∧ ¬rises φ) ∨ rises ¬φ`, which gives exactly φ at the previous observation. At the trace's first observation `rises` is false, so `prev φ` reads φ at that observation itself. The consequence: at the first observation the rule applies only if `s` is at rest there, and then it is compliant. It is never violated at a trace's first observation.
- **Where `ru.subject` goes.** It is in the binder class, conjoined with the aggregate.
- No narrowings were declared. The record's own narrowings (agency on s1, the reading on s7) are not restated.

## Witnesses
All witnesses use 2-observation traces (0 ms and 1000 ms, window [0, 1000]).
- Planned witnesses: forbid, permit, idle, blind (kin.speed masked, and the trace is also passed through `Build.masked`), branch_1, branch_2, and stop_unsafe_to_start_halt / drive / creep.
- Extra witnesses I added to exercise leaves:
  - branch_3: fire-lane curb zone → NA.
  - branch_4: `s` comes to rest without starting → NA.
  - branch_5: off the highway → NA.
  - branch_6: unsafe approach only at the previous observation → violated.
  - branch_7: unsafe approach only at the start → violated.
  - branch_8: the other vehicle passes in the adjacent lane at 3.5 m, above the clearance → compliant.
  - branch_9: the other vehicle ahead drives away → compliant.

## Why I finished
The gate returned OK on the first run. One doubt is recorded in `node_report.json`: how the first observation of a trace is read.
