# NRS_484B_267_1b_o2 — task result

**Final verdict: OK** (13 witnesses, 28 names, composes nothing; 1 coder narrowing).

## Gate runs
1. `OK`. This was the first run, with the rule and all 13 witnesses written. Nothing changed after it.

## Rule as written
- Class of `s`: `ru_aggregate s DEF-NRS-484A-320::vehicle`.
- Applicability: the immediate approach (some `e` ≠ s that is in the authorized-emergency-vehicle aggregate, or is `ru_official_vehicle` of kind regulatory_agency; shows `sig_warning_lamp e red flashing front`; and has `prim_closest_approach_within e s` within p.siren_warning_horizon with closest-approach distance < p.siren_warning_clearance) holds now or at some point in the last p.pull_over_time (`onceWithin .time`). Also required: no police officer's `human_direction` device governs a `travel_region` that s occupies (a6, `lifts_duty`, negated).
- Obligation: it is **not** the case that s is at rest (`drv_motion_at_rest`) on a paved `shoulder` r that lies on a `highway` and is governed by a `shoulder_use_permitted` regulatory sign, where s entered r (`drv_position_enters_region`) while the approach condition held and has occupied r ever since (`since`). Two kinds of halt are excepted:
  - **Conflict with traffic:** another road user in the traffic aggregate is in s's path ahead with a surface gap < p.queue_standstill_gap, or is approaching s within p.conflict_horizon to < p.conflict_clearance.
  - **Compliance with a device:** a stop sign; a traffic signal showing circular_red, red_arrow (any direction) or flashing_red; or a railway signal with lights flashing or gate not up — in each case governing a travel region s occupies.
- The record puts the shoulder selection (b3/b4) in the obligation, not the applicability, so I wrote it there alone. This matches the planned `branch_1` (no sign → compliant).

## Choices the node left open
- **b2, "gate not up"** (declared narrowing): I read this as gate lowering, down or raising. A crossing with no gate (`none`) does not count.
- **b2, police officer's stop indication:** I did not write this limb into the obligation. The a6 exception already makes the rule not apply whenever any police officer's direction governs a travel region s occupies. That is a superset of the b2 limb, at the same observation and over the same region, so the limb could never decide a verdict. `dev.human_direction` is still used, through a6. This is recorded as a doubt in `node_report.json`.
- **e in the obligation:** the obligation re-states the whole immediate-approach selection (`onApproach`), because the applicability's `e` is not in scope there.
- **Red arrows:** the record says "red_arrow" without a direction, so I wrote all four directions as disjuncts of a single atom.

## Witnesses
These are the planned forbid / permit / idle / blind / branch_1, plus:
- branch_2: an official vehicle of a regulatory agency approaching → violated.
- branch_3: a standing vehicle in s's path ahead, 1.5 m gap → compliant.
- branch_4: a vehicle closing on s from behind on the shoulder → compliant.
- branch_5: a police officer governs the lane and the shoulder → not applicable.
- branch_6: a stop sign governs the shoulder → compliant.
- branch_7: a traffic signal showing circular red → compliant.
- branch_8: railway lights flashing → compliant.
- branch_9: railway gate down → compliant.

## Why I finished
The gate returned OK. The doubts I could not settle are in `node_report.json`.
