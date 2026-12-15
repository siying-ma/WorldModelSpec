# NRS_484B_607_1c — task result

## Final verdict

**VACUOUS** (2 gate runs used out of 6). The node is wrong at span **s11**. Everything else the gate checked passes: the build, the static checks, anchoring, declarations, claims and all 14 witnesses.

## Gate runs

1. **BUILD_FAIL**: in the witness file, the multi-line `{ … with … }` record updates were missing field separators. I fixed this by putting the fields on one line, separated by commas.
2. **VACUOUS**:
   - applicability leaf 12: `atom ru_official_vehicle [e]`
   - applicability leaf 13: `atom ru_official_vehicle_kind [e, "utility"]`

   No other leaf was reported, so every other leaf is moved by some witness.

## Why the node is wrong (span s11)

The record maps s11, "(e) A public utility vehicle which is stopped or moving at a speed slower than the normal flow of traffic and is making use of flashing amber warning lights", to `ru.official_vehicle` of kind `utility`. The remaining conditions (at rest or slower than the flow, amber flashing lamp) are the same as s12's.

s12, "(h) Any vehicle …", is mapped to `ru.aggregate=DEF-NRS-484A-320::vehicle`, and the run's reading lists `ru.official_vehicle` as an **included** class of that aggregate. So a road user is never an official vehicle without also being in the vehicle aggregate (`ru_official_vehicle` and `ru_aggregate` read the same `classes` list).

As a result, whenever the (e) disjunct holds, the (h) disjunct holds too. No scene, consistent or not, lets `ru_official_vehicle` or `ru_official_vehicle_kind = utility` change a verdict. The leaves are vacuous by construction, not for lack of a witness. I added witness `branch_10` (a utility vehicle slower than the flow, expected violated); it passes, but the leaves stay vacuous because (h) also covers it.

The statute's (e) is itself a special case of its (h) as the blueprint maps them. Per the procedure, I did not delete the claimed atoms.

**What the plan agent must change:** s11 cannot carry atoms of its own while s12 is read through an aggregate that includes official vehicles. Either:
- record s11 as covered by s12 (for example as a residue or no-effect span with that justification) and drop its `ru.official_vehicle` claim; or
- re-map s11/s12 so that each disjunct has a distinct observable reading.

## Choices the node left open (all within the record's words)

- `rel_same_direction(e, o)` and `rel_surface_gap(e, o)` (the distance read) define "the traffic e is compared with". The subject s counts as a member of that flow where it qualifies, because the record excludes only e. The median is `Term.aggregate .median` over the same membership formula, with a separate variable.
- (e) and (h) are written as one disjunct: `(official ∧ kind utility ∨ vehicle) ∧ (at rest ∨ slower) ∧ amber flashing`.
- In the obligation, the stopping distance's divisor is `d + d` (no literal 2 is available), where d is `Term.cond ice p.ice (Term.cond wet p.wet p.dry)`.
- In the obligation, the gap is the distance read of `rel_surface_gap(s, u)`, and u ranges over every road user other than s in s's path ahead.
- I declared no narrowings.

## Witnesses

Every trace is a single observation on a two-lane eastbound highway; the rule has no lookback.
- **Planned:** forbid, permit, idle, blind, branch_1 (wet road), branch_2 (police officer directing traffic).
- **Added:**
  - branch_3: icy road, violated.
  - branch_4: authorized emergency vehicle with only a red flashing lamp facing front, violated.
  - branch_5: tow car with only a blue steady lamp, violated.
  - branch_6: truck slower than the flow with an amber flashing lamp, violated.
  - branch_7: stalled car with no lamps, violated.
  - branch_8: tow car at rest with no lamps, not applicable.
  - branch_9: s creeping within the halt tolerance close behind a queued car, compliant.
  - branch_10: utility vehicle slower than the flow, violated.

## Why I finished

The gate's only remaining objection is a VACUOUS leaf pair that no witness can exercise: the record's s11 mapping is subsumed by its s12 mapping under the run's aggregate reading. That is a defect in the node, not in the code, so I ended the session to report it rather than spend more gate runs.
