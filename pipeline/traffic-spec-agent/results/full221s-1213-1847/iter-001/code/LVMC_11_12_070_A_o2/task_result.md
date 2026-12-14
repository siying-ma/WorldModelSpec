# LVMC_11_12_070_A_o2 — task result

**Final verdict: OK** (9 witnesses, 12 names, composes nothing).

## Gate runs

1. **VACUOUS** — the leaves of the lanes-first guard (`¬∃ lane l (occupies u l ∧ lane_enters l x)`)
   in the applicability (s), in the obligation (s) and in both vehicle tests (v) moved no witness.
   Changed: added a carrier with no recorded entry and an unobserved way beneath the occupied lanes
   (R1 under hE in `idle`, R2 under d in `branch_4`). Added a second minor approach d (stop sign) and
   `branch_3` (v standing across d and x: the intersection itself, whose entry is unrecorded, is the
   non-lane travel region the guard sets aside) and `branch_4` (v on d approaching s closely).
2. **VACUOUS** — only the obligation's copy of the subject's guard left. It only matters when a
   second way also has priority at x and s's lane lies on that way. Added `branch_5`: x also lies on
   a third way k, which alone is stop-controlled, so h and m both have priority. s is on c (on m)
   with an unrecorded roadway beneath it, and v on d (on m) approaches closely.
3. **OK.**

(Two shell calls other than the gate command were refused by the hook before running; neither was a
gate run.)

## How the rule is written

- Class: `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- Applicability (a3): `∃ intersection x, ∃ highway h: drv_road_priority_way_at x h ∧ approach(s, x, c ↦ ¬st_on_way c h)`.
  `approach` takes carriers lanes first, as the st.lane_enters contract writes the guard: a lane u
  occupies that enters x, or a travel region u occupies that enters x where no lane u occupies enters x.
- Obligation (a5–a8): `∀ intersection x, ∀ highway h: selection(x,h) → ¬(drv_position_enters_region s x ∧ ∃ v …)`.
  The applicability's selection is restated whole (rule 3c), and the duty is owed for each x, h and carrier.
  - v: `ru_aggregate v vehicle`, `¬ same v s`, and
  - (i) a6: `since (occupies v x) (occupies v x ∧ approach(v, x, c ↦ on_way c h))`, or
  - (ii) a7+a8: `approach(v, x, c ↦ on_way c h) ∧ ¬occupies v x ∧ prim_closest_approach_within s v [p.yield_critical_gap] ∧ prim_closest_approach_distance s v [p.yield_critical_gap] < p.conflict_clearance`.
- Narrowings: none of my own (the record's a5 reading is the plan's and is not restated).

## Choices the node left open

- How to write "lanes first": as two quantifiers (lanes, then travel regions under the guard),
  following the st.lane_enters contract's wording.
- The order of the primitive arguments (s, v). Both primitives are symmetric in the centres.
- `window := some (0, 2000)` on every witness: all instants. The rule looks back through `since`
  and `rises`.

## Witnesses

These are 3-instant traces at 1 s. h runs east–west and m north–south, and x is the [-5,5]² square.
Lanes hE and hW lie on h, and lanes c (northbound) and d (southbound) lie on m. Stop signs govern c
and d. s is on c and enters x at t = 2 s. The scenarios are the planned forbid, permit, idle, blind
(dev.governs masked), branch_1 (v on hE whose centre meets s's at 1.75 s at distance 0) and
branch_2 (v on hE about 11 s away), plus my own branch_3, branch_4 and branch_5 described above.

## Why I finished

The gate returned OK. One doubt is left open and is recorded in `node_report.json`.
