# NRS_484B_560_7b_o2 — task result

**Final verdict: OK** (9 witnesses, 12 names, composes nothing)

## Gate runs
1. `VACUOUS` — the applicability leaf `rel_occupies s x` (footprint on the crossing) decided no
   witness: in every scene where s was on the crossing, the ground distance (0 m) already
   satisfied the queue-reach disjunct. Added witness `branch_2`.
2. `WITNESS_FAIL` — `branch_2` gave the crossing no boundary, so distance was unknown. The adapter
   rejects this: where occupancy is observed, every structure needs a boundary.
3. `WITNESS_FAIL` — `branch_2` then removed s's extent instead. The adapter rejects this too:
   where occupancy is observed, the track needs a footprint.
4. `OK` — `branch_2` uses ordinary geometry and a manifest that leaves `st.region_geometry`
   unobserved, which is the contract's "source that observes occupancy without geometry". There,
   occupancy alone places s at the crossing.

## How the rule is written
- Class (c2): `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- c6 (trigger): there is a `railway_crossing` region `x` whose `st_railway_crossing_kind` is
  `railroad`, and either `rel_occupies s x` holds or `st_region_geometry_distance s x ≤
  p.crossing_queue_reach`.
- c5 (applicability part): there is a `human_direction` device `d` with role `police_officer`,
  where `dev_governs d r` holds for some `travel_region` `r` and `rel_occupies s r` holds. The
  indication can be anything.
- c5 (obligation): `holdsFor .time p.immediate_stop_window "s" (the same officer formula with
  indication stop)` implies `drv_motion_at_rest s [p.halt_speed_tolerance]`. Proceed, slow and turn
  indications are not checked; this is the record's narrowing, so I did not restate it.
- Case `officer_directs_stop` (requires halt): `when` = the held stop direction, `shown` = at rest.
- No narrowings of my own. I left no choice open beyond the record's.

## Witnesses
- Setup: an eastbound lane at x −100..100 m, y ±2 m. A railroad crossing at x 0..10 m. A police
  officer governs the lane. Each trace has 21 observations, 0.5 s apart, and `window` covers
  0–10 s.
- `forbid`: s keeps driving at 5 m/s.
- `permit`: s brakes to rest by 2.5 s.
- `idle`: no officer.
- `blind`: `dev.human_direction` is masked.
- `branch_1`: the officer's indication is proceed.
- `branch_2`: occupancy alone, with geometry unobserved.
- `stop_*`: the halt, drive and creep witnesses use the same external situation. s is at
  x = −15 m and moves at 0, 5 and 0.5 m/s.

## Why I finished
The gate returned OK.
