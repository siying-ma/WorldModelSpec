# NRS_484B_307_4a_o1 — task result

**Final verdict: OK** (7 witnesses, 12 names, composes nothing)

## Gate runs
1. Skeleton, three times, uncounted (two of them were accidental repeats): `UNUSED_CLAIM` for every claimed name, as expected for the placeholders.
2. First counted run, on the written rule and witnesses: **OK**. Nothing changed after it.

## How the rule is written
- **Class (S4):** `ru_aggregate s "DEF-NRS-484A-285::traffic"` ∧ `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- **Applicability:** ∃ intersection x, ∃ traffic_signal g, and d ∈ {left, right, u_turn} (three disjuncts) such that:
  - `drv_position_leaves_region s x` holds here, and
  - `since (occupies s x ∧ ¬enters s x ∨ leaves s x) (enters s x ∧ approach ∧ arrowAlone d)`.

  The φ of `since` holds at every observation after the entry. Because of that, the entry it reads is the **latest** entry: a later re-entry would break φ. The leaving observation itself is admitted through the `leaves` disjunct.
- **Approach (S5):** ∃ lane c (occupies s c ∧ `st_lane_enters` c x ∧ `dev_governs` g c), or ∃ travel_region c with the same three relations while s occupies no lane that enters x. This is the `st.lane_enters` contract's guard on carriers of other kinds.
- **Alone (S2/S7):** `dev_traffic_signal_shows g green_arrow(d)` ∧ ¬(g shows any of the other 22 spellings of the `SignalIndication` enumeration, including `dark` and `unknown`). It is read at the entry observation, inside the `since`.
- **Obligation (S6):** ∀ intersection x, ∀ traffic_signal g, with the whole selection repeated for each d:
  - left: selection(left) → heading change ≥ `p.turn_heading_min`
  - right: selection(right) → heading change ≤ −`p.turn_heading_min`
  - u_turn: selection(u_turn) → heading change ≥ `p.u_turn_heading_min`

  The heading change is `drv_motion_heading_change_since_entry s x [p.heading_since_step_carla_scene_graph]`.

## Choices the node left open
- **Latest entry:** I wrote the "latest entry" as "no new entry after it" (`¬enters` inside φ of `since`). This is the record's own wording, so I declared no narrowing.
- **"No other state":** I took this as none of the other enumeration spellings, including `dark` and `unknown`.
- **Region quantifiers:** the approach disjuncts reuse the name `c` in sibling quantifiers. There is no shadowing.

## Witnesses
All witnesses are sampled every 50 ms, which equals the run's integration step. Lane 1 enters intersection 2, and head 1 governs lane 1.

| Witness | Arrow shown | Motion | Heading change | Expected |
|---|---|---|---|---|
| forbid | left, alone | straight | 2° | violated |
| permit | left, alone | left turn | 88° | compliant |
| idle | circular_green | straight | — | not_applicable |
| blind | left, alone | straight | — | unknown (`kin.yaw_rate` masked) |
| branch_1 | right, alone | left turn | 85° | violated |
| branch_2 | u_turn, alone | left turn | 88° (below 135°) | violated |
| branch_3 | left with circular_green (not alone) | straight | — | not_applicable |

Branches 2 and 3 are my own additions: branch_2 exercises the u_turn comparison and branch_3 exercises "alone". The heading vectors change wherever the yaw rate is non-zero, which keeps the trace lint's heading/yaw check satisfied.

## Why I finished
The gate returned OK on the first counted run. I found no defect in the node and left no doubt open.
