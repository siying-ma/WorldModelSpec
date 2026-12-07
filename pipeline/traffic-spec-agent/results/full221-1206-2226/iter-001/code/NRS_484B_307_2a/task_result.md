# NRS_484B_307_2a — task result

**Final verdict: OK** (9 witnesses, 14 names, composes nothing; the gate noted "4 witness(es) not
decided with the run's library as the rule-set members", which it reports and does not judge).

## Gate runs
1. Skeleton unchanged, not counted: DECLARATION_MISMATCH (purposes and the `lawful` operator missing).
   Expected, since the formulas were still `.tt`.
2. Skeleton unchanged, not counted: the same.
3. Rule and witnesses written, `purposes := [.deviceInstruction]` added: **OK**.
   After this run I changed only the rule's header comment, which documents the reading.

## How the rule is written
- Class: `ru_aggregate s DEF-NRS-484A-285::traffic` ∧ `ru_aggregate s DEF-NRS-484A-320::vehicle`.
- Applicability: there are an intersection x, a travel region c and a traffic signal g where:
  - `st_lane_enters c x` and `dev_governs g c` hold;
  - g shows circular_green alone;
  - s faces g, written `since (rel_occupies s x) (rel_occupies s c)`.
- Obligation: the selection is bound again with x, c and g. Then, for every road user o where all of these hold:
  - o is not s;
  - o is in x, or in a crosswalk k that is `st_entrance_of` some travel region e with `st_lane_enters e x`;
  - `lawful (purpose deviceInstruction) o` holds;
  - o is in conflict with s. For a vehicle this uses `p.conflict_*`; for a pedestrian it uses `p.pedestrian_crossing_conflict_*`. Each case pairs `prim_closest_approach_within` with `prim_closest_approach_distance < clearance`.

  For each such o, s must be `drv_motion_at_rest` or have `kin_accel_longitudinal ≤ −p.conflict_response_deceleration`.

## Choices the node left open
- **"Circular green alone" (c0/c8):** I wrote it as circular_green shown and none of the other states shown: circular yellow/red, flashing red/yellow, dark, and all four arrow kinds in every direction. The `unknown` indication (a display that was only partly read) is handled separately: there the formula is undefined (`definedWhen`), not false.
- **"Facing" (c1):** I wrote the record's "overlaps c, or overlaps x continuously since overlapping c" as a single `since`. `since` already holds wherever s overlaps c, so a separate disjunct would repeat that leaf and could never change a verdict.
- **The `lawful` scope in the witnesses:** `setMembers` holds one small rule with purpose device_instruction: a pedestrian must not be in a crosswalk whose pedestrian head shows dont_walk_steady. This rule itself is not in that set.
- I declared no narrowings of my own.

## Why I finished
The gate returned OK. One doubt is recorded in `node_report.json`.
