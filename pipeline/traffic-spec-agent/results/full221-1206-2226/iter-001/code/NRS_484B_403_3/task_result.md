# NRS_484B_403_3 — task result

**Final verdict: OK** (10 witnesses, composes nothing).

## Gate runs
1. Skeleton, unchanged (not counted): `UNUSED_CLAIM` on every claimed name. Expected, since nothing was written yet.
2. Rule and witnesses written: **OK**. Nothing changed after it.

## How the rule is written
- Class: `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- Act (s2): `drv_motion_turns_to_opposite_direction s` with `[p.u_turn_window, p.u_turn_heading_min]`. It is judged once, at recognition (`rises`).
- Under way: `|kin_yaw_rate s| > p.yaw_rate_resolution`. Then:
  - some_moment φ = `onceWithin time p.u_turn_window s (U ∧ φ)`
  - throughout φ = `¬ onceWithin time p.u_turn_window s (U ∧ ¬φ)`
- Obligation: `rises(turn) → ¬ some_moment(∃ highway h. occupies s h)`.
- Applicability: `asm.in_business_district ∧ ¬(turn ∧ (s4 ∨ s5∧s6))`, where:
  - s4 = throughout(∃ intersection i. occupies s i).
  - s5∧s6 = `∃ highway h. throughout(occupies s h ∧ ∃ median m. on_way m h) ∧ some_moment(∃ median o. on_way o h ∧ opening o ∧ occupies s o)`.

## Choices the node left open
- **Which highway s5 and s6 read.** One highway `h` serves both. It is bound outside the two temporal readings, so it is "the same highway h of s5", as the record says.
- **The exceptions are conjoined with the act concept** (`turn ∧ …`). Without this, the throughout form `¬onceWithin(U ∧ ¬φ)` is vacuously true whenever no turn is under way. The rule would then never be engaged on straight travel, and `permit` could not be compliant. Reading the exception as being about the turn ("except at an intersection" says where the U-turn is made) fixes this. This is not declared as a narrowing because exception spans may not be narrowed. It is recorded as a doubt in `node_report.json`.
- **Witness windows.** The not_applicable witnesses (`occasion_s4_outside`, `occasion_s5_outside`, `occasion_s6`) set `window` to 15–20 s. Over that stretch the turn has been recognized and still holds. Before the turn, with the exception conjoined to the act, the rule is engaged and compliant.
- No narrowings were declared.

## Witness geometry
- There is one car, sampled once per second over 21 instants.
- The U-turn turns at 15 deg/s for 12 s (180°) on an 8 m-radius left circle. The heading change reaches the 135° band at the 9th turning instant.
- Region layout per witness:
  - `occasion_s4`: an intersection the car overlaps only in the last part of the turn.
  - `occasion_s4_outside`: the intersection covers the whole turn.
  - `occasion_s5`: two highways. The median (opening set) lies only on the first, and the car leaves it after the 5th turning instant.
  - `occasion_s5_outside`: one median with its opening set.
  - `occasion_s6`: the median is split, and only its middle segment has the opening set.
  - `occasion_s6_outside`: the car crosses the opening heading north with yaw 0, then turns at y ≥ 18 m, clear of any median.

## Why I finished
The gate returned OK on the first counted run. One doubt (s4/s5/s6: the act conjunct in the exception) is recorded in `node_report.json`.
