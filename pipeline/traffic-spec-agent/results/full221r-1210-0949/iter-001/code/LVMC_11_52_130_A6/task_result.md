# LVMC_11_52_130_A6 — task result

**Final verdict: OK** (gate run 2 of 6): 16 witnesses, 28 names, composes nothing. The gate also
said: "reported, not judged: 2 witness(es) not decided with the run's library as the rule-set
members". That note is about the `requiredBy` exception (s5) evaluated against the run's library
rather than the witness's own set members. It is not a failure.

## Gate runs

1. **VACUOUS.** In the first draft, s7 was two disjuncts: a lane carrier, and a non-lane travel
   region where s occupies no lane. Each disjunct had its own copy of the device and mark
   subformula, and the gate counts leaves per occurrence, so every leaf in the second copy (`_e`)
   was vacuous.
   - **Change:** one `existsRegion travel_region c` now carries both readings, with a guard: c is a
     lane (`existsRegion lane n (same c n)`), or s occupies no lane and c is no intersection
     (`¬ existsRegion intersection j (same c j)`). Each device leaf is now written once. The meaning
     is the same as before.
2. **OK.**

## How the rule is written

- **Class (s1, s3):** `ru_aggregate s DEF-NRS-484A-320::vehicle`.
- **Applicability:** `ru_subject s` and some region of kind `sidewalk` that s occupies (`rel_occupies`). The record reads "on" and "blocking" as the same overlap.
- **Duty (s2):** `¬ drv_motion_at_rest s (p.halt_speed_tolerance)`, with each `meets_duty` exception as a disjunct beside it.
- **s4:** some road user t, not s, in the traffic aggregate, with `drv_interaction_in_path_ahead s t`, and either:
  - the `rel_surface_gap s t` distance is at most `p.queue_standstill_gap`; or
  - `prim_closest_approach_within s t (p.conflict_horizon)` holds and `prim_closest_approach_distance` is below `p.conflict_clearance`.
- **s5:** `.requiredBy .halt "s"`.
- **s6:** some travel region s occupies is governed by a `human_direction` device with role `police_officer` and indication `stop`.
- **s7:** the carrier c is chosen as described under run 1. On c, either:
  - **(a)** a stop sign, or a signal head showing `circular_red`, `circular_yellow`, `flashing_red`, or `red_arrow`/`yellow_arrow` in any of the four directions, governs c, and s is within `p.stop_point_tolerance` (`st_region_geometry_distance`) of one of:
    - a stop line or crosswalk with `st_entrance_of mark c`; or
    - where every stop line and every crosswalk is observed not to mark c, the intersection that `st_lane_enters c i` names; or
  - **(b)** a railway signal or gate governs c, with lights flashing or gate lowering or down, and s is within `p.crossing_queue_reach` of a railway crossing it does not occupy.
- `purposes := [.standingOrParking]`, as the node declares. I added no narrowings: every choice is the record's own.

## Choices the node left open

- **"Is a lane" / "is no intersection" for the carrier:** the surface has no Boolean `st_lane` or `st_intersection` atom, so I wrote these as `same` against a region bound by a kind quantifier of the claimed kind.
- **"Any direction" for arrows:** written as the four `ArrowDir` spellings of each arrow indication.
- **Set member for s5 (witnesses only):** `WITNESS_MEMBER_HALT_FOR_SIREN`, a small rule with a `requires halt` case that holds where another road user sounds a siren. It makes `requiredBy` decided false in the planned scenes and true in branch_3.

## Witnesses

The planned scenes are forbid, permit, idle, blind, the purpose halt/move pair, and branch_1 (a pedestrian 2.2 m ahead). I added these branches, one per exception leaf, all expecting compliant:

- branch_2: a closing bicycle; body gap 5.6 m, centres meet in 1.8 s.
- branch_3: an emergency vehicle sounding its siren (s5).
- branch_4: a police officer directing stop.
- branch_5: a stop sign and a stop line marking s's lane.
- branch_6: a red signal and a crosswalk marking s's lane.
- branch_7: a stop sign, with the intersection as the fallback mark; the scene's stop line and crosswalk mark another lane.
- branch_8: s on a shoulder carrier and no lane, with a stop sign.
- branch_9: railway signal lights flashing.
- branch_10: railway gate down.

## Why I finished

The gate returned OK. I have no doubt left about whether the written rule states what the record states, so I did not write `node_report.json`.
