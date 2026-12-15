# NRS_484B_607_1b — task result

**Final verdict: OK** (11 witnesses, 18 names, composes nothing).

## Gate runs

1–3. `UNUSED_CLAIM` on the skeleton files. I ran the gate three times by mistake before editing
   anything. The harness did not count these runs because the files were still identical to the
   skeletons.
4. `OK`. This was the first run after I wrote the rule and the witnesses (counted run 1 of 6).

## How the rule is written

- **Class of s (s2):** `ru_aggregate s DEF-NRS-484A-320::vehicle`.
- **Applicability:** there is some road user `e` other than `s` for which three things hold:
  - **Approaching (s1):** `drv_interaction_ahead_within_travel_time s e` (p.incident_approach_time)
    holds. Also, a travel region `r1` that `s` occupies and a travel region `r2` that `e` occupies
    both lie on one highway `h` (`rel_occupies`, `st_on_way`, with region quantifiers over
    `travel_region` and `highway`).
  - **Incident:** `e` meets one of the limbs, joined by `or`:
    - (a) the authorized-emergency-vehicle aggregate, at rest, with `sig_warning_lamp` red, flashing, facing front;
    - (b) the tow-car aggregate, at rest, with a lamp that is amber flashing or blue steady;
    - (h) the vehicle aggregate, at rest or slower than the flow, with an amber flashing lamp;
    - (j) the vehicle aggregate with `ru_disabled`.
  - **Slower than the flow:** some `o` other than `e` is in the flow, and `e`'s `kin_speed` is below
    the median `kin_speed` of the flow less p.traffic_flow_speed_shortfall. A road user is in the
    flow when it belongs to the traffic aggregate, has `rel_same_direction e o`
    (p.following_heading_tolerance), and its `rel_surface_gap` distance to `e` is at most
    p.traffic_flow_reach. The existence check makes this false where no such road user exists.
  - **Police exception (s3, lifts_duty):** the applicability also requires that no device of kind
    `human_direction` with role `police_officer` governs a travel region that `s` occupies.
- **Obligation (s4/s5, surrogate):** at least one of these holds:
  - `s` is at rest;
  - `kin_accel_longitudinal s ≤ −p.conflict_response_deceleration`;
  - for every `o ≠ s`, it is not the case that both `prim_closest_approach_within s o` and
    `prim_closest_approach_distance < p.conflict_clearance` hold (both over p.conflict_horizon).
- **Narrowings:** none. Every span is written as the record maps it.

## Choices the node left open

- **Rival road users:** in the flow test, `o` may be `s` itself, since the record says only "other
  than e". The obligation's quantifier over `o` covers every road user except `s`, including `e`.
- **Surface gap:** read as the distance, with no component given.
- **Added witnesses:** I added `branch_3` to `branch_7` so that every limb gets exercised:
  - `branch_3`: limb (a);
  - `branch_4`: limb (h) through slower-than-flow;
  - `branch_5`: the police exception;
  - `branch_6`: the obligation's at-rest limb;
  - `branch_7`: limb (h) through at-rest.

## Observation (not a defect)

`drv.interaction.ahead_within_travel_time` is false when `s` has zero speed. So the obligation's
at-rest limb can only decide while `s`'s speed is above zero and at most p.halt_speed_tolerance.
`branch_6` uses 0.05 m/s. If `s` is fully halted, the rule does not apply, so it is still never
violated, which matches the record's intent that a halted `s` meets the duty.

## Why I finished

The gate returned `OK` on the first counted run.
