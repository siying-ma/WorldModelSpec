# LVMC_11_30_130_o1 — task result

**Final verdict: OK** (8 witnesses, composes nothing).

## Gate runs
1–4. `UNUSED_CLAIM` on the untouched skeletons. The harness did not count these runs. Run 1 was a deliberate baseline. Runs 2–4 were accidental: I sent the gate command while trying to run other shell commands, which are not allowed.
5. `OK` — the first run on the written rule and witnesses.

## The rule
- Class of `s`: `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- Applicability: `.tt`. The record's applicability is "the subject is a vehicle", and the class already says that. s1 is a residue. s5 and s6 pick out pedestrians inside the obligation, as the record's obligation states.
- Obligation: `∀ p, (ru_aggregate p "DEF-NRS-484A-165::pedestrian" ∧ ∃ r:roadway, rel_occupies p r) →
  (rel_contact s p → drv_motion_at_rest s) ∧
  (prim_closest_approach_within s p H ∧ prim_closest_approach_distance s p H < clearance →
   drv_motion_at_rest s ∨ kin_accel_longitudinal s ≤ −p.conflict_response_deceleration)`.
  The distance is read only under the `within` conjunct, which is where it is defined.

## Choices left open
None. The record fixes every part of the formula, so I declared no narrowings.

## Witnesses
The five planned ones (forbid, permit, idle, blind, branch_1), plus three branches I added to exercise more leaves:
- branch_2: a pedestrian walks into a standing car. Contact and a conflict happen while the car is at rest, so it is compliant (exercises at-rest).
- branch_3: a pedestrian on the sidewalk is passed 2.5 m away. It is compliant because the pedestrian is not on a roadway (exercises the roadway condition).
- branch_4: a pedestrian on the roadway is passed 5 m away, beyond the clearance. It is compliant (exercises the distance comparison).

## Why I finished
The gate returned OK, and I have no doubt left open about the node's mapping.
