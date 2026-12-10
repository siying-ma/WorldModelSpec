# NRS_484B_307_3a — task result

**Final verdict: OK** (11 witnesses, 16 names, composes nothing).

## Gate runs
1. (uncounted, skeleton unchanged) UNUSED_CLAIM — baseline listing of every claimed name.
2. (uncounted, skeleton unchanged; run by mistake before editing) same UNUSED_CLAIM.
3. (first counted run) **OK** — rule and witnesses as written below; nothing changed afterwards.

## How the rule is written
- Class of `s` (S4/S7): `ru_aggregate` traffic ∧ `ru_aggregate` vehicle.
- S2 `display g`: shows `circular_green`, and one of `green_arrow(left|right|u_turn)`, and none of
  `circular_yellow`, `circular_red`, `flashing_red`, `flashing_yellow`, `dark`, `yellow_arrow(*)`,
  `red_arrow(*)`, `flashing_yellow_arrow(*)` (the exclusions are one negated disjunction).
- S5 `approach x g`: ∃ travel region c with `rel_occupies(s,c)`, `st_lane_enters(c,x)`, `dev_governs(g,c)`,
  and (c is a lane — ∃ lane l, `same l c` — or s occupies no lane entering x). This is the record's
  "lanes first" guard, with one copy of the carrier relations.
- Applicability: ∃ intersection x, ∃ traffic_signal g: (approach ∧ display) now, or
  `since (occ s x) (drv_position_enters_region s x ∧ approach ∧ display)` (S6: in x since an entry made
  while selected).
- Obligation: ∀ x, ∀ g with the same whole selection (rule 3c) → ∀ o ≠ s that is
  (pedestrian ∧ ∃ crosswalk w with ∃ travel region a, `st_entrance_of(w,a)` ∧ `st_lane_enters(a,x)`, and
  `since (occ o w) (occ o w ∧ rises display)`) or (traffic ∧ `since (occ o x) (occ o x ∧ rises display)`):
  `drv_motion_at_rest(s; p.halt_speed_tolerance)` ∨ `kin_accel_longitudinal ≤ −p.conflict_response_deceleration`
  ∨ no conflict, a conflict being `prim_closest_approach_within ∧ prim_closest_approach_distance < clearance`,
  with the pedestrian horizon and clearance where o is a pedestrian and the vehicle ones otherwise.

## Choices the node left open
- The carrier c is only part of the selection: the duty owed through each carrier is identical, so the
  obligation quantifies over (x, g) with the whole selection again. This gives the same result as
  quantifying over (x, c, g).
- No narrowings were declared. Every span is written as the record maps it.

## Witnesses
These are the planned forbid, permit, idle, blind and branch_1–3, plus four more of my own:
- branch_4: s at rest while a protected vehicle approaches it. This covers the at-rest limb.
- branch_5: s decelerates at 3 m/s². This covers the deceleration limb.
- branch_6: the approach carrier is a roadway segment, and the violation happens while s is on it.
- branch_7: s enters x from the roadway segment, and the violation happens inside x.

branch_6 and branch_7 test the non-lane carrier guard in both the "now" copy of the selection and the
"since entry" copy.

## Why I finished
The gate returned OK on the first counted run. I have no open doubt about the mapping.
