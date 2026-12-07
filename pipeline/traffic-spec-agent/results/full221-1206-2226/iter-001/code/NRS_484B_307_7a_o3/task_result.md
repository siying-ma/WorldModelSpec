# NRS_484B_307_7a_o3 — task result

**Final verdict: OK** (9 witnesses, 12 names, composes nothing; the gate reported, without judging,
that 3 witnesses are not decided when the run's library stands in for their set members.)

## Gate runs
1. Skeleton, unchanged (not counted): `DECLARATION_MISMATCH`. The purpose `device_instruction` and the
   `lawful` rule-set operator were missing. I then wrote the rule and witnesses.
2. `WITNESS_FAIL`. `blind` was unknown for `st_lane_enters` as well as `dev.governs`. The carrier
   quantifier (`travel_region`) also visits the intersection x, and x has no recorded entry topology.
   With governs masked, the pairing c = x stayed undecided in the instants where s occupies x.
3. `WITNESS_FAIL`. As a workaround I recorded x as "enters no intersection", and the adapter lint
   rejected it: only carriers may carry that record. I reverted it. `blind` now uses the
   `purpose_device_instruction_on` scenes, where s stays on c, so the c = x pairing is decided false
   by occupancy and only `dev.governs` decides.
4. `OK`.

## How the rule is written
- Class: `ru_aggregate s DEF-NRS-484A-285::traffic ∧ ru_aggregate s DEF-NRS-484A-320::vehicle`.
- Applicability: there is a traffic_signal h, an intersection x and a travel_region c such that:
  - `dev_governs h c`
  - `st_lane_enters c x`
  - `rel_occupies s c ∨ since(rel_occupies s x, rel_occupies s c)`
  - h shows `flashing_yellow_arrow(left|right|u_turn)`
- Obligation: for every h, x and c, if the same full selection holds, then for every o: if
  - `¬same o s`
  - `ru_aggregate o traffic`
  - `rel_occupies o x`
  - `lawful (purpose deviceInstruction) o`
  - `prim_closest_approach_within s o p.conflict_horizon`
  - `prim_closest_approach_distance s o p.conflict_horizon < p.conflict_clearance`

  then `drv_motion_at_rest s p.halt_speed_tolerance ∨ kin_accel_longitudinal s ≤ −p.conflict_response_deceleration`.
- `purposes := [.deviceInstruction]`. No narrowings were declared: every span is written as the
  record maps it.

## Choices left open
- I read "having last entered it from such a carrier" as `since(occupies x, occupies c)`: s has
  occupied x without a break since it last occupied c.
- The obligation restates the whole selection of h, c and x (rule 3c), quantified universally.
- Witness set members: one small rule of purpose device_instruction. Entering an intersection from a
  carrier whose head shows circular_red is a breach. `branch_3` uses it so that o is *not* lawfully
  within x.
- `purpose_device_instruction_off`: the narrative says the flashing yellow arrow governs only the
  neighbouring lane. Core's `purposeControls` requires the second witness to hold **no device**, so
  the off scenes are the on scenes with `devices := []`.
- Branches added:
  - `branch_2` (compliant): s at rest during the conflict, which exercises `drv.motion.at_rest`.
  - `branch_3` (compliant): o entered on red, which exercises `lawful`.
  - `branch_1` (planned): the deceleration branch.
- `forbid` exercises the "entered x from c" (`since`) limb. `purpose_device_instruction_on`
  exercises the "occupies c" limb.

## Observations
- Wherever `dev.governs` is unobserved and the subject occupies x itself, the verdict is also
  unknown for `st_lane_enters`. The carrier quantifier visits x, and an intersection has no entry
  record. This follows from the record's choice of `travel_region` as the carrier kind.
- The gate noted that 3 witnesses are not decided with the run's library as the set members. The
  `lawful` reading depends on which device-instruction rules the run holds.

## Why I finished
The gate returned `OK`. I recorded the remaining doubts in `node_report.json`.
