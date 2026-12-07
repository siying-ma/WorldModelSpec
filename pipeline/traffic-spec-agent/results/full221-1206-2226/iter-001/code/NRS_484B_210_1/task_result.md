# NRS_484B_210_1 — task result

**Final verdict: OK** (21 witnesses, 34 names, composes nothing)

## Gate runs
1. `BUILD_FAIL` — one extra closing parenthesis in `condB`. Fixed.
2. `WITNESS_FAIL` — `branch_5`: the overtaken vehicle's heading did not follow its 10 deg/s yaw rate over the 2 s intervals, so the adapter could not have produced the trace. Cut that witness down to one observation, where the turn is caught while it is under way.
3. `OK`.

## How the rule is written
- **Class:** `ru_aggregate(s, DEF-NRS-484A-320::vehicle)`.
- **Applicability (t2):** there is some `v` such that `v ≠ s`, `v` is a vehicle, `v` is not at rest (`drv_motion_at_rest`), `drv_interaction_passes_alongside(s, v)` holds, and `rel_bearing s v "left"` holds.
- **Obligation:** for every such `v`, (a) holds, or the pavement is unobstructed and one of (b), (c) or (d) holds. Every exception is `meets_duty`, so each one sits beside the duty.
  - **(a):** `v`'s turn indicator is left, or `v`'s hand signal is left, or `v` occupies an intersection with yaw rate above `p.yaw_rate_resolution`.
  - **(b):** `s` occupies lane L, which is on highway h (`st_on_way`), with count ≥ 2. Some lane L2 on h has a direction opposite to L's (dot product of the normalised directions < 0) and count ≥ 2. No standing vehicle occupies L.
  - **(c):** P(s) holds: `s` occupies a highway, and either a paved shoulder or a roadway with no lane. No standing vehicle occupies the shoulder or roadway `s` occupies. Then (1) or (2):
    - (1) `distanceWhile s P ≤ 200 ft`, or `s` is a subsection-4 class on a paved shoulder governed by a `shoulder_use_permitted` sign whose conditions hold (`prim_conditions_hold`).
    - (2) `¬(P since (P ∧ s on an intersection or on a private driveway / private_road / property entrance))`.
  - **(d):** `s` occupies a one-way roadway and a lane with count ≥ 2.
  - **Unobstructed:** no obstruction of kind debris, excavation, barrier, stalled_vehicle_wreckage or other, and no bare hose, lies within `p.pavement_obstruction_reach` of `s`'s body.
- **Subsection 4 classes:** authorized emergency vehicle; `fact.emergency_vehicle_permit`; `ru_official_vehicle` with kind incident_management or coroner; tow car; bus that is also `ru_transit_bus`.

## Choices the node left open (layout only; no narrowing declared)
- **Unobstructed written once.** The unobstructed condition appears in (b), (c) and (d), so it is written a single time: `U ∧ (b ∨ c ∨ d)`. In three-valued logic this is the same function as `(b∧U) ∨ (c∧U) ∨ (d∧U)`.
- **"Other than s and v" dropped.** The "no standing vehicle other than s and v / other than v" exclusions are not written. Under the applicability, `v` is not at rest and `s` is faster than `v`, so neither can be standing, and the exclusion changes nothing.
- **"On a highway" in P(s).** Written as `s`'s footprint overlapping a highway region (`rel_occupies`, `st.highway`), as the t6 element maps it.
- **Literal "two".** Written as `.lit (Q.ofInt 2) .count`. There is no `Units` constructor for counts, and the gate accepted it.

## Witnesses
The 8 planned witnesses, plus `branch_5` to `branch_17`, which exercise every limb:
- `branch_5`: the turn already under way in an intersection.
- `branch_6`: the shoulder run crosses an intersection.
- `branch_7`: a standing vehicle in the subject's lane.
- `branch_8`: a standing vehicle on the shoulder.
- `branch_9`: the unmarked part of the roadway, at 32 m.
- `branch_10`: the same, with a standing vehicle there.
- `branch_11`: an uncovered hose 1.25 m away.
- `branch_12`: a sign but no subsection-4 class.
- `branch_13` to `branch_16`: one witness for each subsection-4 class.
- `branch_17`: an arm signal.

## Why I finished
The gate returned `OK`. The doubts I could not settle are in `node_report.json`.
