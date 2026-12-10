# NRS_484B_307_5a_o2 — task result

**Final verdict: OK** (gate run 1 of 6: `OK — 12 witnesses, 15 names, composes nothing`).

## Gate runs
1. `OK` — the first version of the rule and witnesses passed. No further changes.

## How the rule is written
- **Class (s1/s2):** `ru_aggregate s DEF-NRS-484A-285::traffic` ∧ `ru_aggregate s DEF-NRS-484A-320::vehicle`.
- **t1 "green straight-through arrow alone":** `alone h` is defined as `dev_traffic_signal_shows h green_arrow(straight)` and none of the other 22 `SignalIndication` spellings (including `dark` and `unknown`).
- **c1/p1 "facing the signal" (applicability):** ∃ intersection x, ∃ travel_region c, ∃ traffic_signal h such that ¬`st_intersection c` ∧ `st_lane_enters c x` ∧
  `since (occ s x) (occ s c ∧ dev_governs h c ∧ alone h ∧ (¬occ s x ∨ drv_position_enters_region s x))`.
  - When the `since` is anchored at the current observation, this is the record's approach limb: s is on c and not in x.
  - When it is anchored earlier, it is the within limb: s has been in x continuously since its latest entry, or since the observation before that entry, and at that observation it was on c while h governed c and showed the arrow alone.
  - These are the record's two limbs, written as one formula.
- **c5 "at the time the signal is exhibited":** the latest rise of `alone h`, written as `since (¬rises (alone h)) (rises (alone h) ∧ …)`.
- **l1 "lawfully":** `.asm asm.lawful_presence_in_intersection_or_adjacent_crosswalk`, read beside the presence at that onset.
- **c4 "within the intersection or an adjacent crosswalk":** `occ u x` ∨ ∃ crosswalk k (`occ u k` ∧ ∃ travel_region c2 (`st_entrance_of k c2` ∧ `st_lane_enters c2 x`)).
- **c2/c3 "other vehicles … pedestrians":** u ≠ s, and either:
  - u is in the vehicle aggregate and `prim_closest_approach_within` / `prim_closest_approach_distance` < `p.conflict_clearance` hold within `p.conflict_horizon`; or
  - u is in the pedestrian aggregate and the same holds with the pedestrian horizon and clearance.
- **o1 "must yield":** `drv_motion_at_rest s p.halt_speed_tolerance` ∨ `kin_accel_longitudinal s ≤ −p.conflict_response_deceleration`.
- **Obligation:** for every (x, c, h) satisfying the whole selection again (rule 3c), and every road user u that was protected at the onset and is in conflict with s, s yields.

## Choices the node left open
- **t1:** "no other state" covers every other spelling of the enumeration, including `dark` and `unknown`. A head that reports `unknown` next to the arrow therefore reads as decidedly *not* alone, rather than unknown. This is recorded as a doubt in `node_report.json`.
- **c1:** the approach and within limbs are merged into one `since`. It is logically equivalent to the record's wording; this was chosen to avoid a redundant leaf.
- No narrowings were declared.

## Witnesses
- The four planned witnesses: forbid, permit, idle, blind (the `dev.traffic_signal` state masked).
- `branch_1` to `branch_8`, each exercising one leaf:
  1. s enters the intersection at the observation the arrow comes on.
  2. Within the intersection via the observation before entry.
  3. A pedestrian on the adjacent crosswalk.
  4. s at rest (compliant).
  5. s already in the intersection before the onset (not applicable).
  6. Red plus arrow, so not the arrow alone (not applicable).
  7. The head also governs the intersection, but s comes from another approach (not applicable).
  8. The assumption is declared false, so no protected road user (compliant).

## Why I finished
The gate returned OK on the first run.
