# LVMC_11_30_020_o1 — task result

**Final verdict: OK** (17 witnesses, composes LVMC_11_30_060_A and LVMC_11_30_060_B)

## Gate runs
0. Two runs on the untouched skeletons (by mistake, before any edit) — CHECK_FAIL (the exceptions were not yet read). Both were reported as not counted against the budget, because the files were identical to the skeletons.
1. VACUOUS: in the obligation's re-selection of pedestrians, the leaves `rel_occupies p c`, `rel_occupies p i` and `stop_go_signal_operating i` moved no witness. All my not-applicable witnesses decided the verdict through the applicability alone. Added `branch_12` (intersection limb) and `branch_13` (crosswalk limb). In each, a second pedestrian makes the rule apply, while the pedestrian in conflict with s is excluded by an operating signal, so the scene is compliant.
2. OK.

## How the rule is written
- Class of s: `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- Selection of a pedestrian p (shared by the applicability and the obligation, per rule 3c):
  - p is a different road user from s and `ru_aggregate p "DEF-NRS-484A-165::pedestrian"`;
  - some roadway r is occupied by both s and p;
  - `drv_control_stop_go_signal_operating` holds for no crosswalk and no intersection that p occupies;
  - LVMC_11_30_060_A and LVMC_11_30_060_B do not apply with `s ↦ p`.
- Applicability: `existsUser p selection`.
- Obligation: `forallUser p (selection → (conflict → yields))`, judged at every observation.
  - `conflict` = `prim_closest_approach_within(s,p,horizon)` ∧ `prim_closest_approach_distance(s,p,horizon) < clearance`.
  - `yields` = `drv_motion_at_rest(s, halt tolerance)` ∨ `kin_accel_longitudinal(s) ≤ −conflict_response_deceleration`.

## Choices left open
None beyond the record. The rule declares no narrowings. t7 is the node's residue.

## Witnesses
- The eight planned witnesses: forbid, permit, idle, blind and branch_1–4, each with its planned verdict.
- Seven added branches, so that every leaf moves a decided witness:
  - branch_5: a signal operates at an intersection p occupies.
  - branch_6: LVMC_11_30_060_B applies (a pedestrian grade separation).
  - branch_7: p is on the sidewalk, not the roadway.
  - branch_8: the user crossing is a bicyclist, not a pedestrian.
  - branch_9: s is on the shoulder, not the roadway.
  - branch_10: the two do not approach within the horizon.
  - branch_11: they approach within the horizon but stay beyond the clearance.
  - branch_12 and branch_13: the obligation's re-selection, described above.

The geometry is in the witness file's header. Every conflict bound is met or missed by a clear margin, except branch_4. There, s is at rest short of c, the closest centre distance is 2.6 m and the clearance is 3 m.

## Why I finished
The gate returned OK. No doubt about the record's mapping remained, so I wrote no `node_report.json`.
