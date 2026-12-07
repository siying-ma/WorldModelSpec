# Plan — iteration 3 (returned laws)

## LVMC_11_30_030 (LVMC-11-30-030)

**What came back:** WITNESS_FAIL on `blind`. The manifest masked `kin.position`, `rel.bearing` and
`rel.longitudinal_overlap`. That made the ground distance from w's body to the crosswalk
(`st_region_geometry_distance`) absent. The verdict therefore turned unknown on an atom the
manifest did not mask.

**Decision:** keep the record and change only `blind`. It now masks `st.region_geometry`, which
the node claims on a1. With the crosswalk boundary unobserved, "stopped at a crosswalk" is unknown.
That leaves the applicability unknown and the verdict unknown for exactly the masked atom. Every
other mapping is unchanged; no mapping the returned reason concerns was found wrong.

**Would reverse it:** the gate reporting that `rel.occupies` is computed from region geometry.
Then the masking would also hide the pedestrian's occupancy. That would still give unknown, but
for a second atom, and both would have to be masked.

## LVMC_11_52_030_B (LVMC-11-52-030-B)

**What came back:** VACUOUS on the `drv.motion.at_rest` leaf of the taxicab exception. That leaf
is logically redundant:
- the exception can only matter where s is standing;
- standing implies at rest.

**Decision:**
- Drop the halt condition from the taxicab branch.
- s7's "to stop, stand, park" is now carried by the standing the duty already reads on s1. The
  s7 element claims only the taxicab aggregate.
- The obligation is now: not standing, or (taxicab, and every governing parking_restricted zone
  sign's conditions hold).

The scenarios are unchanged. Each one has the sign's conditions failing, so the unresolved
taxicab membership never decides a witness.

**Would reverse it:** the gate flagging the `ru.aggregate` taxicab leaf as vacuous. It is always
unknown under the run's reading. That would make the law wait on gap G35, the same atom gap filed
for LVMC-11-60-040.

## NRS_484B_267_2a (NRS-484B-267-2a)

**What came back:** the record was planned on an older version of `NRS_484B_600_1a`.

**Decision:** re-plan on that rule's current record. Its applicability is "s, a vehicle, on a
highway"; its obligation is the surrogate speed bounds. The composition is unchanged: `as:
compliance`, s→s. The rule is the duty to slow "to a speed that is reasonable and proper". A
composed rule that is not engaged counts as complied with, so s off a highway owes nothing beyond
the 600 criteria, as the words intend.

- `param_proposals` are dropped: every parameter is now in the catalogue.
- The "preparing to move" spans reuse the mappings of 267_2c and 267_2d.

**Would reverse it:** a further revision of `NRS_484B_600_1a` that changes its subject binder or
adds cases.

## NRS_484B_270_2b_o2 (NRS-484B-270-2b)

**What came back:** the record was planned on older versions of `NRS_484B_213_1`, `_2a` and
`_2c`.

**Decision:**
- Re-plan on their current records. They declare no cases, so the compliance compositions in the
  permits case `pass_rider_left_of_centre_or_in_no_passing_zone` stay as they were. "Except as
  otherwise provided in NRS 484B.213 and 484B.217" keeps those restrictions in force on the
  authorization: the authorization holds only where the subject complies with them.
- The duty itself is unchanged: pass on the rider's left, at a gap of at least the larger of
  3 ft and speed × `p.bicycle_passing_clearance_per_speed`.
- `param_proposals` are dropped because they are all catalogued.
- `blind` masks the same atoms as the accepted o3's `blind`, which passed the gate.
- The accepted nodes `NRS_484B_270_2b_o1` and `_o3` are left out, per the rule for an accepted
  node of a returned law.

**Would reverse it:** a 213 or 217 node declaring a case that provides otherwise for the
authorization. It would then be read as an `unless` on B17/B18 rather than as compliance.

## For the operator

- LVMC-11-52-030-B reads DEF-LVMC-11-02-140::taxicab. The run classifies every class under it as
  unresolved, so the taxicab exception can never be decided true. Where the sign's conditions hold
  for a standing taxicab, the verdict is unknown. Two things would make it decidable:
  - include `ru.taxicab` under that aggregate; or
  - resolve G35.
- All parameters named are catalogued; none are proposed this iteration.
