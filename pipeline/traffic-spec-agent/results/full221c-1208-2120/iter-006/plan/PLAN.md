# Plan — iteration 6

## `NRS_484B_300_1` (NRS 484B.300(1)), returned on gate WITNESS_FAIL

**Decision.** The mapping, compositions, rule-set operator and `no_effect` dispositions are unchanged
from the iteration 5 record. The gate found no fault in the record's meaning. It failed because the
`_broken` witnesses of the yield rules NRS_484B_307_2a, 3a, 4a_o2, 5a_o2 and 7a_o2 (and so 9a_o2,
which has the same shape) never reached a violation. The planner's narratives for those witnesses
were therefore rewritten as exact traces. Each yield rule's words read "lawfully"
("pedestrians lawfully within …", "traffic lawfully using the intersection"). The run's
declared-fact catalogue carries this reading through the assumptions
`asm.lawful_presence_in_intersection_or_adjacent_crosswalk`, `asm.lawful_presence_in_adjacent_crosswalk`
and `asm.lawful_use_of_intersection`. On a trace that leaves them undeclared, a yield rule is
compliant where nobody conflicts and unknown where somebody does, but never violated. That matches
the failure: the `_complied` witnesses pass and the `_broken` ones do not. Unobserved acceleration,
or a geometry that misses the conflict clearance, would have the same effect.

Every rewritten `_broken` narrative now describes one robust trace:
- **Assumptions.** The trace declares all three assumptions.
- **Subject.** s is a passenger car at constant speed with `kin.accel_longitudinal` recorded as zero.
- **Approach.** s is on a lane c that enters x. A crosswalk k, recorded as marking c's entrance, lies
  across c just ahead of s, and a pedestrian stands at rest in k on s's line of travel. Their closest
  approach is therefore centre-to-centre, well within the horizon.
- **Signal.** The display changes from red inside the trace, which gives the "rise" that 2a, 3a and
  5a_o2 key on, with the pedestrian already in k.
- **Recorded facts.** Every device is recorded and none is an officer.
- **Ending.** The trace ends before s reaches k or x, so the turn rules judged at entry or exit
  (4a_o1, 7a_o1, 9a_o1) are not engaged.

The `_complied` narratives of those rules now also declare the assumptions; nothing else changed.

**Why the `cumulative` reasons stand.** Each yield rule states what the signal indication instructs
a driver facing it, so it falls within the device-instruction purpose that `lawful` reads. A
violation of the yield is therefore a disobedience of the device, and the expected verdicts stay
`violated` and `compliant`.

**Reversal signal.**
- If a `_broken` witness still finds the target not violated, then that yield rule reads something
  this trace does not supply, and its record should be checked for the "lawfully" carrier it uses.
- If the target is violated but this node is compliant, then the yield rules do not declare the
  device-instruction purpose. The fix would then belong on those rules (declaring the purpose). It
  does not belong here, because NRS 484B.300(1)'s words reach every instruction of a device.

## For the operator

- The yield rules of NRS 484B.307 read "lawfully" through trace-declared assumptions. Witness traces
  that omit them make the yields unknown, never violated. Recordings meant to show a violation of
  these rules must declare them.
- Whether those yield rules declare the device-instruction purpose decides this node's verdicts on
  its `no_effect_*_broken` witnesses.
