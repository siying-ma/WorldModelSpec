# LVMC_11_43_010_B_o1 — task result

**Final verdict: OK** (7 witnesses, composes nothing).

## Gate runs
1. `OK` — first run, on the rule and witnesses as described below. No further changes.

(One stray non-gate shell command was refused by the hook before the first run; it was not a gate run and changed nothing.)

## The rule
- Class of `s`: `ru_aggregate s "DEF-NRS-484A-320::vehicle"` (b2, b4).
- Applicability (b3, b5): some region `r` of kind `roundabout` with `rel_occupies s r` and
  `drv_position_enters_region s r`.
- Obligation (b6, b7, b8): for every `roundabout` region `r` selected as in the applicability (the
  whole selection written again, per rule 3c), for every road user `v` with `¬ same s v`,
  `ru_aggregate v "DEF-NRS-484A-320::vehicle"`, `rel_occupies v r` and `¬ drv_position_enters_region v r`,
  not (`prim_closest_approach_within s v [p.yield_critical_gap]` and
  `prim_closest_approach_distance s v [p.yield_critical_gap] < p.conflict_clearance`).
- No narrowings: the record specifies the quantifier over `v`, the exclusion of a `v` that is entering,
  and the conjunction of the two primitives. So there were no open choices to declare.

## Witnesses
Roundabout region 100 = square [0,40]×[0,40] m. s enters from the south at 5 m/s (outside at k=0, overlapping at k=1).
- forbid (violated): v at (30,10) heading west → closest after 1.9 s at 0.71 m.
- permit (compliant): s alone.
- idle (not_applicable): s stands at (20,−6), outside the region throughout.
- blind (unknown): forbid's scene with `rel.occupies` masked.
- branch_1 (compliant): v heading east, away from s; the centres separate.
- branch_2 (compliant, added): v approaches within the gap but passes at 13.4 m. This exercises the distance comparison.
- branch_3 (compliant, added): v on a conflicting course enters the region at the same observation as s. It is not already in the roundabout, which exercises `¬ enters(v, r)`.

## Why I finished
The gate returned OK on the first run, and I have no open doubt about how the record maps its spans.
