# NRS_484B_450_1f — task result

**Final verdict: OK**

## Gate runs
1. `OK` — 14 witnesses, 24 names, composes nothing. Note: "reported, not judged: 3 witness(es)
   not decided with the run's library as the rule-set members".
   Change after it: comments only (the reading notes in the rule header).
2. `OK` — same output.

(I also made one shell call that was not the gate command. It was refused before it ran and did
not use a gate run.)

## Rule as written
- Class of s: `ru_subject s ∧ ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- Applicability (p1): there is a crosswalk w (kind `crosswalk`, marked or unmarked) with
  `st_region_geometry_distance s w ≤ Units.feet 20`.
- Obligation: the duty (s2) `¬at_rest ∧ ¬standing`, or-ed with the four `meets_duty` exceptions:
  - s4: some traffic t ≠ s that is either in s's path ahead with a surface gap ≤
    `p.queue_standstill_gap`, or closing on s within `p.conflict_horizon` to a centre distance below
    `p.conflict_clearance`.
  - s5: `requiredBy .halt "s"`.
  - s6: a police officer's `stop` direction governing a travel region s occupies.
  - s7: s halted short of the entrance mark of an occupied travel region c into an intersection x,
    where c is governed by a stop sign or by a signal head showing circular_red, any red_arrow, or
    flashing_red. Or: a railway signal or gate with lights flashing, or its gate lowering or down,
    governing a travel region s occupies.
- `purposes := [.standingOrParking]`.

## Choices the node left open
- **`ru.subject`:** the s1 element claims it. I wrote it as part of the class of s, conjoined with
  the vehicle aggregate.
- **The s4 limbs:** both are under one existential over t, with `or` inside. The record says "some
  road user t … or some road user t …", and the two forms are logically equivalent.
- **`rel_surface_gap`:** read with no component (the body-to-body distance), as the contract allows.
- **"red_arrow of any direction":** written as one disjunct for each of the four `ArrowDir` spellings.
- **Narrowings:** none declared.

## Witnesses
There are 14: the 9 planned ones plus branches 4–8. These cover the closest-approach limb, the
`requiredBy` limb (with a flagger), a red signal head, railway lights flashing, and a railway gate
down.

Every witness carries one small set member, `W_member_flagger_stop`. It requires a halt wherever a
flagger's stop direction governs a lane the road user occupies, so `requiredBy` is decided in every
scene. Without it, `requiredBy` would be unknown everywhere, and `forbid` could not come out
violated.

The gate says 3 witnesses are "not decided with the run's library as the rule-set members". That is
reported, not judged. With the run's actual library, `requiredBy` may be unknown in some scenes.

## Open doubts
These are also recorded in node_report.json.
- **s2, stop and stand:** every standing is also a halt (`drv.motion.standing` requires
  `at_rest`), so the `standing` conjunct never changes the verdict. The gate accepted it.
- **s5, "in compliance with law":** the verdict depends on the run's library. Where that library
  has no case requiring a halt, or is declared incomplete, `requiredBy` is unknown. A lone vehicle
  halted near a crosswalk would then be judged unknown, not violated.

## Why I finished
The gate returned OK, and the rule states the node's elements as the record maps them.
