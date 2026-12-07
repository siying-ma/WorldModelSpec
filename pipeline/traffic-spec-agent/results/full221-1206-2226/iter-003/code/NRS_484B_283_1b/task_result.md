# NRS_484B_283_1b — task result

**Final verdict: OK** (27 witnesses; every no_effect pair checked against its rule).

## Gate runs
1. **WITNESS_FAIL** (counted).
   - `forbid`, `blind` and `branch_3` came out unknown for `sampling_gap:onceWithin`. The 1.5 s departure window was sampled at 1 s, and Core needs consecutive observations at most d/2 = 0.75 s apart (`Time.adequate`).
   - `no_effect_3_*`: `NRS_484B_287_1c` never applied.
   - **Fix:** the forbid, permit, branch_2 and branch_3 traces (blind reuses forbid) are now sampled every 0.5 s, with the departure at t = 2 s. The two traffic signals of the no_effect_3 scene now also record `uncovered := some true`, `mounting := some .overhead` and a position.
2. Three more runs returned the same result on identical files. I triggered them by mistake, and the harness did not count them against the budget.
3. **OK** after the fix.
4. **OK** again after editing only the header comments of the two files.

## How the rule is written (all from the record; no narrowing declared)
- **Class (s4):** `ru_aggregate(s, DEF-NRS-484A-165::pedestrian)`.
- **Applicability (s5, the departure).** Either branch counts:
  - s occupies and enters some roadway (`rel_occupies` plus `drv_position_enters_region`).
  - s leaves some safety zone (`drv_position_leaves_region`) and then occupies some roadway (`rel_occupies`).
  - The `rel_occupies` next to the entry adds nothing, because entering already implies occupying. It is there only to tie the roadway variable to s with the anchoring atom.
- **Obligation:** `¬(sudden ∧ some vehicle too close)`.
  - **sudden:** `¬onceWithin(time, p.pedestrian_sudden_departure_window, s, drv_motion_at_rest(s; p.halt_speed_tolerance))`.
  - **vehicle too close:** some road user v with `ru_aggregate(v, DEF-NRS-484A-320::vehicle)` where:
    - `prim_closest_approach_within(v, s; horizon)` holds;
    - `prim_closest_approach_distance(v, s; horizon) < p.pedestrian_crossing_conflict_clearance`;
    - the stopping-distance test holds. Multiplied through by 2a so there is no division, it reads `speed² + 2a·t_pr·speed > 2a·rel_surface_gap(v, s)`, with 2a written as a + a.

## Witness choices and departures from the planned narratives
- **blind:** this is the forbid trace with `kin.speed` masked, which is the only id the plan masks. Masking speed also hides s's own speed, so the halt test is unknown as well. v's velocity is still recorded (the narrative says it is not), but the unrecorded speed alone makes the verdict unknown.
- **no_effect_5_broken:** this does not follow the plan's narrative ("walks a diagonal path outside the crossing the devices mark"). Instead, s walks the diagonal into the marked diagonal crossing while its pedestrian head shows a steady don't-walk, which is what violates 287_1e as its contract reads.
- **Other no_effect witnesses:** each one halts s at the curb inside the departure window before stepping off, so this rule is compliant. The rest of each scene is built to make the paired rule comply or break, and the gate confirmed every pair.
- **Unknown parameter values:** I could not read the values of the paired rules' own parameters (encounter reach, immediate-stop window, angle tolerances), so those scenes keep large margins.

## Why I finished
The gate returned OK on the final files. I found nothing wrong with the node, and no doubt about how a span is mapped is left open, so I wrote no node_report.json.
