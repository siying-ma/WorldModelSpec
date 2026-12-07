# NRS_484B_283_1d1 — task result

**Final verdict: OK** (28 witnesses; composes NRS_484B_287_1b; no_effect entries 1–9 checked on their paired witnesses).

## Gate runs
1. Skeleton, unchanged → `CHECK_FAIL` (no formula read the 287_1b exception). Not counted: the files were the untouched skeletons.
2. Rule and witnesses written → `WITNESS_FAIL`: in `no_effect_4_broken`, `NRS_484B_287_1e` was violated at no observation where it applies. I had followed the narrative (p diagonal on no crosswalk), but 287_1e's record only applies where p overlaps a marked crosswalk. I rebuilt the witness (see the doubt below).
3. → `OK`.

## The rule
- Classes: `ru_aggregate(s, DEF-NRS-484A-320::vehicle)` and `ru_aggregate(p, DEF-NRS-484A-165::pedestrian)`.
- Applicability (s4, s7, s8): there is a crosswalk `c` (existsRegion of kind crosswalk) with `rel_occupies(p, c)`, and a pedestrian signal head `h` (existsDevice of kind pedestrian_signal) with `dev_governs_crossing(h, c)` and `dev_pedestrian_signal_state(h, walk)`. This is conjoined with the exception (s2) `.not (.ruleCase "NRS_484B_287_1b" "conflict_with_vehicle_on_highway" [("s","p")])`.
- Obligation (s9): `drv_motion_at_rest(s; p.halt_speed_tolerance)`, or `¬prim_closest_approach_within(s, p; horizon)`, or `prim_closest_approach_distance(s, p; horizon) ≥ clearance`.
- No narrowings of my own. The record's narrowings cover the s9 reading and the s10 agency reading.

## Choices left open
- Anchoring: `c` is anchored to p by `rel_occupies`; `h` is tied to `c` by `dev_governs_crossing`.
- Witness geometry: s goes straight east toward the crosswalk rather than turning right ("turns right" in the narrative). The closest-approach reading doesn't depend on the turn.
- Branch witnesses added for leaves the planned scenes don't reach:
  - `branch_2`: no approach within the horizon.
  - `branch_3`: approach within the horizon but at about 4.9 m, which is at least the clearance.
  - `branch_4`: the walk head directs a different crosswalk.
  - `branch_5`: s is a bicycle.
  - `branch_6`: p is an electric scooter.
- `no_effect_8_*` are padded with 10 s before the trace so that 350_1a's look-back window has elapsed.
- `blind`: the head's `governsCrossing` is `none` and `dev.governs_crossing` is masked.

## Doubt (also in node_report.json)
`no_effect_4_broken`: the narrative ("under walk, p walks a diagonal path outside the diagonal crosswalk, on no crosswalk") can't be built so that NRS_484B_287_1e is violated, which the gate requires. By its record, 287_1e applies only where p overlaps a marked crosswalk and is violated only where p enters it while a head directing it doesn't show walk (or green).

The witness I built has p enter the diagonal marked crosswalk while its head shows `dont_walk_steady`; another head shows walk for a crosswalk p never touches. In that trace 287_1e is violated and this node is not applicable, because no walk head directs the crosswalk p is on. The expected verdict is as planned, but the scene differs from the narrative and from the no_effect entry's "why". The plan should restate that narrative.

## Why I finished
The gate returned OK. The one open doubt is recorded in `node_report.json`.
