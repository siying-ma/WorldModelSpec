# NRS_484B_307_5a_o1 — task result

**Final verdict: OK** (9 witnesses, 12 names, composes nothing)

## Gate runs
1. `VACUOUS` — obligation leaves `rel_occupies s l` and `st_lane_enters l x` (the lanes-first guard of the
   travel-region approach carrier, in the obligation's restated selection) moved no witness: the
   only witness where the guard mattered (`branch_3`) is not applicable, so the obligation was never read there.
   Added `branch_5` (violated): s's lane enters no intersection, so the roadway segment beneath it (which
   enters X and is governed by g, showing the straight arrow alone) is the approach carrier. A second lane
   enters X, but s never overlaps it. If either leaf is mutated, the guard fails and the verdict changes.
2. `OK`.

## How the rule is written
- Class: `ru_aggregate s DEF-NRS-484A-285::traffic` ∧ `ru_aggregate s DEF-NRS-484A-320::vehicle`.
- Selection (∃ intersection x, ∃ traffic_signal g): `since (occ s x ∧ ¬enters s x ∨ leaves s x)
  (enters s x ∧ straightArrowAlone g ∧ facesSignal s x g)`.
  - "Alone" means `green_arrow(straight)` is shown and none of the other spellings of the indication
    enumeration is (every other circular, flashing, arrow, `dark` and `unknown` state).
  - Facing means the approach carrier is a lane that enters x and is governed by g. Otherwise it is a
    `travel_region` that enters x and is governed by g, where s overlaps no lane that enters x. This is
    the guard that `st.lane_enters` prescribes.
  - The `¬enters` in the `since` body makes the entry that is read the latest one. Because `leaves`
    is an event that follows an observation in x, the selection holds only at the observation of leaving.
    That matches the record's "overlaps x or leaves x; overlapped x since the latest entry".
- Obligation: for every x and g, the whole selection again implies
  `|drv_motion_heading_change_since_entry(s, x; p.heading_since_step_carla_scene_graph)| < p.turn_heading_min`.

## Choices the node left open
I made none beyond the record's own S7 narrowing, so `narrowings` is empty. The way "alone" is
spelled (the negated disjunction over every other indication) is how the record's words "no other state" are
written, not a narrowing.

## Witnesses
- The planned four: forbid (violated), permit (compliant), idle (not_applicable), and blind (unknown,
  with `kin.yaw_rate` masked).
- I added these branches:
  - `branch_1`: the arrow is shown together with circular_red (not_applicable).
  - `branch_2`: the approach is a roadway segment with no lane (violated).
  - `branch_3`: a lane entering x is occupied, so the roadway under it governed by g is no carrier (not_applicable).
  - `branch_4`: the heading bound is first broken only at the observation of leaving (violated).
  - `branch_5`: see gate run 1 (violated).
- Sampling is every 50 ms, matching the run's step parameter.

## Why I finished
The gate returned OK.
