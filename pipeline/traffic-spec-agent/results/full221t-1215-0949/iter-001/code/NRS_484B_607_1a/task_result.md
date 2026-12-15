# NRS_484B_607_1a — task result

## Final verdict: VACUOUS (node defect, span s11)

## Gate runs (2 of 6 used)

1. **WITNESS_FAIL**: `permit` and `blind` came back unknown, `absent_atom:st_sight_distance`. The
   composed NRS_484B_600_1a reads the sight distance of the highway region as well, and I had
   only set it on the lanes and the shoulder. Fix: gave the highway region a 600 m sight distance
   (witness file only).
2. **VACUOUS**: only the s11 leaves `ru_official_vehicle e` and
   `ru_official_vehicle_kind e utility`, in both the applicability and the obligation. Every
   planned witness and every added witness (forbid, permit, idle, blind, branch_1 to branch_5)
   then passed: no other defect was reported.

## What is written

- Class of `s`: `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- **s1 (approaching e):** `drv_interaction_ahead_within_travel_time s e` (p.incident_approach_time).
  Also, some travel region `s` occupies and some travel region `e` occupies are both `st_on_way` of
  one `highway` region.
- **s7 + s8 (s9):** emergency aggregate, `drv_motion_at_rest` (p.halt_speed_tolerance), and a lamp
  that is red, flashing and facing front.
- **s10:** tow-car aggregate, at rest, and a lamp that is amber flashing or blue steady.
- **s11 + s12** (written once, since they share their remaining words): either
  (official vehicle with kind utility) or (vehicle aggregate). In both cases e is at rest or slower
  than the flow, and shows an amber flashing lamp.
  - Slower than the flow means some other traffic-aggregate user with `rel_same_direction`
    (p.following_heading_tolerance) and `rel_surface_gap` ≤ p.traffic_flow_reach exists.
  - e's `kin_speed` must also be below the median speed of all such users, less
    p.traffic_flow_speed_shortfall.
- **s13:** vehicle aggregate and `ru_disabled`.
- **s3 (lifts_duty):** negated in the applicability. A `human_direction` device with role
  `police_officer` governs a travel region `s` occupies.
- **Obligation:** for every user e:
  `holdsFor .time p.perception_reaction_time s (selection e)` implies both
  `rule NRS_484B_600_1a {s↦s}` and
  `since (selection e) (selection e ∧ kin_accel_longitudinal s ≤ −p.deceleration_resolution)`.
- No narrowings: I made no choice beyond what the record states.
- Added witnesses:
  - `branch_4`: a tow car with a steady blue lamp only.
  - `branch_5`: a utility vehicle at rest with amber lamps and no traffic flow within reach.

## Why I finished: the node is wrong at span s11

s11 ("(e) A public utility vehicle …") is mapped to `ru.official_vehicle` with kind `utility`.
s12 ("(h) Any vehicle …") is mapped to `ru.aggregate=DEF-NRS-484A-320::vehicle` with the same
remaining conditions: stopped or slower than the normal flow, and flashing amber warning lights.

The run's reading lists `ru.official_vehicle` as an **included** class of
`DEF-NRS-484A-320::vehicle`. `ru_aggregate` holds as soon as a road user carries an included class
(Core `Vocab/Atoms.lean`, `ru_aggregate`). So whenever `ru_official_vehicle e` holds, the vehicle
aggregate holds too, and limb (h) holds wherever limb (e) does.

No trace can make either s11 leaf change a verdict:
- The kind leaf can only matter where the class atom is true, and there (h) already holds.
- The class leaf can only matter where the user is not an aggregate member, which an official
  vehicle never is.

This holds for any faithful writing, factored or not. So the gate's VACUOUS verdict cannot be
removed by a witness. Deleting the claimed atoms is forbidden (UNUSED_CLAIM / hard rule 3).

**What the plan must change:** s11 adds nothing under this ontology and reading. Two options:
- Record s11 as carried by s12: drop the `ru.official_vehicle` claim on s11. A public utility
  vehicle is "any vehicle", and the stopped/slower/amber-lamp conditions are identical.
- Or, if the plan wants s11 kept as its own element, give it a reading under which it is not a
  subset of s12. The words give no basis for that.

The rule and witness files are left as written. Every other span passes the gate.
