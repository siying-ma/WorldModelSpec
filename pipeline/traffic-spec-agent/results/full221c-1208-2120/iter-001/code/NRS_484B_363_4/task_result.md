# NRS_484B_363_4 — task result

**Final verdict: OK** (11 witnesses, composes nothing)

## Gate runs
0. Skeleton (uncounted): UNUSED_CLAIM for every claimed name, as expected.
1. VACUOUS — the leaves `dev_speed_limit_beacon d1` / `dev_governs d1 z` of exception (d)'s "no beacon
   governs z" moved no witness: every scene with a beacon also had exception (d)'s sign-conditions
   limb false. Added `branch_7` (violated): a flashing beacon governs the zone, class hours declared,
   and the sign's posted times do not cover the observation, so only the beacon's presence keeps (d)
   from lifting the duty.
2. OK.

## How the rule is written
- Class of s: `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- Applicability: `asm.school_session_day` ∧ `asm.school_operation_half_hour_period` (exceptions (a), (b):
  lifting where declared false, unknown where undeclared) ∧ ∃ travel region z (`st_travel_region`)
  that s occupies (`rel_occupies`), governed (`dev_governs`) by a `dev_zone_sign` of kind school or
  school_crossing, ∧ ¬(c) ∧ ¬(d), with
  - (c): some `dev_speed_limit_beacon` governs z ∧ `asm.pupils_in_class_hours` ∧ every beacon governing z
    is not flashing;
  - (d): no beacon governs z ∧ for every school/school_crossing zone sign governing z,
    `prim_conditions_hold(sign, s)` is false.
  z is one variable for the trigger and both exceptions, as the record states.
- Obligation: for every other road user b with `ru_aggregate b vehicle`, not `drv_motion_at_rest`
  (p.halt_speed_tolerance) and `rel_same_direction s b` (p.following_heading_tolerance),
  ¬`drv_interaction_draws_ahead_from_behind(s, b)`.

## Choices left open
None beyond the record: no narrowings of my own. The record's "operational" observable readings
(b8, b11) are the plan's and not restated. Each device kind is both the quantifier's kind and an
explicit kind atom (`dev_zone_sign d`, `dev_speed_limit_beacon d`), and `st_travel_region z` is conjoined
under the travel_region quantifier, so every claimed atom appears as a leaf.

## Witnesses
Two east-running lanes governed by a school zone sign (weekdays 07:00–16:00); s at 15 m/s passes b at
5 m/s in the next lane over four 1-s observations (s wholly behind b at k=0, b wholly behind s at k=3).
forbid/branch_2/branch_7 violated; permit/branch_5 compliant; idle (no sign), branch_1 (beacon dark),
branch_3 (sign times not in effect, 20:00), branch_4 (no session day), branch_6 (outside operation
period) not applicable; blind unknown with `dev.governs` masked (and the sign's governance unobserved).

## Why I finished
The gate returned OK; no doubt about the node's mapping remains that I could not settle.
