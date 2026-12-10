# PLAN — iteration 4

## `NRS_484B_300_1` — obey official traffic-control devices (NRS 484B.300(1))

**Decision.** I kept the iteration-1 record, which the validator had accepted, and changed only what the returned reason concerns. The law came back because the records of `NRS_484B_307_7a_o1` and `NRS_484B_307_9a_o2` were revised. No defect was found in this node. I re-read both current records against this node's `no_effect` entries:

- **`NRS_484B_307_7a_o1`** now also requires a yield on entry, as well as confining the movement to what the arrow or the indications shown with it permit. Both are still device instructions that this node reads through `lawful(purpose deviceInstruction, s)`, so the entry stays `cumulative`. I updated its `why`, and the `no_effect_10` witnesses now spell out "flashing yellow arrow alone, no other road user approaching".
- **`NRS_484B_307_9a_o2`** now counts its duty as met wherever the `proceed_on_unchanging_red_arrow` case of 9b holds. That case is already composed here as an exception, so the entry stays `cumulative`. In the `no_effect_17` witnesses the subject is now a car, so the 9b case cannot hold on the "broken" trace.

**Everything else is unchanged:**
- The subject binds the vehicle aggregate. "Driver" is read through the vehicle's controlled motion (an agency `observable_reading`).
- The words "the instructions of any official traffic-control device …" are carried by the rule-set operator `lawful` with scope `purpose device_instruction`. Whether a device is official or "placed in accordance with" the law is presumed from its presence (status reading).
- The police-officer exception lifts the duty (`dev.human_direction` with role `police_officer` governing a region the subject occupies).
- "Except as otherwise provided in NRS 484B.307" is handled one node at a time:
  - The permitting cases of 8c, 8d and 9b are composed as exceptions.
  - Every other 307 node is `no_effect`: the pedestrian nodes are `disjoint`, and the vehicle-instruction nodes are `cumulative`.
  - NRS-484B-307-11 has no node in the library, so it has nothing to dispose of.

**Reversal signal.** I would re-plan this node if a 307 node's record grows a case that relieves a device instruction rather than stating one. That node would then move from `no_effect` to an exception composition.

## For the operator

- NRS-484B-307-11 is named in the reference, but no node exists for it. If one is planned later and provides otherwise for device obedience, this node must compose its case.
- The node's verdicts depend on the device-instruction purpose scope being complete; the scope is never taken as complete because some nodes declared the purpose.
