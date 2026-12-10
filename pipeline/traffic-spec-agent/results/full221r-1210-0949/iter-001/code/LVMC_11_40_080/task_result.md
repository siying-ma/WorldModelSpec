# LVMC_11_40_080 — task result

**Final verdict: OK** (19 witnesses, 15 names, composes nothing; 1 narrowing declared by the coder).

## Gate runs
1. Skeleton, unchanged (not counted): `DECLARATION_MISMATCH`, `purposes [] ≠ ['device_instruction']`. Fix: added `purposes := [.deviceInstruction]`, wrote the rule and 18 witnesses.
2. `VACUOUS`: obligation leaves `rel_occupies s l` and `st_lane_enters l x` were vacuous. This is the lanes-first guard in the obligation's restated selection. Branch_5 only tests the guard where the applicability already fails. Fix: added `branch_9` (compliant). Lane c is governed by a no_left_turn sign and lies on a roadway approach segment governed by a no_right_turn sign. The bicycle turns right. The lane's sign engages the rule, and the guard keeps the roadway's sign from binding.
3. `OK`.

## How the rule is written
- **Class (q3):** `ru_aggregate` for each of the three admitted aggregates, joined by `or`.
- **Case (i) (q1+q2):** an intersection `x` and a regulatory sign `d` whose code is no_right_turn, no_left_turn or no_u_turn. `s` occupies `x` now and has occupied it at every observation since an observation j (`Formula.since`). At j:
  - `s` entered `x` (`drv_position_enters_region`).
  - `d` governed the carrier `s` entered through, or governed `x` itself.
  - `d`'s conditions held for `s` (`prim_conditions_hold`).

  The carrier is chosen lanes first. It is either a lane `s` occupies that enters `x`, or a travel region of another kind that enters `x` while no lane `s` occupies enters `x`.
- **Case (ii) (the occasion, `some_moment`):** `onceWithin .time p.u_turn_window s (U ∧ φ)`.
  - φ: a no_u_turn sign whose conditions hold for `s` governs a travel region `s` occupies.
  - U: `|kin_yaw_rate s| > p.yaw_rate_resolution`.
- **Obligation (q4):** restates the whole case (i) selection for every `x` and `d` (rule 3c), then applies the sign's code:
  - no_right_turn: `heading_change_since_entry(s, x, step) > −p.turn_heading_min`.
  - no_left_turn: the same heading change `< p.turn_heading_min`.
  - no_u_turn: `¬turns_to_opposite_direction(s, p.u_turn_window, p.u_turn_heading_min)`.

  It also contains `caseII → ¬turns_to_opposite_direction`, with case (ii) restated in full. The negated concept is false exactly at the turn's recognition and while the turn holds, which is where the record judges it.

## Choices the node left open
- **U (the under-way element, q4):** the record defines the stretch as running from the turn's onset, which lies within the window behind the recognition, up to the judged observation. A formula evaluated at one observation inside `onceWithin` cannot refer back to the judged observation. I wrote U as "the yaw rate magnitude is above the resolution at that observation" and declared it as a `reading` narrowing on q4. The effect: if a turn is made in several movements and `s` halts on the governed region between them, that halt is not read as part of the turn. The other option was `onceWithin W (|yaw| > res)` at the observation. I rejected it because it reaches up to 2W back, so a wiggle long before the turn could count as its onset.
- **Witness additions:**
  - `idle` and `occasion_q2_outside` include a one_way sign, which is not a no-turn code, so the code test is exercised.
  - branch_3: the sign governs `x` itself.
  - branch_4: the approach carrier is a bicycle path.
  - branch_5: a roadway under the lane is governed; lanes first makes it not applicable.
  - branch_6: a no_u_turn sign on the lane, with the U-turn made inside `x`.
  - branch_7 and branch_8: the sign's posted conditions do not hold (weekday rush hours; the witness is set at Sunday noon).
  - branch_9: described above.
- **Sampling:** traces are sampled every 50 ms, so the heading-change integration step (`p.heading_since_step_carla_scene_graph`) is always met.

## Why I finished
The gate returned OK. One doubt remains on how U is read; it is in `node_report.json` for review.
