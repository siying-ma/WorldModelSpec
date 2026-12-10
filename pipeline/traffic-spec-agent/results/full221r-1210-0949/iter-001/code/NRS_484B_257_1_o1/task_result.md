# NRS_484B_257_1_o1 — task result

**Final verdict: OK** (19 witnesses, 24 names, composes nothing; 3 coder narrowings).

## Gate runs
1. (uncounted, skeletons unchanged) `UNUSED_CLAIM` — expected, files were the harness's.
2. `WITNESS_FAIL` — branch_5 expected violated, got not_applicable: at the entry observation s's body
   had already left c entirely (centre 3 m into x), so no approach carrier was occupied at the entry.
   Moved the entry sample to centre +2 m (body straddling c and x).
3. `VACUOUS` — guard leaf `st_lane_enters lg x`; the obligation's copy of the e1 exception
   (traffic aggregate, police role, `dev_governs dp c`, `dev_governs dp x`); `st_entrance_of wa c` in the
   crosswalk-tier approach start. Added: a westbound lane overlapping the roadway approach in branch_6
   (a lane s occupies that enters no intersection); branch_13/branch_14 (s straddles two carriers
   entering two intersection regions; police on x1, resp. on c1, lifts the duty through c1 only, the
   duty through c2 is met); a moving observation between the halt and the entry in branch_4.
4. `OK`.

## How the rule is written
- Class: `ru_aggregate s DEF-NRS-484A-320::vehicle`.
- Selection (applicability; restated whole in the obligation): intersection x entered by s
  (`drv_position_enters_region`); travel region c that s occupies, that enters x, and that is a lane
  or s occupies no lane entering x; a stop or yield sign governs c; some highway h with
  `drv_road_priority_way_at x h` and `not st_on_way c h`; not (traffic(s) and (police_officer human
  direction governs c or x, or `drv_control_stop_go_signal_operating x`)).
- Obligation: for every selected (x, c), the act is found in the search. Act: on c; at rest
  (`drv_motion_at_rest`, p.halt_speed_tolerance) or, yield sign and no stop sign, accel ≤
  −p.deceleration_resolution; at the place: pavement stop line marking c, else crosswalk marking c
  (footprint off it), else x's edge (footprint off x); body within p.stop_point_tolerance
  (`st_region_geometry_distance`) and `prim_region_offset_along ≥ 0`.
  Approach start: on c and, for every mark of the place's kind marking c, off it, offset > 0 and
  distance > tolerance. Search: `since (¬approachStart ∧ ¬enters x) act`, read at the observation
  before the entry through `¬ rises (search ∨ enters x)` (at the entry `enters x` holds, and cannot
  have held at the previous observation, so the formula equals the search one observation back).

## Choices the node left open (declared as narrowings, span e4)
- The act is searched for before the entry observation, not at it; the observation of the approach
  start / previous entry is itself searched.
- Several pavement lines (or crosswalks) marking c: the act at any one of them counts.
- Which sign governs c (stop vs yield) is read at the act's observation.

## Doubts (also in node_report.json)
- e1: in the obligation, the x-limb of the exception (police governing x, stop-and-go signal for x)
  can only matter where s enters two intersection regions at one observation; branch_13 builds such
  a contrived layout to exercise it.
- e4/e2: `not st_on_way c h` is implied by `drv_road_priority_way_at x h` plus a stop/yield sign on c
  (an approach of h cannot be yield-controlled); it is written because the record states it.
- Applicability requires s to occupy c at the entry observation itself; with coarse sampling where
  s's first observation inside x already finds it off c, the rule does not engage.

## Why I finished
The gate returned OK on both files; the remaining doubts are reported for review, none makes the
node wrong.
