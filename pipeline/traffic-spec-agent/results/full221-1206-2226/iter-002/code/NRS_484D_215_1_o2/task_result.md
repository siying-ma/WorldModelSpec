# NRS_484D_215_1_o2 — task result

**Final verdict: OK** (10 witnesses, 17 names, composes nothing).

## Gate runs
1. `OK`: first full write of the rule (class, applicability, obligation) and 10 witnesses.
2. `OK`: I re-ran the gate after adding the per-span writing notes to the rule's header comment. Only comments changed.

## The rule
- Class: `ru_aggregate s "DEF-NRS-484A-130::motor_vehicle"`.
- Applicability is the conjunction of these parts:
  - f3: `¬ drv_motion_at_rest s [p.halt_speed_tolerance]`.
  - f4: some highway `h` with a roadway or a shoulder `r` lying on `h` (`st_on_way r h`) that `s` occupies (`rel_occupies s r`).
  - f5/f6: `env_darkness`, or `env_visibility < p.lamps_required_discernment_distance`, or a `regulatory_sign` `d` with code `lamps_on` for which `prim_conditions_hold d s` holds and which governs a `travel_region` that `s` occupies.
  - f9/f10/f11: some user `o` in `DEF-NRS-484A-320::vehicle` with `rel_oncoming s o [p.oncoming_heading_tolerance]` and `rel_surface_gap s o ≤ Units.feet 500`.
- Obligation: `sig_headlamp s low_beam`.

## Choices the node left open
- **f9:** I wrote the vehicle aggregate only on the oncoming user `o`. On `s` it would follow from the motor-vehicle class and would never decide anything.
- **f12/f13/f15:** The duty is read as "not high_beam and not off", and the meets_duty exception is "low_beam". On the three-valued headlamp state these mean the same thing, so the obligation is the single leaf `low_beam` rather than a redundant `.or`.
- **f4:** I read "lying on a highway" as applying to both the roadway and the shoulder, through one highway quantifier.
- I declared no narrowings.

## Witnesses
The scene is a highway (20) with a roadway (10) and a shoulder (11) lying on it. `s` drives east and the other car drives west in the opposing half of the roadway. The planned scenarios are forbid, permit, idle, blind, and branch_1 to branch_3. I added three more:
- **branch_4** (violated): `s` on the shoulder, so the shoulder branch is exercised.
- **branch_5** (violated): clear daylight, with a `lamps_on` sign (unconditional legend) governing the roadway, so the device branch is exercised.
- **branch_6** (not applicable): clear daylight and no sign, so none of the lamp times holds.

## Why I finished
The gate returned OK, and the rule states the node as recorded. I wrote the two choices above as doubts in `node_report.json`.
