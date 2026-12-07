# LVMC_11_43_010_C1 — task result

**Final verdict: OK** (6 witnesses, 7 names, composes nothing), after 4 of 6 gate runs.

## Gate runs
1. `BARE_LITERAL`: I had written c7's "ordinal 1" as `st_lane_adjacency_ordinal l = 1 (count)`. The node declares no literals.
   Fix: I rewrote "not the leftmost lane" with the same claimed atom st.lane_adjacency, as a lane `l` that has a
   same-direction lane `n` on its left (`st_lane_adjacency l "left" n`). The contract says this pair is false on
   the left of a lane of ordinal 1, and a recorded left neighbour decides it. So "ordinal 1" and "no left
   neighbour" mean the same thing.
2. `VACUOUS`: the applicability leaf `rel_occupies s r` (in the intention's history) did nothing in any witness,
   because every scene declared int.exit. Fix: I added two witnesses. `branch_1` (violated) declares the
   intention only while s is on r. `branch_2` (not_applicable) declares it only before the entry.
3. `WITNESS_FAIL`: `branch_2` came out unknown (`intention_missing`) because a scene without a declaration
   leaves the intention unknown. Fix: those scenes now declare int.exit false explicitly.
4. `OK`.

## Choices the node left open
- **History from the latest entry to the exit (c5, c7).** I wrote this as a `since` over the run of observations
  at which s occupies r (`rel_occupies`) or leaves it (`drv_position_leaves_region`), ending at the exit being
  judged. The entry concept is not claimed by the node. Rebuilding it from `rel_occupies` would copy an accepted
  concept body, so I didn't use it to mark the onset. Because of this, the run matches "from the latest entry"
  except in one case: s leaves r and re-enters it exactly one observation later. That case is recorded as a
  doubt.
- **c5:** int.exit of s at r is read at some observation of that stretch, up to and including the exit. It is
  only ever read in the past.
- **c7:** at every observation of the stretch where s is on r, s overlaps no lane (kind `lane`, refinements
  included) that has a left neighbour. This uses the neighbour form of ordinal 1 described under run 1.
- **c8:** the exit is `drv_position_leaves_region s r`. The heading condition is
  `drv_motion_heading_change_since_entry s r [p.heading_since_step_carla_scene_graph] ≥ p.turn_heading_min`.
- **Obligation:** it repeats the applicability's full selection of r (leaves, turn, intention) and requires the
  duty for every roundabout selected (`forallRegion … implies`).
- **No narrowings declared.** The c7 reading is the record's own.

## Witnesses
Roundabout r is x∈[0,40], y∈[0,20]. Lane l1 (ordinal 1/2) is y∈[10,20] and lane l2 (ordinal 2/2) is y∈[0,10];
both run east. Scenes are 50 ms apart (24 scenes). s enters r at k=1 and leaves it at k=22. In the turning
traces the yaw rate is 90 deg/s for 20 intervals, giving a net 90 deg to the left. The straight trace has a yaw
rate of 0.
- forbid: in l2, violated.
- permit: in l1, compliant.
- idle: straight, not applicable.
- blind: kin.yaw_rate masked, unknown.
- branch_1: intent declared only mid-stretch, violated.
- branch_2: intent declared only before entry, not applicable.

## Why I finished
The gate returned OK. The two open points are recorded in `node_report.json`.
