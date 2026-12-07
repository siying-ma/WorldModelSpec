# NRS_484B_213_2b — task result

**Final verdict: OK** (7 witnesses, 12 names, composes nothing)

## Gate runs
1. `CHECK_FAIL` — units: the scalar product velocity·(reference point − position) (m²/s) was compared with a zero in metres. Rewrote the test `vx·dx + vy·dy > 0` as `vx·dx > −(vy·dy)` so both sides carry the same unit, with no new literal.
2. `OK`.

## How it's written
- **Class (b1):** `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- **Applicability (b3 and b4):** `s` occupies no `one_way_roadway` (b4 is a `lifts_duty` exception, so it's negated in the applicability). And some region X is either of kind `intersection`, or of kind `railway_crossing` with `st_railway_crossing_kind X railroad`, such that one of these holds:
  - `s` occupies X, or
  - `st_region_geometry_distance s X ≤ 100 ft` and the velocity has a positive scalar product with the vector from `kin_position` to X's reference point (`st_region_geometry` x/y).
- **Obligation (b2):** there is no lane `l` that `s` occupies where `drv_motion_moves_against_carrier s l [p.halt_speed_tolerance, p.following_heading_tolerance]` holds.

## Choices left open
- **Approach test applies to both region kinds.** The record states the approach test once for "intersection or railroad grade crossing", so it applies the same way to both.
- **No narrowings declared.** I made no reading beyond the record's own narrowings.

## Witnesses
- The 6 planned witnesses are built as described in the witness file header.
- I added `branch_3` (violated): the subject in the opposing lane inside an intersection, past its reference point. Only the traversal raises the duty there, which exercises the intersection-occupancy leaf.
- `branch_2` likewise puts the subject past the railroad crossing's reference point, so only the occupancy leaf of the crossing raises the duty.

## Why I finished
The gate returned OK. No doubts remain about how the record maps the spans.
