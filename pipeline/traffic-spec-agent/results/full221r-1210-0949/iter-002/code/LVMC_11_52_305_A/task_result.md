# LVMC_11_52_305_A — task result

**Final verdict: OK** (14 witnesses, 16 names, composes nothing)

## Gate runs
1. **OK**: first full version of the rule and the 14 witnesses.
2. **OK**: after adding the span-by-span notes to the rule's header comment (comment only).

## The rule
- **Class:** commercial_vehicle aggregate ∨ trailer aggregate ∨ (ru_vehicle_combination ∧ vehicle aggregate DEF-NRS-484A-320). The vehicle aggregate is claimed in p11 and joined to the combination.
- **Applicability:** ru_subject ∧ (length ≥ 24 ft ∨ unladen mass > 8000 lb) ∧ occupies a highway ∧ within city limits ∧ (residence district ∨ adjacent to a public school or park) ∧ ¬(a parking_permitted regulatory sign whose conditions hold for s governs a travel region s occupies) ∧ ¬(commercial vehicle ∧ ((at rest ∧ a door open ∧ sinceRise(at_rest) ≤ p.commercial_loading_dwell_time) ∨ fact.essential_work_nearby)).
- **Obligation:** ¬drv_motion_standing(s, p.halt_speed_tolerance).
- **Purposes:** `[.standingOrParking]`, as the node declares.

## Choices the node left open
- **p17:** "time since the vehicle came to rest" is written as `Term.sinceRise atRest`, which is the convention's wording. The gate accepted this as the use of the claimed kin.time.
- **Door open (p16):** written as the side-less `sig_door_open [s]`, meaning any door, which matches "either side".
- **Narrowings:** none.

## Witnesses
These are the planned witnesses plus branch_4 to branch_8:
- **branch_4:** the school or park limb of the place.
- **branch_5:** weight alone decides.
- **branch_6:** a parking_permitted sign.
- **branch_7:** a truck outside the class.
- **branch_8:** the dwell time has been exceeded.

## Doubts (also in node_report.json)
- **p17:** standing excludes door-open halts. So once the loading dwell has passed, a commercial vehicle at rest with its door open is compliant, not violated. The law's "but only for that period" can never produce a violation under the record's obligation.
- **p10:** under the reading, the trailer aggregate has no included class. So a standalone trailer always gets an unknown verdict.

## Why I finished
The gate returned OK. The rule writes the node as mapped. The remaining doubts concern the record's own reading, so they go to review rather than into the rule.
