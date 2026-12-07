# NRS_486_351_2 — task result

**Final verdict: OK** (12 witnesses, 7 names, composes nothing), after 2 of the 6 allowed gate runs.

## Gate runs
1. `WITNESS_FAIL`: the `blind` trace removed the extents from the scene and stated the occupancy explicitly. The adapter cannot produce that: an occupancy-observed track needs a defined footprint.
   Fix: `blind` now uses the same scenes as `forbid`, and only the manifest withholds `rel.longitudinal_overlap`, `kin.extent` and `rel.surface_gap`.
2. `OK`.

## How the rule is written
- **Class of `s` (S3):** `ru_aggregate` with the motorcycle, moped or trimobile aggregate id.
- **Applicability (S2):** `ru_subject s`.
- **Obligation (S4):** there is no road user `b` with `not (same s b)` and `ru_aggregate b DEF-NRS-484A-320::vehicle` for which (A) or (B) holds.
  - **(A):** there is a lane `l` that both `s` and `b` occupy (`rel_occupies`), `drv_interaction_abreast s b` holds (heading tolerance and in-lane lateral gap parameters), and the exception does not hold.
  - **(B):** `drv_interaction_passes_from_behind s b`, together with `since (∃ lane m. occupies s m ∧ occupies b m) (drv_interaction_wholly_behind s b)`.
- **Exception (S5–S7, meets_duty):** it sits inside (A) only. It needs three things:
  - `s` and `b` are each of the motorcycle or the moped aggregate.
  - `fact.consent_to_travel_abreast` is declared for `[s, b]` and for `[b, s]`.
  - The rank in `l` is at most two.

## Choices the node left open
- **The S7 count.** The record says: the count of road users `v` other than `s` that overlap `l` and that `s` is abreast of, plus one for `s`, is at most two. I wrote it as "that count is below the literal two" (`.lt`, the literal `Q.ofInt 2` in unit count). This is the same arithmetic, and it avoids adding a literal "one" that the text does not state. The count's dummy term is a zero count literal.
- **Variable names:** `b` for the other vehicle, `l` for the lane in (A), `m` for the lane in (B), `v` for members of the rank. Each one is distinct.
- **No narrowings declared:** every span is written as the record maps it.

## Witnesses added beyond the plan
- `branch_7` (violated): `s` is a motorcycle and `b` is a car, abreast in one lane with consent from both. It exercises the class leaves for `b` in the exception.
- `branch_8` (compliant): two motorcycles ride abreast with consent from both. A third motorcycle is abreast of `s` but wholly in the adjacent lane, and a fourth is in the same lane well ahead. It exercises the `rel_occupies v l` and `abreast s v` leaves inside the count.
- `branch_5` and `branch_6` set `window` to their whole trace, because the rule looks back through `since`.

## Why I finished
The gate returned `OK`, and nothing about the node's reading is left in doubt. Each span is carried as the record maps it, and the count form is an exact rewrite of the record's "plus one, at most two". I wrote no `node_report.json` or `dependency_defect.json`.
