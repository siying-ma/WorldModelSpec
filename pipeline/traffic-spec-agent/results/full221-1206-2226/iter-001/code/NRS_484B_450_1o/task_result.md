# NRS_484B_450_1o — task result

**Final verdict: OK** (gate run 1 of 6).

## Gate runs
1. `OK` — 20 witnesses, 28 names, composes nothing. Note from the gate (reported, not judged):
   "7 witness(es) not decided with the run's library as the rule-set members".

## How the rule is written
- Class: `ru_aggregate s DEF-NRS-484A-320::vehicle`. Applicability: `ru_subject s ∧ (sign ∨ curb)`.
  - sign: a `regulatory_sign` d with code no_stopping, no_standing or no_parking, where
    `prim_conditions_hold d s` holds and d governs a `travel_region` that s overlaps.
  - curb: a `curb_zone` z that s overlaps, of kind no_stopping or no_parking.
- Obligation: `(signDuty ∧ curbDuty) ∨ conflict ∨ requiredBy halt s ∨ police ∨ deviceHalt`.
  - signDuty: for every regulatory sign that applies, each code selects the conduct it forbids. no_stopping forbids `drv_motion_at_rest`, no_standing forbids `drv_motion_standing`, and no_parking forbids parking: standing, or `holdsFor .time p.commercial_loading_dwell_time s at_rest`.
  - curbDuty: the same for every curb zone s overlaps, by its kind.
  - The exceptions do not depend on the device. So "each prohibition met by not showing the conduct, or by an exception" is the same formula as "all conduct absent, or an exception".
  - conflict (s4): some other road user o of DEF-NRS-484A-285::traffic is either:
    - approaching s within `p.conflict_horizon` to a closest-approach distance below `p.conflict_clearance`, or
    - in s's path ahead (`drv_interaction_in_path_ahead`) with `rel_surface_gap` (distance) at most `p.queue_standstill_gap`.
  - police (s6): a human_direction with role police_officer and indication stop governs a travel region s overlaps.
  - deviceHalt (s7): either of:
    - `drv_position_halted_short_of_entrance_mark s c x`, with c governed by a stop sign, or by a traffic signal showing circular_red, red_arrow(any direction), flashing_red or circular_yellow.
    - A railway signal or gate governing s's region, with lights flashing or its gate lowering or down.
- `purposes := [.standingOrParking]`. No narrowings: the record left no reading open.

## Choices left open
- `rel_surface_gap` is read without a component (the body-to-body distance). This matches the record's "the surface gap".
- "a red_arrow" is written as the four `red_arrow(<dir>)` spellings, one disjunct each.

## Witnesses
- The 9 planned scenarios, plus `branch_4` to `branch_14`. Between them, every leaf moves a witness:
  - no_standing sign, violated
  - curb zones no_stopping and no_parking
  - police officer
  - flagger: the law branch, through the rule-set member
  - stop sign, and red signal
  - railway lights, and railway gate
  - closest-approach conflict, and queue in path ahead
- Every witness ranges `requiredBy` over one small member rule, `WIT_flagger_stop`: a flagger's stop direction requires a halt. This keeps `requiredBy` decided.

## Why I finished
The gate returned OK. One doubt is recorded in `node_report.json` (s5): with the run's real library, `requiredBy` leaves 7 witnesses undecided.
