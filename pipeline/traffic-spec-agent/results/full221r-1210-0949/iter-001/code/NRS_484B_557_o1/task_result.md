# NRS_484B_557_o1 — task result

**Final verdict: OK** (gate run 1 of 6: `OK — 9 witnesses, 13 names, composes nothing`).

## Gate runs
1. `OK`. This was the first run. Nothing changed after it.

## How the rule is written
- **Class (e4):** `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- **Applicability (e1–e3):** there is a crossing `x` of kind `railroad` (`st_railway_crossing_kind`) that `s` enters (`drv_position_enters_region`). There is also a travel region `c` that `s` overlapped at the observation before the entry, that a stop sign governs (`existsDevice stop_sign d, dev_governs d c`), and that is recorded as entering no intersection (`forallRegion intersection i, ¬st_lane_enters c i`).
- **"At the observation before the entry":** the language has no previous-observation operator. `rises` is the only operator that reads the previous observation. At the entry, `rel_occupies s x` is true now and false before, so `rises (occ x ∨ χ)` equals χ at the previous observation. The applicability uses χ = `¬occ c`. The obligation uses χ = `occ c ∧ ¬search` for each carrier.
- **Obligation (e5):** it holds for every crossing `x` and every carrier `c` of the repeated selection (rule 3c). If `s` overlapped `c` before the entry, the search must succeed when read at the previous observation. The search is `since (¬approachStart ∧ ¬enters s x) haltInBand`, where:
  - `haltInBand` = at rest (`p.halt_speed_tolerance`) ∧ on `c` ∧ distance ≤ 50 ft ∧ distance ≥ 15 ft ∧ `prim_region_offset_along s x c > 0`;
  - `approachStart` = on `c` ∧ offset > 0 ∧ distance > 50 ft.

  The search therefore stops at the later of the last approach start and the previous entry, or at the start of the recording. Nothing else stops it.
- No narrowings were declared, and residues, operationalizations and abstractions are unchanged from the record.

## Witnesses
`forbid`, `permit`, `idle`, `blind` and `history_boundary` are as planned. In `forbid` the car rests 17 m from the crossing, outside the band, so masking the geometry in `blind` turns that rest into an unknown halt. I added these branches so that every leaf is exercised:
- `branch_2`: the governed lane enters an intersection, so the rule does not apply.
- `branch_3`: the car halts in the band, backs up beyond 50 ft (a new approach start), then enters without halting. Violated.
- `branch_4`: the car halts in the band, enters (compliant), backs out less than 50 ft and enters again. The second entry is violated because the previous entry ends the search.

`permit` splits the lane at the crossing. `forbid` runs it through. Between them the `occ x` operand of both `rises` edges is exercised.

## Choices the node left open
- How to read "the observation before the entry". I used the `rises` construction above, which is exact given the entry.
- The carrier quantifier is `travel_region` with no lane-before-roadway guard. The record states none, and no witness has a roadway under the lane.

## Why I finished
The gate returned OK on the first run. The doubts that remain are in `node_report.json`.
