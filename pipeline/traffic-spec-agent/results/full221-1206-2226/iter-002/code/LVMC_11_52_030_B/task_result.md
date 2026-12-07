# LVMC_11_52_030_B — task result

## Final verdict

**VACUOUS**: `obligation leaf 2: derived drv_motion_at_rest [s]`. This is a defect in the node, not in the witnesses. Details below.

## Gate runs

1. **VACUOUS**, on `drv_motion_at_rest` in the s7 exception. The rule and witnesses were written in one pass. All other checks passed: build, check, declarations, claims, anchoring and witness verdicts. I made no change after this run because the leaf cannot be exercised (see below). 1 of 6 runs used.

## The rule as written

- class of `s`: `ru_aggregate s "DEF-NRS-484A-320::vehicle"`
- applicability (s2, s3, s4): `∃ z : curb_zone. rel_occupies s z ∧ st_curb_zone_colour z yellow`
- obligation: `¬ drv_motion_standing(s; p.halt_speed_tolerance)` (s1), **or** the meets_duty exception (s7, s8). The exception is `ru_aggregate s "DEF-LVMC-11-02-140::taxicab" ∧ drv_motion_at_rest(s; p.halt_speed_tolerance) ∧ ∀ d : zone_sign. (dev_zone_sign_kind d parking_restricted ∧ ∃ r : travel_region. rel_occupies s r ∧ dev_governs d r) → prim_conditions_hold d s`.
- `purposes := [.standingOrParking]`; s5 and s6 stay as the record's residues; I added no narrowings.
- Witnesses: the eight planned ones, plus `branch_3`. In `branch_3` a trailer stands in the yellow zone during posted hours. A trailer is in the vehicle aggregate but excluded from the taxicab aggregate, so `branch_3` exercises the taxicab leaf. The gate accepted every witness's verdict.

## Why I finished — the node is wrong (span s7)

The s7 element claims `drv.motion.at_rest` for "to stop, stand, park". In this obligation that leaf can never decide a verdict:

1. **It is implied by the duty it sits beside.** The exception is joined with `.or` to `¬ drv_motion_standing`. The exception only matters where `drv_motion_standing` is true or unknown. Its contract makes it "at rest ∧ no door open", so wherever it holds, `drv_motion_at_rest` holds too. Wherever `at_rest` is unknown (speed unobserved), `standing` is unknown as well. Making `at_rest` true or false never moves a decided verdict.
2. **Under the run's reading, the exception is never true anyway.** `DEF-LVMC-11-02-140::taxicab` has no included class, and every motor-vehicle class is unresolved under it. So the exception is at best unknown and can never make a witness compliant. Its leaves can only move a verdict between violated and unknown. The record already says this: "the exception is decided only where its other conditions fail".

   The taxicab and `prim_conditions_hold` leaves can still be exercised through a false value: `branch_3` (trailer) and `branch_2` (outside posted hours). `at_rest` cannot, because it is never false where `standing` is true.

No faithful witness can exercise the leaf, and rule 3 forbids deleting a claimed atom. So the fix belongs in the plan.

**What the plan agent must change:** drop `drv.motion.at_rest` from the s7 element. The halt "to stop, stand, park" is already implied wherever the exception matters, because the duty is only breached by standing. The exception then reads: taxicab ∧ every parking_restricted zone sign governing a travel region s occupies has its conditions holding for s. Record "to stop, stand, park" in s7's justification as carried by the duty's standing reading (or as a residue). Nothing else in the node needs to change; the rest of the record coded cleanly.

## Choices the node left open

None beyond the record. Two notes on how I wrote it:
- The yellow-zone selection is written only in the applicability. The obligation doesn't refer back to that zone; the signs it reads are tied to s through `rel_occupies` on a travel region, as the s8 element states.
- I read "every such sign" (s8) as `forallDevice` over zone signs, guarded by kind parking_restricted and by governing a travel region s occupies, as the record states.
