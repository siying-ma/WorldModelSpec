# NRS_484B_560_7a — task result

**Final verdict: OK** (6 witnesses, 13 names, composes nothing)

## Gate runs
0. (uncounted, ×2) On the skeletons: UNUSED_CLAIM. Expected, since the skeletons had no formulas yet. I started the second run by mistake.
1. VACUOUS: the "occupies a railroad track" disjunct of the applicability, and the "on a crossing or track" disjunct inside the `since` of the obligation, decided no witness.
   - What I changed: I removed both. The applicability is now `onCrossing ∨ ∃ railroad track t, since (trackBehindShort s t) (rel_occupies s t)`. The obligation restates the same track selection. That selection also means "not completely crossed", so the separate `notCrossed` conjunct is gone.
2. OK.

## Rule
- **Class:** `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- **`onCrossing`:** s occupies a railway_crossing whose kind is railroad.
- **`trackBehindShort s t`:** some travel_region c that s occupies has `prim_region_offset_along s t c < 0` and `prim_region_gap_along s t c < 15 ft`. The 15 ft is written as `Units.feet 15`. Using an existential over carriers means complete crossing must hold along every carrier.
- **`crossingTrack s t`:** `st_railway_track_kind t railroad ∧ since (trackBehindShort s t) (rel_occupies s t)`.
- **Obligation:** `¬(at_rest(p.halt_speed_tolerance) ∧ cause ∧ ∃ railway_track t. crossingTrack s t)`.
- **`cause`:** either some road user r ≠ s with `drv_interaction_in_path_ahead s r` and `rel_surface_gap s r ≤ p.queue_standstill_gap`, or `ru_disabled s`.

## Choices the node left open
- **`rel_surface_gap` component:** read as the distance, using the two-argument form.
- **`since` instead of an explicit "earlier observation":** occupying t now counts as the start of crossing it. This is how the record says "s's footprint has overlapped at an earlier observation, … at every observation since".
- **No narrowings declared.** The disjuncts I dropped after run 1 only change verdicts on traces where the vehicle reverses onto the track. I recorded this as a doubt on g4 in `node_report.json`. There is a second doubt there, on g5: a roadway with no direction under a lane could make the carrier reading unknown, and the record claims no lane guard.

## Witnesses
- **Layout:** an eastbound lane; a railroad track at x∈[0,2]; a railroad crossing at x∈[-1,3]; cars 4 m × 2 m.
- **forbid:** s crosses, then stops with its rear 2 m past the rail; a stopped car is 2 m ahead. Expected violated.
- **permit:** s stops only once its rear is 6 m past the rail, which is more than 4.572 m. Expected compliant.
- **idle:** a lane with no railway. Expected not applicable.
- **blind:** forbid with `rel.occupies` masked. Expected unknown.
- **branch_1:** s is disabled and at rest on the track. Expected violated.
- **branch_2:** s is at rest on the crossing, short of the rail, not disabled, with nothing ahead. Expected compliant.
- **Window:** every witness sets `window := (0, 2000)`.

## Why I finished
The gate returned OK on the second counted run. The remaining doubts are in `node_report.json`.
