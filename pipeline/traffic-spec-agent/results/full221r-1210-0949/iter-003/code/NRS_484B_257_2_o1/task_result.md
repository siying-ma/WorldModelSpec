# NRS_484B_257_2_o1 — task result

**Final verdict: OK** (19 witnesses; composes NRS_484B_257_1_o1; no_effect 1 of NRS_484B_257_1_o2 checked on no_effect_1_complied and no_effect_1_broken).

## Gate runs
1. `CHECK_FAIL` (not counted, skeleton files unchanged): composition NRS_484B_257_1_o1 not read. I then wrote the rule and the witnesses (forbid, permit, idle, blind, branch_1, branch_2, history_boundary, the two no_effect witnesses, plus branch_3 to branch_9).
2. `VACUOUS`: these leaves moved no decided witness:
   - `st_lane_enters lOcc x` in the "no occupied lane enters x" guard, in both formulas;
   - the h1 exception as re-selected in the obligation (`ru_aggregate … traffic`, police role, `dev_governs dPolice c`, `dev_governs dPolice x`);
   - the crosswalk approach-start bound (`offset > 0`, `distance > tolerance` to the crosswalk).

   I left the formulas alone and changed the witnesses:
   - branch_5 now has a lane drop recorded as entering no intersection;
   - added branch_10 (police on one of two straddled carriers);
   - added branch_11 (police governing a second intersection region that s enters at the same observation);
   - added branch_12 (s halts at the crosswalk, backs out of the zone, then re-enters).
3. `OK`.

## How the record is written, and choices left open
- **Selection of (c, x)**: some intersection x that s enters (drv_position_enters_region), and an approach carrier c. The carrier is a lane s occupies that enters x, or another travel region that enters x where s occupies no lane entering x. A stop or yield sign governs c (dev_governs).
- **h1 exception** (lifts_duty) is part of that selection, because it speaks of c and x (rule 3c). It is s ∈ traffic ∧ (police_officer direction governs c or x ∨ drv_control_stop_go_signal_operating x), negated. The obligation re-selects (c, x) with the same formula and requires the duty for **every** selected carrier.
- **Place**, in subsection 1's order:
  1. a pavement stop line recorded as marking c;
  2. otherwise, a crosswalk recorded as marking c, with s's footprint off it;
  3. otherwise, c's entrance end at x, with s's footprint off x.

  "Within tolerance and not past" is st_region_geometry_distance ≤ p.stop_point_tolerance and prim_region_offset_along (along c) ≥ 0.
- **Act**:
  - stop sign: drv_motion_at_rest;
  - yield sign and no stop sign: at rest, or kin_accel_longitudinal ≤ −p.deceleration_resolution.

  In both cases s is on c (rel_occupies).
- **History bound**: `since (¬(approachStart ∨ entersX x)) act`.
  - approachStart: s on c, offset > 0 and distance > tolerance, for every mark of the place's kind that marks c.
  - The current entry would otherwise end its own search. So the search is read at the previous observation through `¬ rises (occupies s x ∨ found)`. Because the entry is a rise of occupancy, s is outside x at the previous observation, which makes this exactly "found held at the previous observation".
  - The act at the entry observation itself also counts.
  - Nothing else ends the search. History before the recording is not counted (history_boundary gives violated).
- **h4**: `.rule "NRS_484B_257_1_o1" [("s","s")]` is conjoined into the obligation. NRS_484B_257_1_o2 is not called.
- No narrowings declared: every choice above is either the record's own wording or exactly what it implies.

## Why I finished
The gate returned OK on run 3 of 6. No doubt is left open that I could not settle, so I wrote no node_report.json.
