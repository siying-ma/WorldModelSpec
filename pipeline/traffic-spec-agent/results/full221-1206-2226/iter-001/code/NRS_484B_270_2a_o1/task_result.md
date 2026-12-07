# NRS_484B_270_2a_o1 — task result

**Final verdict: OK** (10 witnesses, 9 names, composes nothing)

## Gate runs
1. OK — first run; no changes after it.

## How the rule is written
- Class of `s` (A4): `ru_aggregate s "DEF-NRS-484A-130::motor_vehicle"`.
- Applicability: `existsUser b` of the selection, which is: `not (same s b)`; b in one of the three
  admitted aggregates (bicycle / electric bicycle / electric scooter, A2); `not drv_motion_at_rest b`
  and `rel_same_direction s b` (A3); `drv_interaction_passes_alongside s b` (A1); and A7: a region of
  kind `lane` that b occupies with `st_lane_adjacency_count > 1`, or, where b occupies no lane, one
  that s occupies with that count.
- Obligation: `forallUser b (selection → (not rel_contact s b ∧ kin_accel_longitudinal b > −p.conflict_response_deceleration))`,
  restating the whole selection, as the record's "for every such b" says.
- The literal "one" (unit count) is written `.lit (Units.ratio 1 1) .count`: Units has no count
  constructor; the gate accepted it.

## Choices the node left open
None beyond the record: no narrowing declared. `st.lane` is carried by the quantifier kind `"lane"`.

## Witnesses
forbid, permit, idle, blind, branch_1, branch_2 as planned; added branch_3 (rider on the shoulder,
s in a lane of two — the fallback limb of A7, violated), branch_4 (same on a one-lane road, not
applicable), branch_5 (electric scooter, violated), branch_6 (electric bicycle, violated).

## Why I finished
The gate returned OK on the first run.
