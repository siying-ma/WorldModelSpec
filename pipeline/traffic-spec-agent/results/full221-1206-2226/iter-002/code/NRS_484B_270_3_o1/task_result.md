# NRS_484B_270_3_o1 — task result

**Final verdict: OK** (gate run 1 of 6)

## Gate runs
1. `OK`: 11 witnesses, composes NRS_484B_297_6_o1; no_effect 1 (NRS_484B_297_6_o2) checked on
   no_effect_1_complied and no_effect_1_broken. Nothing changed after it.

(Before that run, one shell call that was not the gate command was refused by the hook. It ran
nothing and used no gate run.)

## The rule
- `clsS`: `ru_aggregate s "DEF-NRS-484A-130::motor_vehicle"`.
- Selection of the protected road user `u`: `¬ same s u` ∧ `u` occupies some
  `bicycle_lane_or_path` region (a8) ∧ (bicycle ∨ electric_bicycle ∨ electric_scooter aggregate (a5)
  ∨ (pedestrian aggregate ∧ `ruleCase "NRS_484B_297_6_o1" "travel_in_bicycle_lane" [("s","u")]`) (a6+a7)).
- Applicability: `existsUser u` (selection).
- Obligation: `forallUser u` ((selection ∧ `prim_closest_approach_within s u [p.conflict_horizon]` ∧
  `prim_closest_approach_distance s u [p.conflict_horizon] < p.conflict_clearance`) →
  `drv_motion_at_rest s [p.halt_speed_tolerance]`). Here `u` is re-bound with its whole selection.

## Choices left open
- None that narrow a span. `narrowings` is empty. The record's own agency and yielding readings
  (a2, a3) are not restated.
- Witnesses added beyond the plan so that every leaf is exercised: `branch_3` (electric bicycle,
  violated), `branch_4` (electric scooter, violated), `branch_5` (approach within the horizon but
  to 3.5 m, above the clearance, so compliant).
- `no_effect_1_broken` uses a window (20 s–79 s) that starts after the pedestrian has passed the
  impassable section. From that point the sidewalk next to the lane is passable and lies laterally
  nearer than the section. Earlier instants are outside the window because the case
  travel_in_bicycle_lane holds there.

## Why I finished
The gate returned OK on the first run, and the rule writes every element, operationalization and
composition as the node maps them.
