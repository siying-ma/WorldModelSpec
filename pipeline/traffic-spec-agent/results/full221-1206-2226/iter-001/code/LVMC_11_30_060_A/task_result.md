# LVMC_11_30_060_A — task result

**Final verdict: OK** (10 witnesses, composes nothing). 2 of 6 gate runs used.

## Gate runs
1. `VACUOUS` — the obligation's copy of the s7 exception (`dev_regulatory_sign_code d pedestrians_prohibited`,
   `dev_governs d r`) moved no witness: with one roadway, the applicability already excludes a governed roadway.
   Change: added the witness `branch_3` (compliant). The pedestrian walks on the seam of two adjacent roadways. One
   is governed by a pedestrians_prohibited sign and has a conflicting car on it. The other is ungoverned and has no
   vehicle. The rule applies through the ungoverned roadway, and the sign lifts the duty toward the car on the
   governed one. The rule is unchanged.
2. `OK`.

## How the rule is written
- Class (s1): `ru_aggregate s "DEF-NRS-484A-165::pedestrian"`.
- Applicability: there is some `roadway` region r where `rel_occupies s r` holds and no `regulatory_sign` d with
  code `pedestrians_prohibited` governs r (s2, s7 negated). Also, s occupies no `crosswalk` region (s3).
- Obligation: the roadway r is selected again with the same conditions (s occupies it, no such sign governs it).
  Then, for every road user v that is not s, is `ru_aggregate v "DEF-NRS-484A-320::vehicle"` and has
  `rel_occupies v r` (s6), this must hold: ¬(¬`drv_motion_at_rest s p.halt_speed_tolerance` ∧
  `prim_closest_approach_within s v horizon` ∧ `prim_closest_approach_distance s v horizon < clearance`)
  (s4, s5).
- Case `conflict_with_vehicle_on_roadway` (requires halt): `shown` = s at rest. `when` = some roadway selected
  again as above, with some vehicle on it in conflict with s.

## Choices the node left open
- s3 (no crosswalk) is about the pedestrian's footprint, not about the selected roadway. So it is kept in the
  applicability only and is not repeated in the obligation's re-selection of r (rule 3c). The s7 exception is about
  the roadway, so it is carried, negated, in both places.
- No narrowings were declared. The record's own narrowings of s2, s4 and s7 are not restated.
- Witness geometry: one roadway x ∈ [-50, 50] m, y ∈ [-5, 5] m. The pedestrian crosses north from (0, 0) at
  1.4 m/s (walk), 0.3 m/s (creep) or 0 (halt). A car heads east at 8 m/s from x = -12 m. There are 3 observations
  0.5 s apart. Against the reading's 3 s horizon and 3 m clearance, the closest-approach centre distance is about
  2.07 m (walk), 0.45 m (creep) and 0 m (halt), always within the horizon. The halt, drive and creep witnesses
  share the car and the place; only the pedestrian's motion differs.

## Why I finished
The gate returned OK. I have no open doubt about how the node maps its spans.
