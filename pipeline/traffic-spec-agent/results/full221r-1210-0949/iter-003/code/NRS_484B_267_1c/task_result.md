# NRS_484B_267_1c — task result

**Final verdict: OK** (gate run 1 of 6: `OK — 9 witnesses, 13 names, composes NRS_484B_267_1b_o1`).

## Gate runs
1. OK on the first run, so nothing changed after it.

## Rule
- Class of s: `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- Applicability: some road user `e` other than s such that, at every observation of the
  `p.pull_over_time` window behind (`holdsFor .time`), all of the following hold:
  - e is of the authorized-emergency-vehicle aggregate, or is `ru_official_vehicle` with kind
    `regulatory_agency`;
  - e shows `sig_warning_lamp` red, flashing, facing front;
  - `prim_closest_approach_within e s` holds within `p.siren_warning_horizon`;
  - `prim_closest_approach_distance` is below `p.siren_warning_clearance`.

  The c6 exception (`lifts_duty`) is negated in: no `human_direction` device with role
  `police_officer` governs a `travel_region` that s occupies.
- Obligation: `drv_motion_at_rest s` (p.halt_speed_tolerance) ∧ `.rule "NRS_484B_267_1b_o1" [("s","s")]`.
- Case `until_passed` (requires halt): `shown` = `drv_motion_at_rest s`. `when` = `.tt`, because the
  record's situation is the applicability itself.

## Choices left open
- The same `e` must hold the approach for the whole window: the `existsUser` sits outside the
  `holdsFor`. This follows the record's wording ("the immediate approach of some road user e …
  has held at every observation of the window").
- The exception is read at the judged observation.
- No narrowings were added.

## Witnesses
- Setup: one shared external situation. e comes from behind in the adjacent lane, 4 m to the side,
  braking from 40 to 15 m/s over 0–10 s. The approach holds from t = 0 in every variant (the time
  of closest approach stays ≤ 7.2 s, and the closest distance is 4 m against the 5 m clearance).
  The judged window is 8–10 s.
- Planned witnesses:
  - forbid: s rolls at 5 m/s.
  - permit: s stops at t = 1 s.
  - idle: e has no lit lamp.
  - blind: `sig.warning_lamp` masked.
  - halt / drive / creep: s at rest throughout; s at 10 m/s from t = 8 s; s at 0.3 m/s from
    t = 8 s.
- Added witnesses:
  - branch_1 (not_applicable): a police officer governs the lane s occupies.
  - branch_2 (violated): e is an official vehicle of a regulatory agency.

## Doubt (also in node_report.json)
c8: the composed rule NRS_484B_267_1b_o1 is engaged only at the observation where the approach
rises. This rule applies only after p.pull_over_time of continuing approach. So the `.rule`
composition is almost always "not engaged → complied", and "remain in such position" adds almost
no constraint. I wrote it as the record maps it, and I flag it for review.

## Why I finished
The gate returned OK on the first run, and every planned witness, plus two branch witnesses,
gives its expected verdict.
