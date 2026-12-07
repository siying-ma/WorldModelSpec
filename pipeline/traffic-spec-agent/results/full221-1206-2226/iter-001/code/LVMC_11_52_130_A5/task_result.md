# LVMC_11_52_130_A5 — task result

**Final verdict: OK** (17 witnesses, 29 names, composes nothing).

## Gate runs
1. `BUILD_FAIL` — I had given `Term.measure` a third (params) argument, which it does not take. I removed it in the rule (`st_region_geometry_distance`, `rel_surface_gap`) and in the witness member rule (`rel_centre_distance`).
2. `OK` — the gate also printed: "reported, not judged: 6 witness(es) not decided with the run's library as the rule-set members". This is information only; each witness carries its own `setMembers`.

## How the rule is written
- **Class (a3):** `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- **a1:** `ru_subject s` is a conjunct of the applicability.
- **Obligation (a2):** `¬drv_motion_at_rest(s) ∧ ¬drv_motion_standing(s)`, both with `p.halt_speed_tolerance`. It is violated wherever the subject is at rest.
- **Place (p1+p2):** this is one formula, as the record states it:
  - some `obstruction` region `o` of kind `sidewalk_elevator_or_chute`;
  - `st_region_geometry_distance(s,o) ≤ p.curbside_frontage_reach`;
  - some `travel_region` `c` that `s` occupies with `prim_region_gap_along(s,o,c) ≤ 5 ft` (written `Units.feet 5`).
  
  The "in front of" case of p1 is the zero gap, so the five-foot bound of p2 already includes it.
- **a4:** some user `u ≠ s` that:
  - is in `DEF-NRS-484A-285::traffic`;
  - occupies a `highway` region;
  - satisfies `drv_interaction_in_path_ahead(s,u)`;
  - is at `rel_surface_gap(s,u)` (the distance) `≤ p.queue_standstill_gap`.
  
  The whole formula is negated in the applicability.
- **a5:** `.requiredBy .halt "s"`, negated.
- **a6:** three limbs joined by `or`, negated:
  - **(i) Police officer:** a `human_direction` device with role `police_officer` and indication `stop` that governs a travel region `s` occupies.
  - **(ii) Stop sign or red signal:** a `stop_sign`, or a `traffic_signal` showing `circular_red`, `flashing_red` or `red_arrow(any direction)`, that governs a travel region `k` that `s` occupies. The subject must also be at `k`'s stop point, meaning within `p.stop_point_tolerance` of one of these:
    - a `stop_line` that `st_entrance_of`-marks `k`;
    - a `crosswalk` that `st_entrance_of`-marks `k`;
    - where no stop line or crosswalk marks `k`, the `intersection` that `k` enters (`st_lane_enters`), with `s` not occupying it.
  - **(iii) Railway:** a `railway_signal_or_gate` with lights `flashing`, or gate `lowering` or `down`, that governs a travel region `s` occupies, and `s` occupies no `railway_crossing`.
- `purposes := [.standingOrParking]`. Nothing else differs from the skeleton's declarations.

## Choices the node left open
- **Red arrow:** "a red_arrow" is written as all four arrow directions joined by `or`, since the record names no direction.
- **"Not in it":** in a6(ii) this is attached to the intersection limb only, as the record phrases it.
- **No narrowings were declared:** every span is written as the record maps it.

## Witnesses
The scene is a two-lane eastbound street with the chute in the south sidewalk. Each value was chosen to keep a clear margin from the reading's values:
- `forbid` / `purpose_*_halt`: gap along 0, ground distance 1.1 m.
- `branch_2`: gap along 0.8 m.
- `branch_3`: gap along 2.5 m, distance 2.73 m (within the reach).
- `permit` / `purpose_*_move`: 8 m/s.

I added branches so that every exception limb and the distance bound are each exercised:
- `branch_4`: far lane, distance 4.85 m.
- `branch_5`: rule-set member holds.
- `branch_6`: police officer.
- `branch_7`: stop sign with a stop line.
- `branch_8`: red signal with a crosswalk.
- `branch_9`: red-arrow signal; the only stop line and crosswalk in the scene mark another carrier, so the intersection limb decides.
- `branch_10`: railway lights flashing.
- `branch_11`: railway gate down.

**Set member:** every witness's `setMembers` is one small rule. It requires a halt where another road user within 30 m shows a flashing red warning lamp, i.e. a school bus. It holds only in `branch_5`.

## Why I finished
The gate returned `OK` on the second run. No doubt about the node's mapping remains open.
