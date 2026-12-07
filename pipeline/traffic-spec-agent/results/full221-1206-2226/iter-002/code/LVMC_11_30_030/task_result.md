# LVMC_11_30_030 — task result

## Final verdict

`WITNESS_FAIL` (blind). **The node is wrong**: its planned `blind` scenario cannot be satisfied
by any rule that writes span a1 the way the node maps it (see below).

## Gate runs (3 of 6 used)

1. `WITNESS_FAIL`: blind: "its trace is not one the adapter can produce … track 1 is in
   occupancy_observed but lacks a position". I had masked the trace myself with
   `Build.masked`. **Change:** `blindTrace := forbidTrace`, so the gate applies the manifest's
   masking.
2. `WITNESS_FAIL`: blind: "unknown for [absent_atom:st_region_geometry_distance], not for an atom
   the manifest masks; the manifest masks kin.position, rel.longitudinal_overlap, rel.bearing".
   **Change:** I reordered the conjuncts of the selection of `w`, putting the crosswalk part
   before the approach from the rear, to check whether reason reporting depended on operand
   order.
3. `WITNESS_FAIL`: same message. The reported reason does not depend on order.

No other witness was reported failing.

## The rule as written

- Class of `s`: `ru_aggregate(s, DEF-NRS-484A-320::vehicle)`.
- `selection w`: w ≠ s, `ru_aggregate(w, vehicle)`, `drv_motion_at_rest(w; p.halt_speed_tolerance)`,
  ∃ crosswalk c with `st_region_geometry_distance(w, c) ≤ p.stop_point_tolerance` and ∃ p ≠ s, w,
  `ru_aggregate(p, pedestrian)`, `rel_occupies(p, c)`; `rel_same_direction(s, w; p.following_heading_tolerance)`;
  `since tt (drv_interaction_wholly_behind(s, w))`.
- Applicability: `∃ w. selection w`. Obligation: `∀ w. selection w → ¬ drv_interaction_passes_from_behind(s, w; p.following_heading_tolerance)`.
- No narrowings of my own: the record fixes every choice.
- Witnesses: forbid, permit, idle, blind, branch_1, branch_2 as planned. I added branch_3 (w
  moving), branch_4 (w at rest 12.5 m short of the crosswalk), branch_5 (s never wholly behind w),
  branch_6 (the stopped road user is a bicycle) and branch_7 (a bicyclist, not a pedestrian, on
  the crosswalk). All of these are `not_applicable` and exercise one leaf each.

## Why the node is wrong (span a1 / the `blind` scenario)

The `blind` scenario masks `kin.position` (with `rel.bearing` and `rel.longitudinal_overlap`) so
that Core cannot compute the bearing and overlap from positions. The node maps a1's "at a
crosswalk" to `st.region_geometry`: the ground distance from w's body to the crosswalk is at most
p.stop_point_tolerance. That distance (`st_region_geometry_distance`) reads `kin_position` first,
so once positions are masked it is unknown at every observation, for every candidate w.

It is a conjunct of the applicability that must hold for the rule to apply. The only way to remove
its unknown is a false sibling conjunct, and that makes the verdict `not_applicable`, not `unknown`.
So in `blind` the verdict's unknown always carries `absent_atom:st_region_geometry_distance`, an
atom the manifest does not mask, and the gate rejects it. No witness geometry and no legitimate
form of the rule avoids this.

**What the plan must change** (one of):
- add `st.region_geometry` to the `blind` scenario's `masked` list, since masking the positions
  necessarily leaves the ground distance unobserved too; or
- keep positions observed and mask only what the narrative needs to be undecidable (`rel.bearing`,
  `rel.longitudinal_overlap`), if the gate's manifest masking of those atoms already stops Core
  computing them from positions; or
- re-plan `blind` around a masked atom that alone decides, e.g. masking `kin.heading` or `kin.speed`.

## Why I finished

The only failure left is the planned `blind` witness, and it fails because of the node's own mask
set together with its a1 mapping, not because of the rule or the scenes. Per the procedure, a node
whose blueprint cannot be met is reported, not worked around. The rule and witness files are left
complete. The gate reported no failure other than `blind`, but it has not judged them past that
witness.
