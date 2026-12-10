# LVMC_11_52_130_A2 — task result

**Final verdict: OK** (21 witnesses, 29 names, composes nothing).

## Gate runs
1. `VACUOUS` — every leaf of the s7 branch where the carrier is "another travel region that is no
   intersection" (s overlaps no lane) went unexercised: the signal, crosswalk, no-mark/intersection
   and railway leaves on carrier `c2`. The rule was unchanged; I added witnesses `branch_12` to
   `branch_15` on a roadway that carries no lane (signal + crosswalk; a roadway approach segment
   entering an intersection with every mark observed not to mark it; railway lights flashing;
   railway gate down).
2. `OK`. The gate added a note: "1 witness(es) not decided with the run's library as the
   rule-set members". This is reported, not judged. It is the `requiredBy .halt` exception (s5)
   evaluated against the run's real library, not against the witness's stub member.

## How the rule is written
- Class (s3): `ru_aggregate s DEF-NRS-484A-320::vehicle`.
- Applicability: `ru_subject s` (s1) and s overlaps a `curb_zone` of kind `fire_lane` (s9). s10 is
  the node's residue.
- Obligation: `¬ drv_motion_at_rest s (p.halt_speed_tolerance)` (s2), with the four `meets_duty`
  exceptions joined beside it by `or`:
  - s4: some road user t in the traffic aggregate, with `¬ same s t` and `in_path_ahead s t`, and
    either `rel_surface_gap ≤ p.queue_standstill_gap` or (`prim_closest_approach_within` with
    p.conflict_horizon and `prim_closest_approach_distance < p.conflict_clearance`).
  - s5: `requiredBy .halt "s"`.
  - s6: a `human_direction` device with role police_officer and indication stop, governing a
    `travel_region` that s overlaps.
  - s7: the carrier is a `lane` that s overlaps. If s overlaps no lane, the carrier is a
    `travel_region` that s overlaps and that is not an intersection.
    - (a) Either a stop sign governs the carrier, or a signal head showing circular_red,
      circular_yellow, flashing_red, red_arrow(any direction) or yellow_arrow(any direction)
      governs it. In addition, s must be within p.stop_point_tolerance of one of these:
      - a stop line or crosswalk recorded as `st_entrance_of` the carrier, or
      - if every stop line and crosswalk is observed not to mark the carrier, the intersection
        it enters (`st_lane_enters`).
    - (b) A railway signal or gate with lights flashing, or gate lowering or down, governs the
      carrier, and s is within p.crossing_queue_reach of a `railway_crossing` that s does not
      overlap.

## Choices the node left open
- **"that is no intersection" (s7):** no claimed atom tests a region's kind except through a
  quantifier. I wrote it as `∀ intersection i0, rel_occupies s i0 → ¬ same c2 i0`. Since s
  overlaps c2, this is the same as "c2 is not an intersection", and `rel_occupies` anchors i0.
  This is a choice of form, not of meaning, so I declared no narrowing.
- **"red_arrow or yellow_arrow of any direction":** written as one disjunct per `ArrowDir`
  spelling.
- **s5 in the witnesses:** each witness's `setMembers` is a stub rule with one case requiring a
  halt. The case holds nowhere in every witness except `branch_4`, where it holds everywhere.

No narrowings were declared. The record's obligation text fixes every part of the rule.

## Why I finished
The gate returned OK on the second run, and the node's mapping turned up no defect.
