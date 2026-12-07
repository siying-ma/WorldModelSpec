# NRS_484B_287_1b — task result

**Final verdict: OK** (gate run 1 of 6).

## Gate runs
1. `OK` — 14 witnesses, composes NRS_484B_290_o1; no_effect entries for NRS_484B_290_o2 and _o3
   checked on their paired witnesses. Nothing changed after it.

(Earlier, one shell call that was not the gate command was refused by the hook. It did not run and did not use a gate attempt.)

## How the rule is written
- Class of `s`: `ru_aggregate s "DEF-NRS-484A-165::pedestrian"`.
- Applicability:
  - r3: there is a roadway `r` that `s` occupies and that lies on a highway `h` (`st_on_way r h`). For every lane `s` occupies, `drv_motion_moves_along_carrier s l` (p.halt_speed_tolerance, p.pedestrian_along_way_tolerance) is false.
  - r4: `s` occupies a `pedestrian_grade_separation` region.
  - r1: the exception is `¬ ∃ v. ruleApplies NRS_484B_290_o1 [p↦s, s↦v]`.
- Obligation:
  - Either `drv_motion_at_rest s` (p.halt_speed_tolerance) holds, or the following holds for every roadway `r` that `s` occupies and every highway `h` that `r` lies on. This repeats the applicability's choice of highway in full.
  - For every road user `v` that is a vehicle (`ru_aggregate v "DEF-NRS-484A-320::vehicle"`) and occupies `h`, it is not the case that `prim_closest_approach_within v s horizon` holds while `prim_closest_approach_distance v s horizon` is below the clearance.
  - So the duty is owed toward the vehicles of each such roadway or highway, as the record states.
- Case `conflict_with_vehicle_on_highway` (requires halt):
  - `when`: some vehicle on the highway of a roadway that `s` occupies is in that conflict with `s`.
  - `shown`: `drv_motion_at_rest s`.
- I added no narrowings. Every span is written as the record maps it.

## Choices left open
- I wrote the highway re-binding in the obligation as "the roadways `s` occupies → the highways they lie on". The grade-separation condition does not appear in it, because no claimed atom relates the separation to the roadway. Wherever the rule applies, that condition already holds.
- Witness `branch_3` was added: a pedestrian walking along the lane under the overpass gives not_applicable. It exercises the `moves_along_carrier` leaf.
- Witness geometry is described in the witness file's header.

## Why I finished
The gate returned OK on the first run, and no doubt about the record's mapping remains open.
