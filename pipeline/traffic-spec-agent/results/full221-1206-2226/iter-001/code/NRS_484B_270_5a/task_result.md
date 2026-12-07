# NRS_484B_270_5a — task result

## Final verdict

**UNANCHORED_VARIABLE.** The node is wrong. The files contain the record's applicability as written, which the gate refuses.

## Gate runs

1–4. **UNUSED_CLAIM** on the unchanged skeletons. I started these runs by mistake. The harness did not count them against the budget because the files were identical to the skeletons.
5. **UNANCHORED_VARIABLE** (the first counted run). The rule was fully written. The applicability `existsUser u (u ≠ s ∧ (u ∈ bicycle ∨ u ∈ electric_bicycle ∨ u ∈ electric_scooter))` binds `u` without tying it to `s`.
6. **OK**, as a diagnostic only: 10 witnesses. For this run, I temporarily conjoined `rel_contact s u ∨ ¬rel_contact s u` into the applicability. That clause adds nothing on these witnesses, where contact is always decided. The run shows that the obligation, the binder class and all ten witnesses pass every other check. I **reverted** the change afterwards. A tautology written to satisfy the anchoring check is not the record's applicability. It would also make the rule unknown wherever contact is unobserved.

The gate the harness re-runs on the files as they stand will return UNANCHORED_VARIABLE.

## How the rule is written (files as left)

- **d2 (subject):** the binder class is `ru_aggregate s "DEF-NRS-484A-130::motor_vehicle"`. "The driver of" is covered by the record's own agency narrowing, so the rule does not restate it.
- **d5 (trigger):** `existsUser u (¬same u s ∧ (ru_aggregate u bicycle ∨ ru_aggregate u electric_bicycle ∨ ru_aggregate u electric_scooter))`. This is the record's applicability word for word.
- **d4 + d3 (obligation):** for every rider `u` (the same selection written again), the rule requires:
  - `¬rel_contact s u`;
  - and, where `prim_closest_approach_within s u [p.conflict_horizon]` holds and `prim_closest_approach_distance s u [p.conflict_horizon] < p.conflict_clearance`, the vehicle responds. Either `drv_motion_at_rest s [p.halt_speed_tolerance]` holds, or `kin_accel_longitudinal s ≤ −p.conflict_response_deceleration`.
- **Choices:** "below" is read as strictly less than, and "at least a deceleration of" as at most the negated value. These are the record's own words, so I declared no narrowing.
- **Witnesses:**
  - The four planned ones: `forbid`, `permit`, `idle`, `blind`.
  - `branch_1`: contact alone, with both bodies at rest and overlapping.
  - `branch_2`: the halt branch, with the car at rest and a bicycle closing from behind.
  - `branch_3`: no approach within the horizon.
  - `branch_4`: an approach within the horizon, but to a closest distance of 5 m, above the clearance.
  - `branch_5` and `branch_6`: the electric scooter and electric bicycle aggregates.

## Why the node is wrong (for the plan agent)

**Span d5 (trigger), the record's `applicability`:** "Some road user u other than s, of the aggregate … bicycle, … electric_bicycle or … electric_scooter, is in the scene."

- That sentence ties the rider to the vehicle by no relation. The gate's anchoring rule (3b) refuses it: a quantifier with no tie only asks whether such a rider exists anywhere in the scene. A negated `same` ties nothing.
- The node does claim relations between `s` and `u`: `rel.contact`, `prim.closest_approach_within` and `prim.closest_approach_distance`. But d5's words, as the record maps them, use none of them. Putting one into the applicability would be a weaker or different fact than the record states on a trigger span, and a trigger span is never narrowed. I therefore cannot fix this in Lean.

**What the plan must change:** the applicability must select the rider through a relation to the vehicle that the node claims. Two possible routes:

- Make the duty arise with a rider in conflict or contact with the vehicle. For example, the trigger reads "a rider whose centre approaches s's within p.conflict_horizon, or whose body is in contact with s". `prim.closest_approach_within` and `rel.contact` are already claimed.
- Claim a proximity or visibility relation for d5, such as `rel.centre_distance` against a reading parameter, or `rel.visible`, so that "with a person riding …" names a rider near or visible to the driver.

Under either route the obligation as written stays valid. With the first route, `branch_3` (no approach) would expect `not_applicable` instead of `compliant`.

## Why I finished

The gate refuses the record's own applicability on anchoring grounds. The only way through was to add a tie the words do not state, which is outside a coding session's remit under rules 2 and 3b. The diagnostic run confirms that everything else in the rule and the witnesses is accepted. Once the plan adds a tie for d5, only the applicability and possibly `branch_3` need to change.
