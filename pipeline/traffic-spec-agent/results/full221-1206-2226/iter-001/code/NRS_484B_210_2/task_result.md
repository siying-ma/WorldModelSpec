# NRS_484B_210_2 — task result

**Final verdict: OK** (10 witnesses, 6 names, composes nothing).

## Gate runs
1. Skeletons unchanged → `UNUSED_CLAIM` (not counted: files identical to the harness skeletons).
2. Rule and witnesses written → `OK`. Nothing changed after it.

(One stray shell command, not the gate, was refused by the hook before run 1; it ran nothing.)

## The rule
- Class of `s` (u1): `ru_aggregate(s, DEF-NRS-484A-320::vehicle)`.
- Applicability (u2): `∃ v. ¬same(s,v) ∧ ru_aggregate(v, vehicle) ∧ ¬drv_motion_at_rest(v; p.halt_speed_tolerance)
  ∧ drv_interaction_passes_alongside(s, v; p.following_heading_tolerance, p.halt_speed_tolerance)
  ∧ rel_bearing(s, v, "left")`.
- Obligation (u3): `∀ w. ¬same(s,w) → ¬(prim_closest_approach_within(s,w; p.conflict_horizon)
  ∧ prim_closest_approach_distance(s,w; p.conflict_horizon) < p.conflict_clearance)`.

## Choices the node left open
- "v to s's left (lateral component positive)" is written with the Boolean `rel_bearing` atom and the
  side `"left"`, which Core defines as the lateral component of the bearing being > 0: exactly the
  record's wording.
- `¬same(s, v)` in the applicability only stops `s` from being its own candidate, so `idle` is decided
  false rather than relying on degenerate self-relations. No narrowing was added.

## Witnesses
forbid (violated), permit (compliant), idle (not applicable), blind (unknown; overlap and extent
masked), plus branch_1 (other vehicle at rest → n/a), branch_2 (other vehicle on the right → n/a),
branch_3 (passed road user a bicycle → n/a), branch_4 (subject a bicycle → n/a), branch_5 (subject
slower → n/a), branch_6 (already ahead and drawing away, no approach within the horizon → compliant).

## Why I finished
The gate returned `OK`, and no doubt about the node's mapping is left open.
