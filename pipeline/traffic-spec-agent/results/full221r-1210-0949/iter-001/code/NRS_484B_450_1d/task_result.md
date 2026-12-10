# NRS_484B_450_1d — task result

**Final verdict: OK** (21 witnesses, 30 names, composes nothing).

## Gate runs
1. Skeleton baseline (uncounted, files identical to the skeletons): DECLARATION_MISMATCH. The
   skeleton had no `purposes` and no rule-set operator. Fixed by adding
   `purposes := [.standingOrParking]` and writing s6 as `.requiredBy .halt "s"`.
2. WITNESS_FAIL: the hydrant was a `Build.point` with no boundary, so the adapter rejected every
   trace (with occupancy observed, every structure needs a boundary). Made the hydrant a
   0.4 m square, keeping its reference point.
3. OK. The gate also noted, without judging it, that "1 witness(es) not decided with the run's
   library as the rule-set members". Most likely this is `branch_8`: its law exception depends on the
   witness's own flagger member rule, which is not in the run's library.

## Choices
- **Rule:** I wrote it as the record's applicability and obligation state them, so there are no
  narrowings. Choices the record left open:
  - `rel_surface_gap` is read without a component, which gives the distance between the bodies
    ("the gap between their bodies").
  - "red_arrow" is written for all four arrow directions, as one leaf of one atom.
  - `ru_subject s` is placed in the applicability.
- **Rule-set members:** every witness's `setMembers` holds one small rule, `witness_flagger_stop`.
  A flagger's stop direction governing a travel region the road user occupies requires a halt
  (case `flagger_stop`, `requires .halt`). Without a member that declares a halt case,
  `requiredBy` would be unknown in every witness. A flagger was chosen so that it does not overlap
  the police-officer exception (s7) or the device exception (s8).
- **Witnesses:** the 8 planned ones, plus `branch_3`…`branch_15` so that every leaf is exercised:
  - `branch_3`: a no_parking sign governs the lane → not applicable.
  - `branch_4`: s overlaps a no_parking curb zone → not applicable.
  - `branch_5`: angle parking within 15 ft with the ordinance assumption false → not applicable.
  - `branch_6`: queued behind a halted car, so the conflict exception holds through the path ahead
    → compliant.
  - `branch_7`: a car crossing within the conflict horizon, so the conflict exception holds through
    the closest approach → compliant.
  - `branch_8`: the flagger, so the law exception holds → compliant.
  - `branch_9`: a police officer → compliant.
  - `branch_10`: a stop sign with a stop line → compliant.
  - `branch_11`: a stop sign with a crosswalk → compliant.
  - `branch_12`: a stop sign at the edge of the intersection → compliant.
  - `branch_13`: a red signal → compliant.
  - `branch_14`: s halted inside the intersection → violated.
  - `branch_15`: s halted on the crosswalk → violated.

## Why I finished
The gate returned OK. No span needed a reading of my own, and no concept or node defect came up.
