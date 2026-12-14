# NRS_484B_450_1b — task result

**Final verdict: OK** (23 witnesses; "reported, not judged: 1 witness not decided with the run's
library as the rule-set members").

## Gate runs
1. `DECLARATION_MISMATCH` (skeleton, not counted): purposes and the `#requiredBy:halt` rule-set
   operator missing. → Wrote the rule (class, applicability, obligation, `purposes := [.standingOrParking]`)
   and all witnesses.
2. `VACUOUS`: the "s occupies no lane" guards did not change any verdict: `rel_occupies s l` (h11
   and h8) and `st_lane_enters l i` (h8). → Added lane 11 beside s in branch_15. Added branch_16, where a
   stop sign governs only the approach roadway under an occupied entering lane (violated), and
   branch_17, where s is on the approach roadway in no lane (not applicable).
3. `OK`.

After run 3 I only changed the rule's header comment.

## Choices
- h11: I wrote the carrier lane-first: a lane s occupies, or another `travel_region` only where s
  occupies no lane. This follows the record's "another travel region … where s occupies no lane".
  The entrance kind is driveway, private_road or property; the private attribute is not read.
- h5: `rel_surface_gap` is read as the plain distance (the two-argument form). The approach limb is
  `prim_closest_approach_within` together with `prim_closest_approach_distance < p.conflict_clearance`,
  both with `p.conflict_horizon`. The other road user must not be s (`.same`).
- h6: `.requiredBy .halt "s"`. Every witness has one small member rule in `setMembers`: a halt
  required when a flagger directs stop over a travel region s occupies. Without a member,
  `requiredBy` would be unknown everywhere. branch_6 exercises it.
- h8: "within p.stop_point_tolerance short of" is written as ground distance ≤ tolerance
  (`st_region_geometry_distance`). The record claims no atom that would also require the body to lie
  before the mark.
- I declared no narrowings.

## Why I finished
The gate returned OK. Every planned scenario has its planned verdict, and branches 2–17 exercise
every exception limb and both carrier guards.
