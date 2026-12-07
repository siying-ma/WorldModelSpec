# LVMC_11_52_040_A — task result

**Final verdict: OK** (8 witnesses, composes LVMC_11_52_070)

## Gate runs
1. `DECLARATION_MISMATCH`: `purposes [] ≠ ['standing_or_parking']`. The skeleton had left out the node's purpose, so I added `purposes := [.standingOrParking]`.
2. `VACUOUS`: obligation leaves 5–6 (`rel_occupies s e`, and the comparison inside the "at least one occupied lane carries an aligned direction" existential) did not change any witness's verdict. Where the rule applies, `s` occupies a roadway. So if the for-all-roadways clause is true, an occupied carrier with an observed, aligned direction already exists, and the existential is implied in three-valued logic. I removed the existential conjunct and wrote the reason in the header and the docstring.
3. `OK`.

## How the rule is written
- Class: `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- Applicability: `ru_subject s` ∧ ∃ roadway r. `rel_occupies s r` ∧ ¬`ruleApplies LVMC_11_52_070 {s↦s}`.
- Obligation: ¬`drv_motion_standing s [p.halt_speed_tolerance]` ∨ (∀ lane c. occupies → h·d ≥ p.parallel_parking_heading_tolerance) ∧ (∀ roadway c. occupies → h·d ≥ tol). Here h·d is the dot product of the normalised `kin_heading` x/y with the normalised `st_lane_direction` x/y.

## Choices left open
- **No narrowings declared.**
- **The existential is folded in.** The existential "at least one such region carries an observed direction" is not written separately, because it follows from the applicability and the roadway clause (see run 2).
- **Witness geometry:** the roadway record carries a direction (east, the direction of the half the car stands on) so that the `permit` witness can be decided. Core cannot tell "this carrier has no designated direction" from "its direction was not observed": both read unknown. On an ordinary two-way roadway whose record carries no direction, a correctly parallel-parked car is therefore **unknown**, not compliant. The record states this unknown ("unknown where a direction … is unobserved"), but it may not match the words "that carries a designated direction". I've recorded this as a doubt in `node_report.json`.

## Why I finished
The gate returned OK. The remaining doubt is recorded for review.
