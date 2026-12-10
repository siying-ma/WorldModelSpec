# NRS_484B_477_1a — task result

**Final verdict: OK** (13 witnesses, 25 names, composes nothing).

## Gate runs
1. `WITNESS_FAIL` — `blind` was unknown for `sampling_gap:within`, not for the masked `kin.speed`.
   The long traces were sampled every 650 s; a 1200 s `within` window needs gaps ≤ 600 s.
   Changed: long traces sampled every 500 s, 0–1500 s (4 scenes); the moving control's alley was
   lengthened to 1600 m.
2. `VACUOUS` — the device exception was written twice (once under a stop sign, once under a
   signal head), so the mark/distance leaves of each copy were counted separately and half were
   never exercised. Changed: the carrier condition is written once, with the device (stop sign,
   or signal head showing red) quantified inside the carrier
   (∃d∃c[P(d,c) ∧ Q(c)] ≡ ∃c[(∃d P(d,c)) ∧ Q(c)]).
3. `OK`.

## How the rule is written
- Class: `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- Applicability: `ru_subject s`, some `alley` region `s` occupies, `asm.in_business_district`,
  `not asm.local_alley_ordinance` (c1 lifts_duty).
- Obligation: `not at_rest(s)` ∨ loading ∨ conflict ∨ police stop ∨ device stop, where
  - loading (c7/c8, meets_duty) = `sig_door_open s` within `p.commercial_loading_dwell_time` ahead
    (Core's `within` includes the judged observation) ∧ `sinceRise at_rest ≤ p.commercial_loading_dwell_time`;
  - conflict = another road user `o` in `s`'s path ahead with surface gap ≤ `p.queue_standstill_gap`,
    or whose centre approaches within `p.conflict_horizon` to a closest-approach distance below
    `p.conflict_clearance`;
  - police stop = a `human_direction` device (police_officer, stop) governing a `travel_region` `s` occupies;
  - device stop = a `travel_region` carrier `s` occupies, governed by a stop sign or a signal head
    showing circular_red / red_arrow(any direction) / flashing_red, entering an intersection `s`
    does not occupy, with `s` within `p.stop_point_tolerance` of a stop line or crosswalk marking
    that carrier's entrance, or of the intersection.
- `purposes := [.standingOrParking]` (the node's purpose).
- No narrowings declared.

## Choices the node left open
- The red_arrow indication is written as its four directions, one disjunct each (one leaf).
- The carrier of the device exception ranges over `travel_region` as the record names it, without
  the lane-first guard the `st.lane_enters` contract describes; the node does not claim `st.lane`,
  so the guard cannot be written. Recorded as a doubt in `node_report.json`.

## Witnesses
forbid, permit, idle, blind, the two purpose controls, and branch_1 … branch_7:
1. curb door open, but halt runs past the dwell → violated;
2. halted car 2 m ahead → compliant;
3. car approaching from behind → compliant;
4. police stop direction on the alley's roadway → compliant;
5. stop sign + stop line → compliant;
6. circular red + crosswalk → compliant;
7. stop sign, near the intersection → compliant.

## Why I finished
The gate returned OK on run 3 of 6.
