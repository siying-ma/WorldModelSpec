# NRS_484B_477_1b — task result

## Final verdict
`WITNESS_FAIL`: `permit` expected compliant but got not_applicable. **The node is wrong.** This
session ends with a node defect. It does not finish on OK.

## Gate runs
1. `WITNESS_FAIL`: only `permit: expected compliant, got not_applicable`. All other 19 witnesses
   passed: forbid, idle, blind, both purpose controls, the planned branch_1–4, and the added
   branch_5–14 that exercise each exception limb and each side or bound of the width condition.
   The build, the static checks, the claims, anchoring and literals raised nothing. I made no
   change after this run, because the failure comes from the node and not from the files (see
   below). One gate run was used.

## The defect (span t7, with the planned `permit` scenario)
- The record's `applicability` puts the width condition in the applicability. It reads: "and the
  width left available beside s is less than the literal 10 feet … the condition holds where it is
  below 10 feet, fails where it is at least 10 feet". The `obligation` says nothing about the width.
  It is violated wherever s is at rest and no excepted halt holds.
- The planned `permit` scenario expects **compliant** for s "at rest 0.3 m from the left road edge
  and 4.0 m from the right one (more than 10 feet)". By the record's own applicability, the width
  left available is the larger side's room, which is 4.0 m ≥ 3.048 m. So the condition fails, the
  rule does not apply, and the verdict is **not_applicable**. No scene that matches the narrative
  can be applicable and compliant at once.
- Hard rule 2 says a condition span (t7 is `role: condition`) is carried as the node maps it. So I
  could not move the width test into the obligation to rescue the witness, and I could not change
  the permit geometry against its narrative.

**What the plan must change (one of):**
1. Keep t7 in the applicability and re-plan `permit` as a compliant scene inside the
   applicability. For example: as forbid (both sides under 10 ft), but s is not at rest, or an
   excepted halt holds. The current "≥ 10 ft" scene then becomes a `not_applicable` branch. The
   added branch_11 already shows its mirror.
2. Or read t7 as the manner of the prohibited halt ("stop … in such a manner … as to leave
   available less than 10 feet"). The record's `applicability` and `obligation` then move the width
   test into the obligation: violated where s is at rest, the width left is below 10 ft, and no
   excepted halt holds. Then `permit` (≥ 10 ft) is compliant as planned.

Either way, every other part of the rule as written passes the gate and can be kept.

## Choices the node left open
- **Width.** "Larger side's room < 10 ft" is written as both sides < 10 ft. A side is under 10 ft
  where some bound on it is: either a road edge on that side (sign of
  `prim_region_lateral_offset`) whose `st_region_geometry_distance` is under 10 ft, or a member of
  traffic other than s that is at rest, abreast (`rel_longitudinal_overlap` > 0), on that side
  (`rel_bearing` left/right atom), with lateral `rel_surface_gap` under 10 ft. This is the same as
  the record's min/max formulation.
- **Railway.** I read the railway signal/gate limb of exception (c) as a separate disjunct: an
  active device governing a travel region s occupies. It is not tied to the stopping-place concept,
  which follows the record's wording "governs a travel region s's footprint overlaps".
- **Queue gap.** It is the distance form of `rel_surface_gap`, with no component, and it is at
  most `p.queue_standstill_gap`.
- **Subject.** `ru_subject` on s is conjoined into the applicability (t2).
- **Purpose.** `purposes := [.standingOrParking]` is from the node's `purposes`. The skeleton had
  omitted it.
- I declared no narrowings.

## Why I finished
The planned `permit` witness contradicts the record's applicability. Under the hard rules, no
faithful rule can pass it. Spending more gate runs would not change that. The blueprint must be
repaired as described above.
