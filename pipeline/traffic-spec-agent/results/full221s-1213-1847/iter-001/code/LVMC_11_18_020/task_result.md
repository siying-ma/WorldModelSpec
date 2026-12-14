# LVMC_11_18_020 — task result

**Final verdict: OK** (15 witnesses, 25 names, composes nothing)

## Gate runs
1. Skeleton (by mistake, before any edit): UNUSED_CLAIM, every claim. This run was not counted.
2. Skeleton again (an accidental duplicate): same result, not counted.
3. First full rule and 13 witnesses: **VACUOUS**. The leaves of the guard "no lane s occupies
   enters x" (`rel_occupies s c0`, `st_lane_enters c0 x`) in both the applicability and the
   obligation moved no witness. I added two witnesses:
   - `branch_10` (not_applicable): s's lane enters x but has no sign. A roadway segment beneath the
     lane also enters x and has the sign and the crosswalk. The lane is taken first, so the
     segment is no approach carrier.
   - `branch_11` (compliant): the lane is signed and its own crosswalk is empty. The segment beneath
     it is signed too, and a pedestrian is in the segment's crosswalk. Only the lane's crosswalk
     counts.
4. **OK**.

## How the rule is written
- Class: `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- Applicability:
  - `asm.within_city_limits`, and
  - some intersection x with an approach carrier c, and
  - a zone sign of kind `school_crossing` that is not an end sign and governs c, and
  - a crosswalk k marking c's entrance (`st_entrance_of k c`).
  - The approach carrier c is a lane s occupies that enters x. Any other travel region counts only
    where no lane s occupies enters x.
- Obligation: the same selection, made universal over every intersection, every approach carrier
  (both branches), every such sign and every crosswalk marking that carrier. For each:
  `¬(drv_position_enters_region s k ∧ ∃p ≠ s, class(p) ∧ rel_occupies p k ∧ onSide(p))`.
  - class(p) is any one of the six classes in c9.
  - onSide(p): some highway h with `st_on_way c h`, and either:
    - a one-way roadway w lies on h and s occupies it, or
    - some centre line l lies on h, and p's lateral bearing b does not pass the line's lateral
      offset o (`prim_region_lateral_offset s l`). That means b and o have strictly opposite
      signs, or |b| ≤ |o|.
  - All of onSide is wrapped in `definedWhen (one-way ∨ a centre line on h)`. So with neither
    recorded, the side is unknown.
- The concept `drv.position.enters_region` is called, not re-implemented.

## Choices the node left open
- "c lies on a one-way roadway": none of the claimed atoms relates a carrier to its roadway.
  I wrote it as a one-way roadway on the same way that s occupies. This is recorded as a doubt in
  `node_report.json`. No narrowing was declared, because c8 is a condition span.
- If the centre line's offset is exactly 0, "opposite sign" is read strictly.

## Witnesses
- `forbid`, `permit`, `idle`, `blind`, `branch_1` and `branch_2` follow the plan's narratives.
- Extra witnesses I added:
  - `branch_3` (violated): a one-way roadway, so a person on s's left is still on s's side.
  - `branch_4` (violated): the approach carrier is a roadway segment, with no lane.
  - `branch_5` to `branch_9` (violated): one witness for each other person class in c9.
  - `branch_10` and `branch_11`: the lane-first guard, described above.

## Why I finished
The gate returned OK. One doubt about c8 remains and is in `node_report.json`.
