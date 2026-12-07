# NRS_484B_257_1_o2 — task result

**Final verdict: OK** (gate run 2 of 6: 11 witnesses, 21 names, composes nothing).

## Gate runs
1. **VACUOUS**: obligation leaves 15–18 were never exercised. These are the obligation's copy of the
   police-officer exception: `ru_aggregate s DEF-NRS-484A-285::traffic`, `dev_human_direction_role p
   police_officer`, `dev_governs p x`, `dev_governs p c`. A copy in the obligation only matters when
   the exception lifts one (x, c) selection while another selection still engages the rule.
   - Fix: added `branch_6` and `branch_7`, both expecting compliant. Each has a second intersection
     x1 overlapping x, with an approach carrier cS2 drawn over cS. A police officer directs traffic
     on cS (`branch_6`) or at x (`branch_7`), so the selection (x, cS) is lifted, while (x1, cS2)
     engages the rule. At x1 no way has priority, so the rule is compliant. Without the exception
     copy, v's conflict at x would make it violated.
2. **OK**.

## How the record was written (choices the node left open)
- **"At the observation before its latest entry"** (spans t, ca, c1). The language has no
  `previous` operator, so I wrote it from parts the node claims:
  - At the entry observation e, `drv_position_enters_region u x` holds.
  - `rises (¬P)` holds there, which means P held at e−1. P is "u on the carrier, u outside x, …";
    it is false at e because u is in x.
  - `since (rel_occupies u x) (…)` makes e the latest entry.
  - This is used both for the subject (with the stop condition inside P) and for v (c1).
- **"After having stopped / slowed or stopped"** (ca) is
  `since (occ s c) (occ s c ∧ (at_rest s ∨ (yield sign ∧ no stop sign on c ∧ accel < −p.deceleration_resolution)))`.
  This is evaluated at the observation before the entry: some observation of the latest
  continuous stay on c.
- **The exception (ex, lifts_duty)** is `traffic(s) ∧ (police_officer governs x or c ∨ stop_go_signal_operating x)`,
  negated. It names the selected c, so rule 3c puts it inside the (x, c) selection. The obligation
  repeats the whole selection: `∀x ∀c (selection → duty)`. The applicability is
  `∃x ∃c selection`.
- **The duty:** for every highway h with ¬`st_on_way c h` and `drv_road_priority_way_at x h`, no
  vehicle v ≠ s exists that both:
  - meets either the entered-from-h limb (c1) or the approaching limb (c2/std2). The
    approaching limb is: v outside x, on a carrier entering x on h, with distance ≤ speed ×
    p.yield_critical_gap.
  - and meets the closest-approach conflict (std).
- I declared no narrowings.

## Witnesses
`forbid`, `permit`, `idle`, `blind` (on_way masked), plus these branches:
- `branch_1`: yield sign only, s slows without stopping → violated.
- `branch_2`: v approaching within the critical headway → violated.
- `branch_3`: police officer at x → not applicable.
- `branch_4`: police officer on cS → not applicable.
- `branch_5`: green signal on cS → not applicable.
- `branch_6`, `branch_7`: see gate run 1 above.

## Why I finished
The gate returned OK. I left no doubts open about the record's mapping.
