# NRS_484B_267_2c — task result

**Final verdict: OK** (`10 witnesses, 19 names, composes nothing`)

## Gate runs
0. Baseline on the untouched skeletons (not counted): `UNUSED_CLAIM` for every claimed name, as expected.
1. After writing the rule and the witnesses: **OK**. After that I edited only the rule's header comment.

## How the rule is written
- Class of s: `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- Applicability: there is some road user e that is not s, and that:
  - is `authorized_emergency_vehicle` (aggregate) or `ru_official_vehicle` with kind `regulatory_agency`;
  - has a lit red, flashing, front-facing warning lamp;
  - is moving (not `drv_motion_at_rest`) or preparing to move (visible from s, plus a hand signal other than `no_signal` or a left/right turn indicator);
  - is being approached by s: `prim_closest_approach_within` within the horizon, and `prim_closest_approach_distance` below the clearance.
- t8 exception (`lifts_duty`): negated in the applicability. It reads: some `human_direction` device with role `police_officer`, giving any indication, governs a `travel_region` that s occupies.
- Obligation: for every e meeting the same selection and lying in s's path ahead (`drv_interaction_in_path_ahead`), s must be at rest, or meet speed² ≤ (decel+decel)·(gap − speed·reaction time). The gap is `rel_surface_gap` read as a distance.

## Choices the node left open
- "giving any indication": written as a disjunction over every `HumanIndication` spelling (stop, proceed, slow, turn(left/right/straight/u_turn)). If the indication is unobserved, the exception is unknown rather than taken as true or false.
- "2 times the deceleration" is written as `decel + decel`, so no bare literal enters the formula.
- `rel_surface_gap` is read as the distance between the bodies, with no component, following "the gap between the bodies".
- I declared no narrowings.

## Witnesses
The planned forbid, permit, idle, blind and branch_1 witnesses, plus extra ones so that every leaf is exercised:
- branch_2: official vehicle of a regulatory agency → violated.
- branch_3: e at rest giving a hand signal → violated.
- branch_4: e at rest with its turn indicator on → violated.
- branch_5: a police officer directs traffic in s's lane → not applicable.
- branch_6: s creeping at the halt tolerance, 0.1 m from a reversing fire engine. The stopping-distance bound fails but s counts as at rest → compliant.

## Why I finished
The gate returned OK on the first counted run, and I have no open doubts about the node's mapping.
