# NRS_484B_363_1 — task result

**Final verdict: OK** (9 witnesses, 12 names, composes nothing).

## Gate runs
1. `UNUSED_CLAIM ru_subject` — the claimed `ru.subject` (span s1) was not written in any formula.
   I added `.atom "ru_subject" [s]` as a conjunct of the applicability.
2. `OK`.

## How the rule is written
- Class of `s`: `ru_aggregate s "DEF-NRS-484A-130::motor_vehicle"`.
- Applicability: `ru_subject s ∧ ∃ travel_region r, ∃ zone_sign z:` z's kind is `school`, z is not an
  end sign, `dev_governs z r`, `rel_occupies s r`, and none of the exceptions holds:
  - (a) `¬asm.school_session_day` and (b) `¬asm.school_operation_half_hour_period`. Each is negated, so the
    applicability includes the declared assumption.
  - (c) some `speed_limit_beacon` b governs r ∧ `asm.pupils_in_class_hours` ∧ every beacon governing r
    is not flashing.
  - (d) no beacon governs r ∧ `¬prim_conditions_hold z s`.
  The exceptions sit inside the r/z quantifiers, as the record's applicability says.
- Obligation: `kin_speed s ≤ Units.mph 15` (m/s). This is violated only when the speed is strictly above the limit ("in excess of").

## Choices the node left open
- Where to put `ru_subject`: I made it a conjunct of the applicability. No other choice was needed, and I declared no narrowings.

## Witnesses
They all use one eastbound lane (region 10). A school zone sign (device 20) governs it, with a legend of Mon–Fri 07:00–17:00. The civil time is Monday 08:00, or 20:00 for branch_3. A beacon (device 30) appears where the narrative calls for one. Speeds are 13 m/s (fast) or 4 m/s (slow).
- forbid / blind / branch_2 (flashing beacon) are fast with every assumption true.
- permit is slow.
- idle has no zone sign.
- branch_1: the beacon is not flashing (exception c).
- branch_3: 20:00, outside the sign's window (exception d).
- branch_4: session day declared false.
- branch_5: operating period declared false.

## Why I finished
The gate returned OK on run 2 of 6, and I have no open doubt about the node's mapping.
