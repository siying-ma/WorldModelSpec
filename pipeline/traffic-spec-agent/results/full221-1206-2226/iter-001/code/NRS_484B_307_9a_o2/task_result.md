# NRS_484B_307_9a_o2 — task result

**Final verdict: OK**

## Gate runs
1. (uncounted, skeletons unchanged) `DECLARATION_MISMATCH`: purposes [] vs ['device_instruction'], rule-set operators [] vs ['#lawful:every']. Expected for the skeleton; I then wrote the rule (with `purposes := [.deviceInstruction]` and the two `.lawful .every` leaves) and the witnesses.
2. `OK`: 9 witnesses, 14 names, composes nothing. The gate also said "3 witness(es) not decided with the run's library as the rule-set members". That is reported, not judged: with the run's library, `lawful` is not decided for the witnesses' pedestrian and other vehicle.

## How the rule is written
- Class of s: `ru_aggregate s traffic ∧ ru_aggregate s vehicle`.
- t1 + t4 (`facing x`): some `travel_region` c with `st_lane_enters c x`, governed (`dev_governs d c`) by some `traffic_signal` head d, and
  `since (rel_occupies s x) (rel_occupies s c ∧ shows d circular_red ∧ shows d green-turn-arrow)`.
  Core's `since` is `ψ ∨ (φ ∧ since')`, so one formula covers both limbs of the record's applicability: s occupies c now while the head displays red with the arrow, or s occupies x having entered it from c while the head displayed that.
- Applicability: `∃ intersection x. facing x`.
- Obligation: for every intersection x with `facing x` (the whole selection written again, rule 3c), two duties. Each pedestrian p in an adjacent crosswalk who is `lawful .every`, and each other traffic road user o (`¬ same s o`) occupying x who is `lawful .every`, triggers the duty when they are in conflict with s. A conflict is `prim_closest_approach_within` plus `prim_closest_approach_distance < clearance`, using the pedestrian horizon and clearance for p and the vehicle ones for o. The duty is that s yields: `drv_motion_at_rest` (halt tolerance) or `kin_accel_longitudinal ≤ −p.conflict_response_deceleration`.
- An adjacent crosswalk is a crosswalk w with `rel_occupies p w` that is recorded as marking the entrance of a travel region a entering x (`st_entrance_of w a ∧ st_lane_enters a x`).
- t14: residue, as in the node. Purpose: device_instruction.

## Choices the node left open
- "Green turn arrow" is written as `green_arrow(left) ∨ green_arrow(right) ∨ green_arrow(u_turn)`. A straight-through green arrow is not a turn arrow. The record says only "green_arrow", so I recorded this as a doubt in node_report.json; I did not declare a narrowing, because t1 is a trigger span.
- The duty is owed at every selected intersection (`forallRegion … implies`).
- Witnesses: the `lawful` members are one small rule with no duty (`member_no_duty`), so the pedestrian and the other vehicle count as lawful.
- Added witnesses beyond the planned ones:
  - branch_2 (violated): another vehicle in the intersection conflicts with s.
  - branch_3 (compliant): as branch_2, but s is at rest. This exercises the at-rest leaf.
  - branch_1 (compliant): s brakes at 5 m/s² during the pedestrian conflict, then halts short of the crosswalk. This exercises the deceleration leaf.

## Why I finished
The gate returned OK on the first counted run.
