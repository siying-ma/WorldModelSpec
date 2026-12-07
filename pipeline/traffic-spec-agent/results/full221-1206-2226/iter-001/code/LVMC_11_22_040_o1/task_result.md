# LVMC_11_22_040_o1 — task result

**Final verdict: OK** (gate run 1 of 6: "10 witnesses, 6 names, composes nothing").

## Gate runs
1. `OK`. This was the first and only run. Nothing changed after it.

## The rule
- Class of `s`: `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- Applicability: the subject's footprint overlaps some `sidewalk` region (`existsRegion sidewalk w (rel_occupies s w)`), **and not** (exception e1, `lifts_duty`, negated) the subject overlaps some `driveway_or_alley_entrance` region whose `st_driveway_or_alley_entrance_private` attribute is recorded true. If an entrance the subject overlaps has no recorded private attribute, the result is unknown.
- Obligation: `drv_motion_at_rest s` with `p.halt_speed_tolerance`.
- Case `within_sidewalk_area` (requires halt): `when` is the applicability and `shown` is the subject at rest. The skeleton had no `cases` field, so I added it from the record.

## Choices the node left open
- e1 refers to where the vehicle is (at a driveway), not to the selected sidewalk region. The obligation does not quantify over any region, so the exception appears only in the applicability.
- I declared no narrowings. "Permanent or temporary" adds no restriction, as the record says.

## Witnesses
These use a single street: roadway, sidewalk, and a driveway entrance crossing the sidewalk.
- `forbid`: the car drives at 5 m/s on the sidewalk, away from the driveway.
- `permit`: the same scene with the car at 0 m/s.
- `idle`: the car crosses the sidewalk at an entrance recorded private.
- `blind`: the `forbid` scene with `kin.speed` masked.
- `halt` / `drive` / `creep`: the same scene at 0, 5 and 1 m/s.
- `branch_1` (n/a): the car is on the roadway only.
- `branch_2` (violated): the car is moving across an entrance recorded **not** private.
- `branch_3` (n/a): a pedestrian is on the sidewalk, so the class does not hold.

## Why I finished
The gate returned `OK` on the first run. I have no open doubt. The ban on standing (span o2, "permit such vehicle to stand thereon") belongs to the sibling node, so this rule only judges motion.
