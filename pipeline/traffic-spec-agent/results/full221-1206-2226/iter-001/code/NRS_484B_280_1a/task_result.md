# NRS_484B_280_1a — task result

## Final verdict

`UNANCHORED_VARIABLE` (gate run 1 of 6). I stopped here because the node is wrong. The fault is
in its mapping of span h5 (the trigger), and the record has no anchoring relation that its words
carry.

## Gate runs

1. `UNANCHORED_VARIABLE`: "in the applicability, the quantified variable `p` shares no atom with a
   binder … tie it in that formula through `rel_occupies`, `st_region_geometry_distance`,
   `dev_governs` or a relation to a binder; a negated `same` ties nothing".
   I changed nothing after this run (see below).

## What was written

- Class of `s` (h2): `ru_aggregate s "DEF-NRS-484A-130::motor_vehicle"`.
- Applicability (h5), as the record states it ("Some road user p other than s, of the aggregate
  DEF-NRS-484A-165::pedestrian, is in the scene"):
  `existsUser p (¬ same p s ∧ ru_aggregate p "DEF-NRS-484A-165::pedestrian")`.
- Obligation (h3, h4): `forallUser p (pedestrian(p) → ¬ rel_contact s p ∧ (conflict(s,p) →
  at_rest(s) ∨ accel_long(s) ≤ −p.conflict_response_deceleration))`. Here
  `conflict = prim_closest_approach_within s p H ∧ prim_closest_approach_distance s p H <
  clearance`.
- Witnesses: forbid, permit, idle and blind were built from the narratives. I added `branch_1`, in
  which the car stands still and is compliant only through `drv_motion_at_rest`. The gate stopped
  at anchoring, so it never evaluated the witnesses.

## Why the node is wrong (span h5)

The record's applicability ranges over **every pedestrian in the scene**. It names no relation
between that pedestrian and the subject `s`. The gate requires a quantified road user in the
applicability to be tied to a binder by a relation in that same formula. A negated `same` does not
count as a tie.

The node claims only these relations between `s` and `p`: `rel.contact`,
`prim.closest_approach_within` and `prim.closest_approach_distance`. None of them can carry
"with a pedestrian" in the applicability:

- Conditioning on any of them (contact, or a predicted conflict) would narrow a trigger span. Hard
  rule 2 forbids narrowing a trigger or writing it with a different fact than the record states.
- Joining one with its negation as a tautological tie would only game the check. It would also
  make the applicability unknown wherever the relation is unobserved, which the record does not
  say.

So the trigger as recorded cannot be written so that it passes the anchoring rule.

## What the plan agent must change

Re-map h5 ("with a pedestrian") so that the applicability's pedestrian is tied to `s` by a claimed
relation the words support. One option is the pedestrian with whom a collision is foreseeable:
the conflict relation the operationalization already uses (`prim.closest_approach_within` /
`prim.closest_approach_distance` with the conflict parameters), or contact. Another is a
proximity or visibility relation (`rel.centre_distance`, `rel.visible`) with its parameter. The
applicability sentence and the h5 element must state this relation, as an observable reading
declared in the record's narrowings.

If the scope is "a pedestrian in conflict with the vehicle or in contact with it", the idle,
forbid, permit and blind narratives still fit as written.

## Choices the node left open

None was taken. No narrowing was declared.

## Why I finished

The gate returned `UNANCHORED_VARIABLE` on the applicability as the record states it. Under the
hard rules, the only fixes are to narrow the trigger span or to add a vacuous tie. Rule 3b says
that when the node supplies no usable anchoring relation, the node is wrong and must be reported,
so I ended the session.
