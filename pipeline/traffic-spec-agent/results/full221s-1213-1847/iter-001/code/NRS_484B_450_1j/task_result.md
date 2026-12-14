# NRS_484B_450_1j — task result

**Final verdict: OK** (21 witnesses; "7 witness(es) not decided with the run's library as the
rule-set members" reported, not judged).

## Gate runs
1. `DECLARATION_MISMATCH` on the untouched skeletons (not counted): purposes and the `requiredBy`
   operator missing. Wrote the rule and 19 witnesses.
2. `CHECK_FAIL`: (a) units — "one sign" was written as `offset_c · offset_e > 0 m`, so m² was
   compared with m; the zero became `0 m · 0 m`. (b) `st_lane_enters` on a carrier ranged over
   `travel_region` with no lane-first guard. I added the guard Core's contract prescribes
   (`st_lane c ∨ ¬∃ lane l. rel_occupies s l ∧ st_lane_enters l x`) and witness `branch_14`
   (a roadway approach segment, no lane).
3. `VACUOUS`: the guard's inner leaves (`rel_occupies s l`, `st_lane_enters l x`) did not change
   any witness. I added `branch_15`: a lane that enters the same intersection lies over the roadway
   segment, and only the roadway is governed, so the result is violated.
4. `OK`.

## Choices the node left open
- `ru.subject` (s1) is written into the binder class next to the vehicle aggregate.
- s10: "one sign" is written as the product of the two lateral offsets being > 0, and "the centre
  line's is of smaller magnitude" as |offset_c| < |offset_e|. This keeps the condition to one
  comparison each.
- s4: the gap is the distance form of `rel_surface_gap` (no component).
- s7: "red_arrow of any direction" is written as the four `red_arrow(dir)` spellings.
- s7 lane-first guard: the gate required it. It reads `st_lane` and the `lane` kind, which the node
  does not claim, but the gate raised no UNCLAIMED_ATOM. This is recorded as a doubt in
  `node_report.json`.
- s5 witnesses: `setMembers` contains one small rule. It requires a halt where a flagger directing
  `stop` governs a travel region s occupies (`branch_5`).
- No narrowings were declared.

## Why I finished
The gate returned OK, so I stopped.
