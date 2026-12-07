# NRS_484B_213_1 — task result

**Final verdict: OK** (gate run 1 of 6).

## Gate runs
1. `OK` — 14 witnesses, 16 names, composes nothing, 1 coder narrowing. Nothing changed after it.

## How the node is written
- **Class (d1):** `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- **Applicability (d2 + d3 + d4):**
  - There is some lane `l` that `s` occupies (`rel_occupies`) and moves against (`drv_motion_moves_against_carrier`, with `p.halt_speed_tolerance` and `p.following_heading_tolerance`).
  - `l` lies on a highway `h` (`st_on_way`). A lane `lo` also lies on `h`, and its normalised direction (`st_lane_direction` x/y) has a negative dot product with `l`'s.
  - The `st_lane_adjacency` "count" of `l` plus that of `lo` equals the literal two. It is written as `.lit (Units.ratio 2 1) .count`, because Units has no count constructor.
  - `s` occupies no `one_way_roadway`.
  - Some vehicle `v` (aggregate) is passed alongside by `s` (`drv_interaction_passes_alongside`, with `p.following_heading_tolerance` and `p.halt_speed_tolerance`).
  - The "left side" selection is factored as `leftSide l`.
- **Obligation (d5):**
  - (i) For every lane `s` occupies, `st_sight_distance` ≥ `kin_speed(s)` × `p.passing_sight_time`. Also `env_visibility` ≥ the same product.
  - (ii) For every road user `w` that is not `s`, and is either `rel_oncoming(s,w)` (with `p.oncoming_heading_tolerance`) or a vehicle-aggregate member, it is not the case that both of these hold:
    - `prim_closest_approach_within(s,w,p.passing_completion_time)`
    - `prim_closest_approach_distance` < `p.conflict_clearance`

## Choices the node left open
- **d5, "the sight distance at s's place":** read as the sight distance of every lane that `s`'s footprint overlaps at the judged observation, and every one of them must meet the bound. This is declared as a `reading` narrowing on d5. I did not re-select the full `leftSide` selection in the obligation, because the record's obligation speaks of "s's place", not of L'.
- **Witness traces:** each is a single observation, since the rule reads no history.

## Witnesses
- **Planned:** forbid, permit, idle, blind, branch_1 and branch_2, as planned.
- **Added, so that every leaf is exercised:**
  - branch_3 (violated): short sight distance in the opposing lane.
  - branch_4 (violated): an oncoming bicycle, so only the oncoming limb holds.
  - branch_5 (violated): a crossing vehicle that is not oncoming, so only the vehicle limb holds.
  - branch_6 (n/a): the subject is a bicycle.
  - branch_7 (n/a): the subject passes in its own lane while the passed vehicle is on the shoulder.
  - branch_8 (n/a): the lanes lie on a one-way roadway.
  - branch_9 (n/a): a single-lane highway the subject drives against, with a separate two-lane highway nearby. This exercises `st_on_way` and the direction product.
  - branch_10 (compliant): a short sight distance on the own lane that the subject has left.

## Why I finished
The gate returned OK. One doubt on d5 is recorded in `node_report.json`.
