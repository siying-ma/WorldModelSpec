# LVMC_11_30_060_B — task result

**Final verdict: OK** (9 witnesses, 10 names, composes nothing).

## Gate runs
1. **VACUOUS** — the leaves `dev_regulatory_sign_code d pedestrians_prohibited` and `dev_governs d r`
   in the obligation (the s7 exception, re-bound with the roadway's selection per rule 3c) moved no
   witness: in `branch_1` the applicability already fails, so the obligation is never evaluated.
   I added witness `branch_2` (compliant). The pedestrian straddles two roadways of a divided
   highway under the overpass. A pedestrians_prohibited sign governs only the northern roadway, and
   the car in conflict is on that roadway only. The southern roadway engages the rule; the northern
   one is excluded and raises no duty. Without the exception leaf, the result would be violated.
2. **OK**.

## How the rule is written
- Class: `ru_aggregate s DEF-NRS-484A-165::pedestrian`.
- Applicability: there is some `roadway` r where `rel_occupies s r`, some
  `pedestrian_grade_separation` g where `rel_occupies s g`, and no `regulatory_sign` d with code
  `pedestrians_prohibited` that `dev_governs` r. The s7 exception is lifts_duty, so it is negated.
- Obligation: for every roadway r selected as in the applicability (including the exception), and
  every road user v other than s that is a `DEF-NRS-484A-320::vehicle` with `rel_occupies v r`:
  `¬(¬drv_motion_at_rest(s, p.halt_speed_tolerance) ∧ prim_closest_approach_within(v, s, horizon) ∧
  prim_closest_approach_distance(v, s, horizon) < clearance)`.
- Case `conflict_with_vehicle_on_roadway` (requires halt): `shown` is at rest. `when` is the same
  roadway selection plus some vehicle on it in conflict.

## Choices left open
- I wrote the s7 exception into the roadway's selection, because it speaks of the selected roadway
  (rule 3c). The obligation and the case therefore carry it again for each roadway.
- I used the device quantifier's kind `regulatory_sign` together with the code attribute atom. I did
  not read the sign's `conditions`, because the record claims no conditions primitive. Witness signs
  carry `conditions := some {}`.
- The grade-separation region is not tied to the roadway r: the record's applicability states the
  two overlaps separately.
- I added no narrowings.

## Why I finished
The gate returned OK, and every planned witness plus `branch_2` passes.
