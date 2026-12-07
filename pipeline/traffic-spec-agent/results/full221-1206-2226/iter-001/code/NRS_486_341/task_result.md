# NRS_486_341 — task result

**Final verdict: OK** (6 witnesses, 7 names, composes nothing).

## Gate runs
1. Skeletons unchanged → `UNUSED_CLAIM` (all claims; not counted against the budget).
2. Rule and witnesses written → `OK`.

## How the rule is written
- Class of `s` (k8): `ru_aggregate s "DEF-NRS-484A-130::motor_vehicle"`.
- Applicability (k6): `ru_subject s`.
- Obligation: for every road user `m` with `¬ same m s` (another vehicle) that is in the
  motorcycle aggregate (DEF-NRS-486-041::motorcycle) or the moped aggregate (DEF-NRS-486-038::moped)
  (k1) and occupies some `highway` region (k2/k3), and for every `lane` `L` that `m` occupies (k4):
  not (`rel_longitudinal_overlap s m > 0` and `drv_position_lateral_intrusion s L > p.lane_intrusion_tolerance`)
  (k7/k9, the operationalization).
- k1–k4 go in the obligation's antecedent, not in the applicability. That is where the record's
  obligation puts them, and it is what makes branch_1 (no two-wheeler in the scene) come out
  compliant rather than not applicable.
- Anchoring: `m` is tied to `s` through the overlap comparison. `L` is tied by `rel_occupies m L`
  and by the intrusion of `s` into `L`. `h` is tied by `rel_occupies m h`.

## Choices the node left open
- No narrowings were added beyond the record's own.
- k7 ("shall not drive", atoms rel.occupies and st.lane) is used only through the occupancy of the
  two-wheeler's lane. The record's obligation states no lane occupancy for `s`, so none was added.
  This is logged as a doubt in `node_report.json`.

## Witnesses
The highway runs x 0…200, y −1…8. Lane L is y 0…3.5 and lane L2 is y 3.5…7, both eastbound.
- **forbid:** the car is abreast of the motorcycle in L. Its reference point is inside L, so the
  intrusion is 0.9 m, against a tolerance of 0.3 m.
- **permit:** the car is in L2, with its side 1.0 m clear of L.
- **idle:** the subject is a bicycle.
- **blind:** same as forbid, with extent and overlap masked and occupancy stated explicitly.
- **branch_1:** the car is alone.
- **branch_2:** the car is about 11.6 m behind the motorcycle.

## Why I finished
The gate returned `OK` on the second run.
