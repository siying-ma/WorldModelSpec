# LVMC_11_52_130_A10 — task result

**Final verdict: OK** (16 witnesses, 29 names, composes nothing; "reported, not judged: 5 witness(es) not decided with the run's library as the rule-set members").

## Gate runs
1. (uncounted, skeleton) `DECLARATION_MISMATCH`: purposes and rule-set operators missing. Then I wrote the rule and the witnesses.
2. `WITNESS_FAIL`: `blind` expected unknown, got not_applicable. Cause: with `kin.extent` masked, Core's
   `st_region_geometry_distance` falls back to the reference point. b's centre was 1.1 m from the edge,
   above the 0.6 m reach, so the applicability was decided false. Fix: `blind` uses a narrow vehicle
   (a motorcycle, a member of the vehicle aggregate) whose centre is 0.45 m from the edge. The masked
   overlap and gap now leave the applicability undecided.
3. `OK`.

## How the rule is written
- Class of s: `ru_subject s ∧ ru_aggregate s DEF-NRS-484A-320::vehicle` (s1, s3).
- s8–s11: there is some road user b (not s) in the vehicle aggregate, at rest (p.halt_speed_tolerance).
  There is also a road edge e on a highway h (`st_on_way e h`) with ground distance from b to e of at
  most p.curb_adjacency_reach. Then:
  - longitudinal overlap(s, b) > 0
  - surface gap(s, b) ≤ p.double_parking_lateral_gap
  - dist(s, e) > dist(b, e)
- s4, s5 and s6 are each negated in the applicability (lifts_duty):
  - **s4:** some traffic-aggregate user o (not s) with `drv_interaction_in_path_ahead s o` and gap ≤ p.queue_standstill_gap.
  - **s5:** `.requiredBy .halt "s"`.
  - **s6:** either of two branches:
    - a police officer directing stop over a travel region s occupies;
    - a travel region c that s occupies with one of:
      - c is governed by a stop sign, a red-showing signal head (circular_red, red_arrow(any direction), flashing_red), or an active railway signal or gate, **and** s's body is within p.stop_point_tolerance of a stop line or crosswalk marking c's entrance, or of the intersection c enters;
      - c is governed by an active railway signal or gate **and** s's body is within p.stop_point_tolerance of a railway crossing.
- Obligation: `¬(at_rest s ∨ standing s)`.
- `purposes := [.standingOrParking]`. No narrowings.

## Choices the node left open
- `rel.surface_gap` is read without a component (the distance between the bodies), as its contract allows.
- I also wrote each quantified region or device kind with its kind atom (e.g. `dev_stop_sign d`), so every claimed kind name is used.
- Witness `setMembers`: one small rule (a flagger directing stop requires a halt). It holds only in
  `branch_4`, which exercises the s5 limb without the police limb holding.
- I added branches 3–10 so that every exception leaf decides a witness: police; requiredBy; stop sign + stop line;
  red signal + crosswalk; rail lights + intersection; rail gate down + stop line; rail lights + railway
  crossing; rail gate lowering + railway crossing.

## Why I finished
The gate returned OK. One doubt is recorded in `node_report.json` (s5: with the run's library as the
rule-set members, 5 witnesses are not decided).
