# LVMC_11_52_180_C — task result

## Final verdict

**GATE_TIMEOUT.** All 9 witnesses pass, and the gate found no defect in the rule or the witnesses.
The adequacy check cannot finish within the gate's 1800 s deadline. A violated witness of this
rule needs at least 36,001 scenes, so the timeout follows from the node and the step parameter. No
edit to the two files fixes it.

## Gate runs

| # | launch | verdict | what changed after it |
|---|--------|---------|------------------------|
| 1–2 | previous | (not recorded in this launch) | rule and witnesses written by the previous launch |
| 3 | previous | GATE_TIMEOUT: witness phase 1192 s (7/7 passed), adequacy stopped after 608 s | dense traces shortened, `blind` made sparse, `move` drives off later (below) |
| 4 | this | GATE_TIMEOUT: witness phase 634 s (9/9 passed, slowest `purpose_standing_or_parking_halt` 109.1 s), adequacy stopped after 1166 s; 4 leaves × {true, false} × 8 decided witnesses | none: no change to the files can make it finish (see below) |

Changes after run 3 (witness file only; the rule is unchanged):
- The dense traces (`forbid`, `purpose_standing_or_parking_halt`, `purpose_standing_or_parking_move`)
  now record from t = 9 min to t = 40 min every 50 ms: 37,201 scenes instead of 48,001. The car has
  stood since t = 0. The node's narrowing counts history before the recording as not parked, so
  the least sampled standing time at 40 min is 31 min, one minute over the limit.
- `blind` is sparse (one scene a minute, 0–40 min). Masked occupancy leaves the applicability
  undecided at every observation whatever the sampling.
- The `move` car drives off at t = 35 min (26 min standing in the recording, never over the limit)
  and is at x = 920 m in the alley at 40 min. Fewer of its scenes have to be built one by one.
- The judged window of the dense witnesses is t ∈ [39 min 59 s, 40 min].

## The rule (unchanged from the previous launch, accepted by every static check)

- Class of `s`: `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- Applicability (s3): `drv_motion_standing s [p.halt_speed_tolerance]` ∧ ∃ region of kind `alley`
  `a` with `rel_occupies s a`. s2 is the node's residue.
- Obligation (s4): `¬ durationWithin (1 h) (.param p.heading_since_step_carla_scene_graph)
  (standing ∧ on some alley) gt (30 min)`. Both literals are written through `Units`. The step is
  the reviewed parameter, and the comparison is strict, as the record states.
- `purposes := [.standingOrParking]`, `narrowings := []`. I chose no reading of my own: the node
  states each span's writing exactly.

## Choices the node left open

- Witness geometry only: a 4000 m × 6 m alley (region 10) and a roadway clear of it (region 20).
  Track 1 is a motor vehicle with its doors closed (`doorsOpen = some []`), standing at (20, 0).
- The dense recording starts at 9 min, not at 0 (see above). The narratives' instants (rest from
  t = 0, judged at t = 40 min) are kept.
- Branch witnesses `branch_1` (standing on a roadway, no alley), `branch_2` (a pedestrian standing
  in the alley) and `branch_3` (a car driving along the alley) each expect `not_applicable` and
  exercise the class and applicability leaves on cheap traces.

## Why I finished

The timeout is structural:

1. **Violated needs at least 36,001 scenes.** `durationWithin` counts a cell toward the lower bound
   only when it is no longer than the step bound (50 ms, the reviewed
   `p.heading_since_step_carla_scene_graph`). "Greater than thirty minutes" is therefore decided true
   only after more than 36,000 consecutive cells of 50 ms with the car standing in the alley.
2. **There are three such witnesses.** `forbid` and `purpose_standing_or_parking_halt` expect
   `violated`. `purpose_standing_or_parking_move` must have the same instants as `halt` for the
   purpose controls (`sameExternal`), so it is just as dense.
3. **Cost.** The gate spends about 2.9 ms per scene per evaluation: about 100–110 s for each dense
   witness at 37,201 scenes, close to linear (140.5 s at 48,001). In run 4 the witness phase took
   634 s. The adequacy check then needs 4 leaves × 2 replacements × 3 dense witnesses = 24 dense
   evaluations, roughly 2400 s, while only 1166 s remained. At the 36,001-scene floor the saving is
   about 3%, so another run would time out too. I kept the last two gate runs unused.

**What must change, outside my two files (for the operator or planning):**
- Either the gate's deadline or adequacy evaluation must allow sampled-duration rules whose bound is
  long against the acquisition step (30 min at 50 ms). Possible fixes: a longer deadline for nodes
  that read `durationWithin`, or stopping each leaf's adequacy check at the first witness that moves.
  In run 4, a cheap witness moved every leaf except the obligation's.
- Or the plan must accept that this node's forbid/halt witnesses are this large. Nothing in the
  record is wrong as a reading of the law: the reading, the literals and the reviewed step are
  correct, and the rule and witnesses pass every check that completes.
