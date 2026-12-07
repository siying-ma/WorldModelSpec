# NRS_484B_410_o2 — task result

**Final verdict: OK** (7 witnesses, 15 names, composes nothing)

## Gate runs
1. `OK` — first run, on the rule and witnesses as written below. No changes followed.

## The rule
- Class of `s`: `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- Applicability: `ru_subject s` ∧ ∃ highway `h`: `drv_position_enters_region s h` ∧ ¬(the s2 exception at the observation before the entry).
- s2 exception (lifts_duty, negated): `drv_motion_at_rest s [p.halt_speed_tolerance]` ∧ (∃ travel_region `r` overlapped by s, governed by a regulatory sign `d` with code no_parking / no_standing / no_stopping and `prim_conditions_hold d s`) ∨ (∃ curb_zone `z` overlapped by s with kind no_parking / no_stopping / fire_lane).
- Obligation (s7): no road user `o` other than `s` with `prim_closest_approach_within s o [p.conflict_horizon]` and `prim_closest_approach_distance s o [p.conflict_horizon] < p.conflict_clearance`.

## Choices the node left open
- **"At the previous observation."** The language has no previous-observation operator: `next` is deliberately left out, and there is no `prev` either. I wrote the exception as `since (rel_occupies s h) (¬rel_occupies s h ∧ Exc)`. This is Exc at the last observation before s's current stay in `h` began. At the observation of entry (s in `h` now and not at the observation before), it equals Exc at the previous observation, which is exactly what the record states. It is not a narrowing, so none is declared. It is explained in the rule header.
- No other reading was chosen, and `narrowings` is empty.

## Witnesses
- `forbid` (violated): s comes out of a driveway at 4 m/s and enters the highway at 3 s. A westbound vehicle at 15 m/s passes within about 0.97 m at about 1.52 s.
- `permit` (compliant): the same entry with no other road user.
- `idle` (not_applicable): s drives along inside the highway the whole time.
- `blind` (unknown): the forbid trace with `rel.occupies` masked.
- `branch_1` (not_applicable): s was standing in a no-parking curb zone on a side street (another highway region) just before entering the highway. This exercises the curb-zone part of the exception.
- `branch_2` (not_applicable): s was standing on the side street's roadway, governed by an unconditional no_parking sign. This exercises the sign / governs / conditions part.
- `branch_3` (violated): the same as branch_2 with no sign, so the exception does not hold and the duty applies.

## Why I finished
The gate returned `OK` on the first run. I left no doubt open, so there is no `node_report.json`.
