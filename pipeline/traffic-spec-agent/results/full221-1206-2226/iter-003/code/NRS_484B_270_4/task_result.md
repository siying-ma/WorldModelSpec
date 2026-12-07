# NRS_484B_270_4 — task result

## Final verdict: OK

## Gate runs
1. **OK** — 10 witnesses, 6 names, composes NRS_484B_270_3_o2; no_effect 1 (NRS_484B_270_3_o1) checked on
   no_effect_1_complied and no_effect_1_broken. No change after.

## How the rule is written
- Class (c3): `ru_aggregate s "DEF-NRS-484A-130::motor_vehicle"`.
- Applicability (c5 ∧ c2): `existsRegion bicycle_lane_or_path b (rel_occupies s b)` conjoined with the
  negation of each of the six `ruleCase "NRS_484B_270_3_o2" <case> [("s","s")]`.
- Obligation (c4): `forallRegion intersection i (¬ drv_position_enters_region(s,i) ∧ (rel_occupies(s,i) → drv_motion_at_rest(s; p.halt_speed_tolerance)))`.
- Case `within_intersection_in_bicycle_lane` (requires halt): `when` = s overlaps some intersection;
  `shown` = `drv_motion_at_rest`. The skeleton had no `cases` field; I added it from the record.

## Choices the node left open
None beyond the record: no narrowing declared.

Witness choices: every scene declares `fact.emergency_at_hand` and `fact.on_official_business` false for the
car and records it `disabled := some false`, so the o2 cases are decided false (not unknown). In
`no_effect_1_broken` the conflict with the cyclist is at the first instant only (the cyclist then leaves),
and the car enters the intersection 30 s later. This is because o2's `avoiding_conflict` case holds
while the conflict lasts and for a while after, so this rule is not applicable then.

## Why I finished
The gate returned OK on the first run. I wrote one doubt (span c2) in `node_report.json` for review.
