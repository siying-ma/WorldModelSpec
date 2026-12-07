# NRS_484B_769 — result

**Final verdict: OK** (6 witnesses, composes nothing).

## Gate runs
1. `WITNESS_FAIL`: I ran the gate after writing the rule but before writing any witness scenes (my mistake), so every scene was empty and named a track that wasn't in it. Next I wrote the witnesses: a roadway (x 0–100, y 0–10) with a sidewalk beside it (y 10–14), and the subject riding east with its turn indicator and hand signal set. The `blind` witness masks `sig.hand_signal`.
2. `VACUOUS`: the three `ru_aggregate` leaves inside the b5 exception (`hand right ∧ aggregates`) never moved a verdict, because the binder class already requires them wherever the rule applies. Next I wrote the exception as `sig_hand_signal s right` alone. b5's words "the bicycle, electric bicycle or electric scooter" (the operator's own device) are now carried by the binder class.
3. `OK`.

## Rule as written
- Class (b1): `ru_aggregate s DEF-NRS-484A-025::bicycle ∨ … ::electric_bicycle ∨ … ::electric_scooter`.
- Applicability (b2): `existsRegion roadway r (rel_occupies s r)`.
- Obligation (b3 + b4, with b5 as meets_duty): `((ti left → hs left) ∧ (ti right → hs right)) ∨ hs right`.

## Choices the node left open
- `st.roadway` is carried as the region quantifier's kind (`.lit "roadway"`). The gate accepted this as using the claim.
- The aggregate atoms of b5 are carried by the binder class, not restated in the exception (see run 2).
- No narrowings were declared. The posture reading is the record's own narrowing.

## Doubt (also in node_report.json)
Under the record's posture reading, the b5 exception ("a hand signal of meaning right meets the duty") overlaps the duty's right-turn branch. As a meets_duty disjunct, it also makes the rule compliant when the indicator shows left and the rider signals right. The record's obligation text says exactly this ("whichever posture gives it"), but a reviewer should confirm the exception was not meant to apply only when a right turn is signalled.

## Why I finished
The gate returned OK on the rule as the node maps it.
