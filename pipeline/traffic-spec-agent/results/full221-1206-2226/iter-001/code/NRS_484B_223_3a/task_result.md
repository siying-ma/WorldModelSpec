# NRS_484B_223_3a — task result

**Final verdict: OK** (5 witnesses, 5 names, composes nothing)

## Gate runs
1. Skeleton, unchanged (not counted, run three times by mistake, all uncounted): `UNUSED_CLAIM`, as expected for the placeholders.
2. Rule and witnesses written: **OK**. Nothing changed after it.

## The rule
- Class of `s` (e3): `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- Applicability (e1 + e4): `rises (not (existsRegion centre_turn_lane r (rel_occupies s r)))`. The stay in the centre turn lanes is judged at the observation where it ends: the subject overlaps no centre turn lane here and overlapped one at the observation before. Passing from one segment of the lane to an adjoining one ends no stay. `r` is anchored by `rel_occupies`.
- Obligation (e5): `within .time p.left_turn_completion_time s (drv_motion_heading_change_since_entry_into_kind(s, centre_turn_lane; p.heading_since_step_carla_scene_graph) >= p.turn_heading_min)`. The window ahead includes the observation of leaving. So it covers both a turn onto the highway made inside the lane and a turn from the highway completed after leaving the lane.

## Choices left open
- None beyond the record's own narrowings, so no narrowing was added. The step bound is the reviewed `p.heading_since_step_carla_scene_graph`, as required.

## Witnesses
- The scenes are 50 ms apart and the yaw rate is observed in every one. Wherever the yaw rate is non-zero, the heading vector changes, as TraceLint requires.
- **forbid** (violated): the car passes a slower car through the centre lane with zero yaw. The trace runs past the 6 s window after it leaves the lane.
- **permit** (compliant): the car halts in the centre lane, then turns left at 30°/s into a north driveway. It leaves the lane at about 22° and reaches 45° within about 1 s of leaving.
- **idle** (not applicable): the car stays in the eastbound lane.
- **blind** (unknown): same as forbid, with `kin.yaw_rate` masked and also missing from k=11 on.
- **branch_1** (compliant): the car comes out of a south driveway and makes a 90° left turn inside the centre lane. It then merges into the westbound lane, so the bound already holds when it leaves.

## Why I finished
The gate returned OK on the first counted run. Every claim is used, every witness reaches its planned verdict, and I have no remaining doubt about how the record maps the spans.
