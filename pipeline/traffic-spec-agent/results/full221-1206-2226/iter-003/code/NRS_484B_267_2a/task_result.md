# NRS_484B_267_2a — task result

## Final verdict: OK

## Gate runs
1. `OK` — 8 witnesses, 17 names, composes NRS_484B_600_1a. No changes were needed after this run.

## Rule as written
- **Class of `s` (q7):** `ru_aggregate(s, DEF-NRS-484A-320::vehicle)`.
- **Applicability:** some road user `e` other than `s`, where all of the following hold:
  - `e` is either `ru_aggregate(e, DEF-NRS-484A-020::authorized_emergency_vehicle)`, or `ru_official_vehicle(e)` with `ru_official_vehicle_kind(e, regulatory_agency)` (q2/sup1).
  - `sig_warning_lamp(e, red, flashing, front)` holds (q5, borrowing q6).
  - `e` is moving (`not drv_motion_at_rest(e)` with `p.halt_speed_tolerance`, q3/sup2), or `e` is preparing to move: `rel_visible(s, e)` and either a hand signal other than `no_signal` or a turn indicator showing `left`/`right` (sup1/sup3).
  - `s` is approaching `e` (q1): `prim_closest_approach_within(s, e, p.siren_warning_horizon)` and `prim_closest_approach_distance(...) ≤ p.siren_warning_clearance`.

  The q8 exception (`lifts_duty`) is negated into the applicability: there is no `human_direction` device `d` with role `police_officer` that governs a `travel_region` `r` occupied by `s` and whose indication is neither `stop` nor `slow`.
- **Obligation (q9/q10):** `.rule NRS_484B_600_1a {s ↦ s}`, or `kin_accel_longitudinal(s) ≤ −p.deceleration_resolution`.

## Choices the node left open
- **q8:** the record says "proceed or turn". I wrote it as the complement of the two indications it calls consistent with the duty (`stop`, `slow`). Under the contract, HumanIndication has exactly {stop, proceed, slow, turn(dir)}, so the two forms agree wherever the indication is observed. Where it is not observed, both are unknown. This is not a narrowing, so `narrowings` is empty.
- **Extra witnesses:** besides the planned ones I added `branch_3` (a regulatory-agency official vehicle, violated) and `branch_4` (an emergency vehicle at rest whose driver gives a hand signal, violated). Without them, the official-vehicle limb and the hand-signal limb would not move any decided witness.

## Witness geometry
- **Road:** a highway running east (region 102), with a lane (100) and a shoulder (101).
- **Subject `s`:** at y = 0, starting at x = 0 and travelling at 30 m/s.
- **Other vehicle `e`:** on the shoulder at y = 3.2, starting at x = 100. It moves at 5 m/s or stands still, depending on the witness.
- **Approach:** the centres close within the 8 s horizon, and the closest centre distance is 3.2 m, inside the 5 m clearance.
- **Conditions:** fog with 60 m visibility on a dry road in daylight, so NRS_484B_600_1a is violated at 30 m/s.
- **Per witness:**
  - **permit:** `s` brakes at 2 m/s².
  - **blind:** masks `sig.warning_lamp`.
  - **branch_2:** adds a police officer governing the lane and indicating `proceed`.

## Why I finished
The gate returned OK on the first run.
