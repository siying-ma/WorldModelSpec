# LVMC_11_28_060_o4 — task result

**Final verdict: OK** (8 witnesses, 4 names, composes nothing)

## Gate runs
1. `OK` on the first run. Nothing changed after it.

## The rule
- Class of `s`: `ru_aggregate s "DEF-NRS-484A-020::authorized_emergency_vehicle"` (s8, s14).
- Applicability: `fact.emergency_call_response (s) ∨ fact.pursuit_of_violator (s)` (s11, s12).
- Obligation: `(∃ u, u ≠ s ∧ (pedestrian(u) ∨ vehicle(u)) ∧ prim_closest_approach_within(s,u,horizon) ∧ prim_closest_approach_distance(s,u,horizon) < clearance) → sig_siren(s)`.
  (s15–s18, using the operationalization of s16.) The variable `u` is tied to `s` by the closest-approach primitives.

## Choices the node left open
None of substance. The record's obligation says outright that the duty is an implication from the existence of such a road user, which makes the scene with no road user (branch_1) compliant. No narrowings were declared. The record's own narrowings (the s14 observable reading, the s9 abstraction, and s16) are not repeated.

## Witnesses
These are the planned forbid, permit, idle, blind, branch_1 and branch_2. I also added:
- branch_3: the car is 10 m to the side, so the closest approach is beyond the clearance. No siren sounds and the verdict is compliant. This exercises the distance bound.
- branch_4: the car ahead pulls away faster, so the two do not approach. No siren sounds and the verdict is compliant. This exercises `closest_approach_within`.

## Why I finished
The gate returned OK on the first run, and I found no doubt about the node's mapping.
