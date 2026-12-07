# NRS_484B_267_1b_o1 — task result

**Final verdict: OK** (10 witnesses, 23 names, composes nothing).

## Gate runs
1. Skeleton run (not counted): UNUSED_CLAIM on every claimed name, as expected before any formula was written.
2. BUILD_FAIL: `Term.measure` was given a third (params) argument. Dropped it.
3. WITNESS_FAIL: `blind` was violated instead of unknown. Masking `st.road_edge` adds the kind to `unobservedKinds` only (Core `Runtime/Manifest.lean`, `Mask.structure'`). The edge strip's geometry stays, so with s 6 m from the edge (the forbid geometry) the offset bound fails whatever the strip's kind. I rebuilt `blind` on the pull-over geometry: s stands 1 m left of the right edge strip, parallel, outside any intersection. Observed, that scene is compliant. Masked, it is unknown, because the strip's kind alone decides it.
4. An accidental identical re-run (not counted).
5. VACUOUS: the `ru_official_vehicle` and `ru_official_vehicle_kind` leaves, and the lane and roadway "parallel" disjuncts, were never exercised. I added `branch_5` (an official vehicle of a regulatory agency, lamp lit, s keeps driving: violated). I took the designated direction off the laned roadway (its lanes carry it), and added `branch_6` (an unmarked roadway that carries the direction itself, s pulls to the edge: compliant). `branch_4` (s stops on the shoulder: compliant) was added before run 3 to exercise the shoulder limb.
6. OK.

## How the rule is written (choices left open)
- **Class of s:** `ru_aggregate s DEF-NRS-484A-320::vehicle`.
- **Applicability:**
  - s occupies a highway.
  - There is some road user e that is not s, of the aggregate `authorized_emergency_vehicle` or an `official_vehicle` of kind `regulatory_agency`, with a lit red flashing front `sig_warning_lamp`. Its approach is immediate: `prim_closest_approach_within e s [horizon]`, and `prim_closest_approach_distance` is at most the clearance.
  - The p6 exception is negated: no `human_direction` device with role `police_officer` governs a `travel_region` s occupies and gives an indication. I wrote "any indication" as a disjunction over the spellings stop, proceed, slow and turn(left|right|straight|u_turn).
- **Obligation (b2):**
  - The position is due where, for one such e (class outside the window), the lamp and the immediate approach have held for the last `p.pull_over_time` (`holdsFor .time`; the gate accepts this as the `kin.time` claim).
  - **Position, (i) parallel:** a disjunction over an occupied lane, roadway or shoulder. Each disjunct is the dot product of `kin_heading` and `st_lane_direction`, by x/y components, compared with ≥ the tolerance.
  - **Position, (ii) right-hand edge:** on an occupied highway h, either:
    - s occupies a shoulder on h and some road edge on h has offset > 0; or
    - s occupies a roadway on h and some road edge on h has offset < 0 and ≥ −`p.pull_over_edge_offset`.

    I read "a road edge on it" as an edge on the highway (`st_on_way g h`).
  - **Position, (iii):** s occupies no intersection.
- **b1** (meets_duty) has no formula of its own: the record's residue states the duty is the same either way.
- **No narrowings declared.**

## Why I finished
The gate returned OK, with 4 of the 6 counted runs used. I wrote the remaining doubts (the blind geometry and the "any indication" reading) to `node_report.json`.
