# NRS_484B_450_1i — task result

**Final verdict: OK** (17 witnesses, 27 names, composes nothing; the gate notes that 1 witness was "reported, not judged" because it isn't decided when the run's library stands in as the rule-set members).

## Gate runs
0. Two accidental runs on the untouched skeletons. Both returned DECLARATION_MISMATCH (purposes, `requiredBy`), and the harness did not count either against the budget.
1. **WITNESS_FAIL**: in `blind` the track had `boundary := none`, and the adapter cannot produce that when occupancy is observed. I restored the boundary, so `blind` now uses forbid's scenes, and the manifest mask on `st.region_geometry` alone makes the distance unknown.
2. **VACUOUS**: the halt-place formula was copied once for the stop sign and once for the signal, and the gate counts leaves per copy. The crosswalk, stop-line and intersection-distance leaves of one copy were never exercised. I rewrote it to state the place once, with the stop sign and the red signal as two alternatives governing the same carrier `c`. The meaning is unchanged.
3. **OK**.
4. **OK**, re-run after a comment-only edit to the header.

## Choices the node left open
- `ru.subject` is in the applicability (`ru_subject s`), so the binder class holds only the class element the record lists.
- `rel.surface_gap` is read as the distance (two-argument form), as the record's "gap between their bodies" says.
- "red_arrow" is written as its four direction spellings (left, right, straight, u_turn). Together they cover every red arrow.
- No narrowings declared.
- `requiredBy` needs set members in every witness, otherwise it is unknown. Each witness carries one small rule, `WITNESS_flagger_halt`, which requires a halt where a railroad flagger directs stop over the lane. `branch_7` uses it: the flagger is not a police officer, so it isolates the s6 leaf.

## Witnesses added beyond the plan
- branch_3: gate down with lights dark (the gate leaf)
- branch_4: queue ahead
- branch_5: cross-traffic conflict
- branch_6: police officer
- branch_7: railroad flagger, through `requiredBy`
- branch_8: stop sign with a stop line
- branch_9: red signal with a crosswalk
- branch_10: stop sign, intersection only
- branch_11: s standing on a streetcar track with the railroad lights flashing (the railroad-kind leaf of "off the railroad track")

## Doubts (also in node_report.json)
- s8: the `st.lane_enters` contract asks for a lane-first guard on approach carriers. It isn't written, because the node claims no `st.lane` atom.

## Why I finished
The gate returned OK, with budget to spare.
