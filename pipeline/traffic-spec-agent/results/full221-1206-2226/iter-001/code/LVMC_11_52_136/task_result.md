# LVMC_11_52_136 — task result

**Final verdict: OK** (7 witnesses, 6 names, composes nothing)

## Gate runs
1. `UNUSED_CLAIM ru_subject` — the claimed `ru.subject` was not written in any formula. Added
   `ru_subject s` to the class of `s`, conjoined with the aggregate.
2. `OK`.

## Rule
- Class of `s`: `ru_subject s ∧ ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- Applicability (q4): `∃ a : parking_space, st_parking_space_designation a access_aisle ∧ rel_occupies s a`.
- Obligation (q2): `¬ drv_motion_standing s [p.halt_speed_tolerance]`, checked at every observation.
  The obligation names no region, so there is no region selection to repeat (rule 3c).
- Purposes: `[.standingOrParking]`, as the node declares.

## Choices the node left open
- None beyond the record. I declared no narrowings. `ru.subject` goes in the binder class because
  it is the only formula that is about the subject itself.

## Witnesses
- The scene has an access aisle at x∈[0,2.5], y∈[0,5]. A disabled space sits beside it and a
  general space lies apart at x∈[10,13]. The subject is a motor vehicle, half-extent 2 × 0.9 m.
- Scenes are 3 instants, 100 ms apart:
  - `forbid` and `purpose_…_halt`: at rest in the aisle with its doors closed.
  - `permit`: at rest in the aisle with the curb-side door open.
  - `idle`: at rest in the general space.
  - `blind`: at rest in the aisle with the door state unobserved, and `sig.door_open` masked.
  - `branch_1` and `purpose_…_move`: driving north at 5 m/s across the aisle with doors closed.

## Why I finished
The gate returned OK, and I have no doubt left open.
