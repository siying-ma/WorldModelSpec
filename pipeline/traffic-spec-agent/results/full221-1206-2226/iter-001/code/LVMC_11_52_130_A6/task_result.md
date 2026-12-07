# LVMC_11_52_130_A6 — task result

**Final verdict: OK** (14 witnesses, 27 names, composes nothing).

## Gate runs
1. Skeleton runs (uncounted, identical files; three were accidental duplicate invocations):
   DECLARATION_MISMATCH: `purposes` and the `#requiredBy:halt` rule-set operator missing.
2. Counted run 1 — BUILD_FAIL: bare `0` speeds in the witness (no `OfNat Q`). Replaced by `Q.zero`.
3. Counted run 2 — **OK**. Gate note: "5 witness(es) not decided with the run's library as the
   rule-set members" (reported, not judged).

## How the rule is written
- Class: `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- Applicability: `ru_subject s` ∧ occupies some `sidewalk` ∧ ¬a4 ∧ ¬`requiredBy .halt "s"` ∧ ¬a6.
- a4: some road user `o`, not `s`, of `DEF-NRS-484A-285::traffic`, occupying a `highway` region, with
  `drv_interaction_in_path_ahead s o` and `rel_surface_gap [s,o]` (distance) ≤ `p.queue_standstill_gap`.
- a6: (i) a `human_direction` device, role `police_officer`, indication `stop`, governing a travel
  region `s` occupies; (ii) a travel region `c` `s` occupies, governed by a stop sign or a signal
  showing circular_red / flashing_red / red_arrow(any of the four directions), with `s` within
  `p.stop_point_tolerance` (`st_region_geometry_distance`) of a stop line or crosswalk marking `c`'s
  entrance, or (none marking it) of the intersection `c` enters, `s` not occupying that intersection;
  (iii) a railway signal/gate with lights flashing or gate lowering/down governing a travel region `s`
  occupies, `s` occupying no railway crossing.
- Obligation: `¬drv_motion_at_rest s ∧ ¬drv_motion_standing s` (both with `p.halt_speed_tolerance`).
- `purposes := [.standingOrParking]`; no narrowings declared.

## Choices the node left open
- "not in it" in a6 (ii) is read as attaching to the intersection limb (the subject not occupying the
  intersection), as the record's sentence places it; the stop-line/crosswalk limbs carry no such
  clause. Recorded as a doubt in `node_report.json`.
- "a red_arrow" is written as the four `red_arrow(<dir>)` spellings in disjunction.
- Witnesses: `setMembers` holds one small member rule (a vehicle occupying a driveway entrance must
  halt), whose case holds only in `branch_3`. Branches 3–8 exercise requiredBy, the stop-sign/stop-line,
  signal/crosswalk, stop-sign/intersection (with far marks on another lane), and the railway lights
  and gate limbs.

## Why I finished
The gate returned OK on the second counted run.
