# NRS_484B_607_1b — task result

## Final verdict

`VACUOUS` (gate run 1 of 6). The session ends here because the **node is wrong**: in span s11, the
atoms the node claims can never decide anything on a consistent trace.

## Gate runs

1. `VACUOUS`:
   - applicability leaf 12: `atom ru_official_vehicle [e]`
   - applicability leaf 13: `atom ru_official_vehicle_kind [e, "utility"]`

   No other defect was reported. The build, checks, anchoring, declarations, claims, literals,
   parameters and all 14 witnesses passed, and every other leaf is exercised. I made no edit after
   this run (see below).

## What was written

Rule (`TrafficSpec/Rules/NRS_484B/NRS_484B_607_1b.lean`), as the record maps it:
- class of s: `ru_aggregate s DEF-NRS-484A-320::vehicle` (s2);
- applicability (s1): some road user e ≠ s satisfies all of the following:
  - `drv_interaction_ahead_within_travel_time s e` (p.incident_approach_time);
  - one highway w carries both a travel region s occupies and a travel region e occupies
    (`rel_occupies`, `st_on_way`);
  - e is a traffic incident:
    - (a) s7/s8/s9: an authorized emergency vehicle, at rest, with a red flashing lamp facing front;
    - (b) s10: a tow car, at rest, with an amber flashing lamp, a blue steady lamp, or both;
    - (e) s11: an official vehicle of kind utility, at rest or slower than the flow, with an amber
      flashing lamp;
    - (h) s12: a member of the vehicle aggregate, at rest or slower than the flow, with an amber
      flashing lamp;
    - (j) s13: a member of the vehicle aggregate that is `ru_disabled`.

  "Slower than the flow" means: some road user o ≠ e of the traffic aggregate has
  `rel_same_direction` with e and `rel_surface_gap` ≤ p.traffic_flow_reach, and e's speed is below
  the median speed of all such o less p.traffic_flow_speed_shortfall.
- exception (s3, lifts_duty): the applicability excludes, by negation, any human-direction device
  with role police_officer that governs a travel region s occupies.
- obligation (s4/s5, surrogate): one of the following holds:
  - s is at rest;
  - `kin_accel_longitudinal s` ≤ −p.conflict_response_deceleration;
  - for every road user o ≠ s, it is not the case that `prim_closest_approach_within` and
    `prim_closest_approach_distance` < p.conflict_clearance.

Choices the node left open: none. I declared no narrowing.

Witnesses: the six planned witnesses (forbid, permit, idle, blind, branch_1, branch_2), plus
branch_3 to branch_10. These cover the emergency vehicle (lamp facing front vs rear), the tow car
(blue steady lamp, no lamp), a slow-moving vehicle against the flow, a vehicle at rest out of flow
reach, the police-officer exception, and s at rest within tolerance with a conflict from behind.
All of them passed.

## Why the node is wrong (span s11)

The record defines s11 (e) as follows: a `ru.official_vehicle` of kind utility that is at rest or
slower than the normal flow and shows a lit amber flashing `sig.warning_lamp`.

It defines s12 (h) with the same conditions, but for any member of
`ru.aggregate=DEF-NRS-484A-320::vehicle`.

The run's reading admits `ru.official_vehicle` as an **included** class of
`DEF-NRS-484A-320::vehicle`. So every road user for which `ru_official_vehicle` holds is a member
of the vehicle aggregate, and whenever (e) holds, (h) holds too. That means:
- `ru_official_vehicle e` and `ru_official_vehicle_kind e utility` can never change the
  applicability on any consistent trace.
- The kind atom could only matter for a road user that is an official vehicle and not a member of
  the vehicle aggregate, which the aggregate rules out.
- No witness can exercise these leaves, so the gate's adequacy check will always return
  `VACUOUS`.

Hard rule 7 forbids the remaining options:
- dropping the claimed atoms or not writing s11 would be `UNUSED_CLAIM`, and would leave a
  condition span unwritten;
- narrowing s11 or weakening it is not allowed for a condition span;
- a witness with impossible data (for example, an official kind on a road user with no vehicle
  class) would still not exercise leaf 13.

**What the plan agent must change:** record s11 as subsumed by s12, since every public utility
vehicle is a vehicle under DEF-NRS-484A-320 and the conditions are identical. Concretely:
- carry s11 through s12's elements, or mark it as having no separate effect;
- stop claiming `ru.official_vehicle` (kind utility) for s11, since it adds no applicability.

Alternatively, the plan could narrow (h), but the words "Any vehicle" do not allow that. The rest
of the rule and witnesses can stay as written: once s11 claims no distinct atom, the (e) disjunct
can be removed from `trafficIncident`.

## Why I finished

The only remaining defect comes from the node's mapping, not from the code. The formula and
witnesses cannot fix it under the hard rules, so I am ending the session and reporting the node.
