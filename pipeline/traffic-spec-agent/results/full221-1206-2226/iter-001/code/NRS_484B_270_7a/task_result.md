# NRS_484B_270_7a — task result

## Final verdict

`UNANCHORED_VARIABLE` (applicability). The node is wrong on span **f5** (trigger); session ended
without repairing it in Lean.

## Gate runs

1. (uncounted, skeleton unchanged) `UNUSED_CLAIM`: the baseline; every claim unused.
2. `UNANCHORED_VARIABLE`: "in the applicability, the quantified variable `v` shares no atom with a
   binder … a negated `same` ties nothing". After this run nothing changed (see below).

## What was written

- Class of `s` (f2): `ru_aggregate s` for DEF-NRS-484A-025::bicycle ∨ DEF-NRS-484B-017::electric_bicycle
  ∨ DEF-NRS-484B-018::electric_scooter.
- Applicability (f5), as the record states it: `∃ v. ¬ same v s ∧ ru_aggregate v DEF-NRS-484A-130::motor_vehicle`.
- Obligation (f3+f4): `∀ v. (¬ same v s ∧ MV v) → ¬(¬ drv_motion_at_rest s (p.halt_speed_tolerance)
  ∧ prim_closest_approach_within s v (p.conflict_horizon) ∧ prim_closest_approach_distance s v
  (p.conflict_horizon) < p.conflict_clearance ∧ kin_accel_longitudinal v ≤ −p.conflict_response_deceleration)`.
- Witnesses: forbid, permit, idle, blind and branch_1..6 (e-bike and e-scooter subjects, rider at
  rest, approach beyond the horizon, car not braking, approach above the clearance) — built but not
  yet judged by the gate, since it stopped at the anchoring check.
- No narrowings of my own.

## Why the node is wrong

The record's applicability is "Some road user v other than s, of the aggregate
DEF-NRS-484A-130::motor_vehicle, is in the scene", and f5 maps only to
`ru.aggregate=DEF-NRS-484A-130::motor_vehicle`. Written as mapped, `v` is tied to the subject only
by a negated `same`, which the gate does not accept as an anchor (rule 3b). So the applicability
asks whether *any* motor vehicle is anywhere in the scene, and the gate refuses that.

The only claimed relations between `s` and `v` are the f3 operationalization's primitives
(`prim.closest_approach_within`, `prim.closest_approach_distance`). Putting one of them into the
applicability would add a condition (an approach within the horizon) to a trigger span. That makes
the trigger narrower than the record maps it, which rule 2 forbids, and it would change verdicts:
compliant → not_applicable wherever there is no approach. A tautological tie such as
`within ∨ ¬within` would hide the problem rather than fix it, so I didn't use one.

## What the plan agent must change

Do one of these:
- State the trigger's relation to the subject in f5. For example, a motor vehicle whose centre
  approaches the rider's within `p.conflict_horizon` (`prim.closest_approach_within`, with that
  operationalization claimed on f5 too), or another anchoring relation the ontology offers
  (e.g. `rel.centre_distance` / `rel.surface_gap` to the rider within some distance parameter).
  The applicability text must then say so.
- Or restructure the rule so that the existence of the motor vehicle is not a separate, unanchored
  applicability.

## Choices the node left open

None taken. The f2 agency reading and the f3 surrogate reading are the record's own.

## Why I finished

The gate's anchoring refusal can only be cleared by writing the trigger span f5 otherwise than the
record maps it. That is a blueprint defect, so I'm reporting it instead of rewriting the trigger in Lean.
