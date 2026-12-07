# NRS_484B_400_2b — task result

**Final verdict: OK** (10 witnesses, 12 names, composes nothing)

## Gate runs
1. `UNUSED_CLAIM drv_position_enters_region` — the record claims the entry for t3, but I had only reached it indirectly through `heading_change_since_entry`. I added t3 as its own conjunct, `since (occupies(s,x) ∨ leaves_region(s,x)) (enters_region(s,x))`: the latest entry into x, with the footprint in x at every observation since then.
2. `VACUOUS` on the obligation's `st_on_way` leaves (x/h, d/h, w/h) — with one intersection, the obligation's repeated two-directional check (rule 3c) can never decide a verdict. I added `branch_5` and `branch_6` (both compliant). In each, s leaves a second, overlapping intersection 4 at the same moment, after a declared left turn, onto a lane that runs into 4. Intersection 4 lies on a highway with a median (branch_5) or a one-way roadway (branch_6), so it is excluded from the duty.
3. `OK`.

(Separately, one shell call was refused by the hook because it was not the exact gate command; the gate did not run for it.)

## The rule
- Class: `ru_aggregate(s, "DEF-NRS-484A-320::vehicle")`.
- Selection of x, used in the applicability (`existsRegion intersection x`) and repeated whole in the obligation (`forallRegion intersection x (selected → …)`), as rule 3c requires. It is the conjunction of:
  - `leaves_region(s,x)`;
  - t3: as above;
  - t1: `since (occ ∨ leaves) (occ ∧ intent int.left_turn s x)`, which reads the declaration in the past only, during the current stay;
  - the left turn: `heading_change_since_entry(s,x)[p.heading_since_step_carla_scene_graph] ≥ p.turn_heading_min`;
  - c1: every highway h with `st_on_way(x,h)` has no `median_or_divider` and no `one_way_roadway` lying on it.
- Obligation: s occupies no `lane` l with `st_lane_enters(l, x)`.
- No narrowings were declared: every span is written as the record maps it.

## Choices the node left open
- **How t3 is written:** as a separate `since` conjunct, as described in gate run 1.
- **Extra witnesses I added:**
  - branch_2: the highway carries a median → not applicable.
  - branch_3: no left turn declared → not applicable.
  - branch_4: a left turn declared but s crosses straight → not applicable.
  - branch_5 and branch_6: as described in gate run 2. Their geometry is deliberately artificial: intersection 4 has the same square as intersection 3, and lane 13 lies over lane 12. This was the only way to exercise the obligation's repeated selection of x.
- **Witness sampling:** a scene every 50 ms, matching the step parameter. The yaw rate is 90 deg/s, with a distinct heading at every yawing scene so it passes the trace check of heading against yaw rate. The heading change at leaving is 90°, against a bound of 45°.

## Why I finished
The gate returned OK, and I found nothing wrong with the node.
