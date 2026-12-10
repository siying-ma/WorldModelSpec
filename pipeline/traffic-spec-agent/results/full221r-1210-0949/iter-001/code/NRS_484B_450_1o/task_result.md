# NRS_484B_450_1o — task result

**Final verdict: OK** (gate run 1 of 6 counted; the earlier skeleton run was uncounted).

## Gate runs
1. (uncounted, skeleton) `DECLARATION_MISMATCH`: purposes and the `#requiredBy:halt` rule-set operator missing — expected of the untouched skeleton.
2. `OK` — 37 witnesses, 30 names. Note from the gate: "reported, not judged: 2 witness(es) not decided with the run's library as the rule-set members" (the witnesses carry their own member rule, `W_flagger_stop`; with the run's library instead, two of them are not decided).

## How the rule is written
- Class: `ru_subject s ∧ ru_aggregate s DEF-NRS-484A-320::vehicle`.
- Applicability (o9): a regulatory sign coded no_stopping / no_standing / no_parking governing a travel region `s` occupies, whose conditions hold for `s` (`prim_conditions_hold`); or a no_stopping / no_parking curb zone `s` occupies.
- Obligation: the duty (o2) is read distributively, and the place is selected again for each act (rule 3c): stopping under no_stopping (`drv_motion_at_rest`), standing under no_standing (`drv_motion_standing`), parking under no_parking (at rest, and not loading). Loading means a door is open within the dwell ahead (`within`, which includes now) and `sinceRise(at_rest) ≤ dwell`. The four `meets_duty` exceptions are or-ed beside the duty:
  - o4: another traffic user is in the path ahead within the queue gap, or is approaching within the horizon to below the clearance.
  - o5: `requiredBy .halt "s"`.
  - o6: a police officer directs stop on an occupied travel region.
  - o7: a stop sign, or a red / flashing-red / red-arrow (any direction) signal, governs an occupied carrier that enters intersection x. `s` is not in x, and is within the stop-point tolerance of a stop line or crosswalk marking the carrier's entrance, or of x.
- Purposes: `standingOrParking`, `deviceInstruction`. I declared no narrowings of my own.

## Choices the node left open
- "A door open": any side, using `sig_door_open [s]` without a side. The record quotes the atom without a side.
- "Now or within … ahead": I used `within .time dwell`, whose window includes the judged observation.
- "Red_arrow": I wrote out all four arrow directions as separate disjuncts.
- o7 carrier: the carrier ranges over `travel_region`. I did not add the `st.lane_enters` contract's guard that prefers lanes over a roadway the subject also occupies, because that guard needs `st.lane`, which the node does not claim. This is recorded as a doubt in `node_report.json`.
- Witnesses use a small member rule of their own (a flagger's direction to stop requires a halt), so `requiredBy` is decided without relying on the library.

## Witnesses
The 10 planned witnesses plus `branch_3`…`branch_29` cover these leaves:
- the standing, parking (dwell and door), conditions and governance leaves;
- curb zones of both kinds;
- the closest-approach leaves (both in and out of the clearance) and the path-ahead leaves (gap, and a non-traffic object);
- requiredBy, and the police officer's role and indication;
- o7: stop line / entrance-of / distance, crosswalk with signal colour, intersection distance, inside-intersection, and a lane recorded as entering no intersection.

`branch_14` uses an object with an empty class list as "not of the traffic aggregate".

## Why I finished
The gate returned OK.
