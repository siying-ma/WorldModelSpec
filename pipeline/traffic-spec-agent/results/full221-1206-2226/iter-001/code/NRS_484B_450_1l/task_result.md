# NRS_484B_450_1l — task result

**Final verdict: OK** (15 witnesses, 27 names, composes nothing; the gate notes 4 witnesses
"not decided with the run's library as the rule-set members" — reported, not judged).

## Gate runs
1. `WITNESS_FAIL` — rule written, witnesses still the harness skeletons (empty scenes). Rule passed
   the static checks. → wrote all witnesses.
2. `WITNESS_FAIL` — `blind` gave not_applicable. With `kin.extent` masked, Core's
   `st_region_geometry_distance` falls back to the body's reference point, so a car whose body is
   0.3 m from the edge (centre 1.3 m) read decidedly beyond `p.curb_adjacency_reach` (0.6 m). →
   the blind scene's curbside vehicle is a narrow motorcycle (half-width 0.3 m, body 0.1 m from the
   edge, centre 0.4 m), so only the masked overlap/gap leave the applicability open.
3. `VACUOUS` — leaf `dev_railway_signal_or_gate_lights … flashing` moved no witness. → added
   `branch_9` (railway lights flashing, gate up → compliant).
4. `OK`.

## How the rule is written
- Class of `s` (s1, s3): `ru_subject s ∧ ru_aggregate s DEF-NRS-484A-320::vehicle`.
- Applicability (s9–s12): ∃ v ≠ s, vehicle aggregate, at rest (`drv_motion_at_rest`,
  p.halt_speed_tolerance), `rel_longitudinal_overlap s v > 0`, lateral `rel_surface_gap s v ≤
  p.double_parking_lateral_gap`, and ∃ road_edge e lying on some highway h (`st_on_way e h`) with
  `dist(v,e) ≤ p.curb_adjacency_reach` and `dist(s,e) > dist(v,e)`.
- Obligation: `¬(at_rest s ∨ standing s) ∨ conflict ∨ law ∨ police ∨ device` (all four
  exceptions are meets_duty, so they sit beside the duty).
  - s4 conflict: ∃ o ≠ s of the traffic aggregate with (closest approach within
    p.conflict_horizon ∧ distance < p.conflict_clearance) or (in path ahead ∧ surface gap
    (distance, no component) ≤ p.queue_standstill_gap).
  - s5: `.requiredBy .halt "s"`.
  - s6: human_direction device, role police_officer, indication stop, governing a travel region s
    occupies.
  - s7: ∃ travel_region c that s occupies, ∃ intersection x, `halted_short_of_entrance_mark s c x`
    and c governed by a stop sign or a traffic signal showing circular_red / red_arrow(any dir) /
    flashing_red / circular_yellow; or a railway signal/gate governing a travel region s occupies
    with lights flashing or gate lowering/down.
- `purposes := [.standingOrParking]` (the node's purpose; the skeleton omitted the field).

## Choices the node left open
- s2: the prohibited halt is written as `at_rest ∨ standing` so both claimed concepts are used; in
  three-valued logic it is equivalent to `at_rest` (standing implies at rest), as the record says
  ("prohibition of all three is a prohibition of being at rest").
- s7: "a red_arrow" is written as the four `red_arrow(<dir>)` spellings; the carrier `c` ranges over
  `travel_region` (the kind the record names) and `rel_occupies s c` is stated beside the concept.
- s4: the queue gap reads `rel_surface_gap` without a component (the distance); the s9 gap reads its
  `lateral` component, as the record states.
- No narrowings declared.

## Witnesses
forbid, permit, idle, blind, purpose_standing_or_parking_halt/_move as planned; branch_1 (police
stop), branch_2 (queued car 2 m ahead), plus branch_3 (flagger stop: the police leaf fails, the law
set member requires a halt → compliant), branch_4 (railway gate down), branch_5 (stop sign at the
junction s is halted short of), branch_6 (signal circular red), branch_7 (stop sign governing only
the curb lane → violated), branch_8 (car closing from behind within the horizon), branch_9
(railway lights flashing). Every witness carries one set member for `requiredBy`: a small rule
"a flagger directing stop on a travel region the road user occupies requires a halt".

## Doubt (also in node_report.json)
`st.region_geometry`'s contract says the distance is unknown where the body outline is not
recorded, but Core falls back to the reference point when the extent is unobserved. This made the
blind witness need a narrow curbside vehicle instead of the narrative's car.

## Why I finished
The gate returned OK on the rule as the node maps it.
