# NRS_484B_450_1k — task result

**Final verdict: OK** (18 witnesses, 29 names, composes nothing).

## Gate runs
1. Skeleton baseline (not counted): DECLARATION_MISMATCH — purposes and the `requiredBy halt` rule-set
   operator missing. Expected: the skeleton is just a placeholder.
2. First counted run: **OK**. It also printed "reported, not judged: 5 witness(es) not decided with the run's
   library as the rule-set members". That is information about how `requiredBy halt s` behaves against
   the run's real library. The witnesses themselves use the witness-set rule `flaggerRule` as their members.

## How the rule is written
- Class: `ru_aggregate s DEF-NRS-484A-320::vehicle`.
- Applicability:
  - `ru_subject s`.
  - Some obstruction `o` lies on (`st_on_way`) a highway that `s` occupies.
  - Some travel region `c` that `s` occupies has `prim_region_gap_along s o c = 0`.
  - p2: `st_region_geometry_distance s o < p.free_passage_width`, and some road edge `e` sits on the side opposite `o`, with `st_region_geometry_distance s e < p.free_passage_width`.
- Obligation:
  - The duty: not `drv_motion_at_rest` and not `drv_motion_standing`.
  - Each exception is joined to the duty with `or` (all of them are meets_duty):
    - s4: a traffic user other than `s` is either:
      - in `s`'s path ahead with `rel_surface_gap` ≤ p.queue_standstill_gap, or
      - closing on `s` within p.conflict_horizon to a closest-approach distance below p.conflict_clearance.
    - s5: `requiredBy halt s`.
    - s6: a human direction with role police_officer and indication stop governs a travel region that `s` occupies.
    - s7: either of these:
      - `drv_position_halted_short_of_entrance_mark s c x`, while a stop sign or a red-showing signal head governs `c`;
      - a railway signal or gate whose lights are flashing, or whose gate is lowering or down, governs a travel region that `s` occupies.
- `purposes := [.standingOrParking]`.

## Choices the node left open
- **"Sign opposite to o's":** I wrote it as two sign pairings joined by `or`: o left and e right, or o right and e left. This says the same as the record and also makes o's offset non-zero. It is not a narrowing, so `narrowings` is empty.
- **"red_arrow of any direction":** written as one disjunct per arrow direction: left, right, straight and u_turn.

## Witnesses
- **Planned scenarios:** forbid, permit, idle, blind, the two purpose controls, and branch_1, branch_2 and branch_3.
- **Branches I added:**
  - branch_4: closing vehicle (conflict exception).
  - branch_5: a flagger's stop that a set rule requires (s5).
  - branch_6: stop sign, halted at the stop line.
  - branch_7: red signal, halted at the stop line.
  - branch_8: railway lights flashing.
  - branch_9: railway gate down.
  - branch_10: stop sign governs the lane but `s` is far from the line, so the rule is violated.
  - branch_11: `s` is not abreast of the excavation (not applicable).
  - branch_12: the excavation is farther than the free-passage width (not applicable).
- **Set members:** every witness carries `setMembers := [flaggerRule]`, so `requiredBy` is decided (false) wherever no flagger is present.

## Why I finished
The gate returned OK on the first counted run. No doubt about the node's mapping is left open, so there is no `node_report.json`.
