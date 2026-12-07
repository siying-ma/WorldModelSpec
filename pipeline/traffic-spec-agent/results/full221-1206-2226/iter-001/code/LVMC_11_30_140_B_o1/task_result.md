# LVMC_11_30_140_B_o1 — task result

**Final verdict: OK** (8 witnesses, 7 planned names + `branch_4`, composes nothing).

## Gate runs
1. (uncounted) Two runs on the untouched skeletons — I ran them by mistake before editing — →
   `UNUSED_CLAIM` (expected: placeholders). These were not counted against the budget.
2. Run 1 (counted): after writing the rule and the eight witnesses → **OK**.

## Rule as written
- Class of `s`: `ru_aggregate s "DEF-NRS-484A-165::pedestrian" ∨ ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- Applicability: (pedestrian ∧ ¬blind(s) ∨ vehicle) ∧ ∃p (¬same(p,s) ∧ blind(p) ∧ (approach(s,p) ∨ rel_contact(s,p))),
  where approach = ¬drv_motion_at_rest(s, p.halt_speed_tolerance) ∧ prim_closest_approach_within(s,p,horizon)
  ∧ prim_closest_approach_distance(s,p,horizon) < p.pedestrian_crossing_conflict_clearance.
- Obligation: ∀p ((¬same(p,s) ∧ blind(p) ∧ rises(approach ∨ contact)) → within .time p.immediate_stop_window s (at_rest(s))).

## Choices the node left open
- Where to put b3 ("not blind"): in the applicability, beside the subject aggregates. The binder class
  stays the union of the two class elements.
- Quantifying p in the obligation: `forallUser`, so every blind person for whom the encounter rises
  triggers the stop duty. This follows the record's obligation text ("that approach-or-contact with a
  blind pedestrian p rises").
- No narrowings of my own.

## Witnesses
- Planned: forbid / permit / idle / blind / branch_1 / branch_2 / branch_3, as narrated.
- Added `branch_4` (violated): the vehicle stands while a blind person walks past close by, then moves
  off while the person is abreast and does not stop. This exercises the "subject not at rest" leaf of
  the approach.

## Why I finished
The gate returned OK on the first counted run, and I have no doubt left open about the mapping.
