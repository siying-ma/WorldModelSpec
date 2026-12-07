# NRS_484B_307_4a_o2 — task result

**Final verdict: OK** (gate run 2 of 6): "11 witnesses, 14 names, composes nothing; reported, not
judged: 5 witness(es) not decided with the run's library as the rule-set members".

## Gate runs
1. **WITNESS_FAIL**: `blind: unknown for [absent_atom:st_lane_enters], not for an atom the manifest masks`.
   The cause: the selection quantifies c over `travel_region`, and the intersection x is a travel
   region too. For c := x, `st_lane_enters x x` is unknown because an intersection carries no
   carrier record, and the lint forbids giving it one. In the unmasked witnesses `dev_governs g x`
   (false) decides that combination. With `dev.governs` masked, nothing decides it while s overlaps
   x, so the reason leaks.
   Fix (witness only): `blind` now puts s on its approach c (not yet in x) at 5 m/s, in conflict
   with a lawful pedestrian in a crosswalk kS that marks c's entrance (added to the map of every
   witness). There, `faces` (with c := x) is decidedly false, and only `dev.governs` stays unknown.
2. **OK**. After this run I changed only comments in the witness header, to describe the geometry.

## How the rule is written
- Class of s: `ru_aggregate` traffic ∧ `ru_aggregate` vehicle.
- Applicability: ∃ intersection x, ∃ travel_region c, ∃ traffic_signal g, with:
  - `st_lane_enters c x` ∧ `dev_governs g c`;
  - g shows green_arrow(left|right|u_turn) and none of circular_green/yellow/red;
  - `since (rel_occupies s x) (rel_occupies s c)`. Core's `since` is ψ ∨ (φ ∧ since′), so it covers
    both limbs of "overlaps c, or overlaps x continuously since overlapping c" in one operator,
    with no extra disjunct.
- Obligation: the same x, c, g selection is re-bound in full (rule 3c). Then, for every such
  selection, both of these hold:
  - for every pedestrian p ≠ s in a crosswalk k with `st_entrance_of k c2` and `st_lane_enters c2 x`
    for some travel_region c2, that is `lawful (purpose deviceInstruction)` and in conflict with s
    (pedestrian horizon/clearance): s yields;
  - for every traffic road user o ≠ s overlapping x, lawful and in conflict (general
    horizon/clearance): s yields.
- Conflict: `prim_closest_approach_within` ∧ `prim_closest_approach_distance` < clearance, both
  with the same horizon.
- Yield: `drv_motion_at_rest s` (p.halt_speed_tolerance) ∨ `kin_accel_longitudinal s` ≤ −p.conflict_response_deceleration.
- `purposes := [.deviceInstruction]`, as the node declares. No narrowing was needed.

## Witnesses
- The 9 planned witnesses, plus two of my own:
  - `branch_4` (compliant): other traffic o entering x from its approach under circular_red, so
    o is not lawful. This exercises the `lawful o` leaf.
  - `branch_5` (not_applicable): green_arrow(left) shown with circular_red, so the arrow is not
    "alone".
- The set members are two small rules of purpose deviceInstruction, written in the witness file:
  - a pedestrian in a crosswalk complies unless the head directing it shows dont_walk_steady;
  - a motor vehicle that entered x from a carrier whose head shows circular_red is violated.

## Choices the node left open
- None that change what the rule states. In the witnesses, s heads north and does not actually
  turn. The rule reads no heading, so the turn is not modelled.

## Doubts (also in node_report.json)
- `blind` departs from its narrative ("as in forbid"): s has not yet entered x, and p is in the
  crosswalk at s's own approach. The reason is a Core reading, not a defect of the node.
  `st_lane_enters` on an intersection region is unknown, so whenever governance is unknown and s
  is in x, that reason is added.
- The gate reports 5 witnesses "not decided with the run's library as the rule-set members". The
  `lawful` verdicts depend on which device-instruction rules the run's library holds.

## Why I finished
The gate returned OK on run 2. The rule states the node's applicability and obligation as
recorded, with no narrowing of my own.
