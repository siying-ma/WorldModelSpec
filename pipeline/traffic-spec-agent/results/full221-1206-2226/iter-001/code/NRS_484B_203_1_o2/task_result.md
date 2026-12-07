# NRS_484B_203_1_o2: task result

## Final verdict

**UNUSED_CLAIM** (`prim_region_lateral_offset`) on the files as left. This is a node defect: the
operationalization of s9 claims `prim.region_lateral_offset`, but the record's obligation reaches it
only through the claimed concept `drv.position.lateral_intrusion`. The rule cannot use it without
reimplementing that concept, which hard rules 5 and 6 forbid.

## Gate runs

1. **Skeleton (not counted): UNUSED_CLAIM.** Every claim was unused, as expected for the
   untouched skeleton.
2. **Rule and 11 witnesses written: UNUSED_CLAIM `prim_region_lateral_offset`.** Every other claim,
   `kin_extent` included, counted as used through the concept call.
3. **Diagnostic only: OK ("11 witnesses, 9 names, composes nothing").** For this run I added a
   tautological conjunct `prim_region_lateral_offset(s,l) ≤ prim_region_lateral_offset(s,l)`
   beside the intrusion bound. Its only purpose was to find out whether anything other than the
   claim blocks the node. Nothing else does: the build, the checks, anchoring, adequacy and every
   witness pass. **I then removed the conjunct.** It states nothing the record states and exists
   only to satisfy the claim check, so keeping it would be a workaround, not a rule.

## The rule as written (left in the file)

- **Class (s2, s7):** `ru_aggregate(s, "DEF-NRS-484A-320::vehicle")`.
- **Applicability (s3, s6):**
  - s is not at rest (`drv_motion_at_rest` with `p.halt_speed_tolerance`, negated);
  - some lane `l0` that s occupies (`rel_occupies`) has `st_lane_adjacency_count(l0) ≤ 1`, the
    literal "one", written as `.lit (Units.ratio 1 1) .count`;
  - some road user `o` is not s, is a vehicle, is not at rest, and satisfies
    `drv_interaction_passes_oncoming(s, o)` with `p.oncoming_heading_tolerance`.
- **Obligation (s8, s9):** for every `o` selected as in the applicability (the selection is
  restated in full), and every lane `l` that meets all three conditions:
  - `o` occupies it;
  - s moves against it (`drv_motion_moves_against_carrier(s, l)` with `p.halt_speed_tolerance`
    and `p.oncoming_heading_tolerance`);
  - its count is at most 1;

  `drv_position_lateral_intrusion(s, l) ≤ p.half_road_encroachment_tolerance`.
- **Choices:** none beyond the record. There are no narrowings of my own.

## Witnesses

The road is two lanes, 4 m each, with y = 0 as the centre. Each car is 4.5 m × 1.8 m, moving at
10 m/s, sampled 100 ms apart and abreast at all three instants.

| Witness | Scene | Expected |
|---|---|---|
| forbid | Subject at y = −0.1 m, reaching 0.8 m into the other lane | violated |
| permit | Subject at y = −2 m, reaching −1.1 m | compliant |
| idle | Four-lane road, every lane of count 2 | not applicable |
| blind | The forbid trace with `kin.extent` and `rel.longitudinal_overlap` masked | unknown |
| branch_1 | No other road user | not applicable |
| branch_2 | Subject at rest | not applicable |
| branch_3 | Oncoming car parked | not applicable |
| branch_4 | The other road user is a pedestrian | not applicable |
| branch_5 | Oncoming car not abreast | not applicable |
| branch_6 | Oncoming car straddles the centre; subject keeps right | compliant |
| branch_7 | Subject on a paved shoulder, on no lane | not applicable |

## What the plan must change (span s9)

The operationalization `"as nearly as possible"` lists as its concepts:

- `drv.position.lateral_intrusion`
- `kin.extent`
- `prim.region_lateral_offset`

The last two are the internals of `drv.position.lateral_intrusion`. The gate counts `kin.extent`
as used through the concept's reads, but not `prim.region_lateral_offset`. The obligation the
record states uses only the concept, and the rule has no faithful way to name the primitive
itself.

**Fix:** drop `prim.region_lateral_offset` from the s9 operationalization's `concepts`. Either
keep `kin.extent` (it passes) or drop it as well, leaving `drv.position.lateral_intrusion`. With
that change the rule in the file should pass the gate as it stands (run 3 showed everything else
passes).

## Why I finished

The UNUSED_CLAIM verdict persisted after the rule was written against the node. Hard rule 3 makes
me use every claimed name, while rules 5 and 6 forbid reimplementing a claimed concept from its
atoms or primitives. The only way to reach OK was a tautological conjunct, which works around the
gate instead of stating the law. So the node and the blueprint disagree, and the s9
operationalization needs the fix above.
