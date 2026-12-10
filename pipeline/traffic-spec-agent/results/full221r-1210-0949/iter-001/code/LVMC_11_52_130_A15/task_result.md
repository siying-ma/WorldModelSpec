# LVMC_11_52_130_A15 — task result

## Final verdict: OK

The gate's message: "20 witnesses, 29 names, composes nothing; reported, not judged: 2 witness(es) not decided with the run's library as the rule-set members".

## Gate runs

1. **VACUOUS** — nine obligation leaves never moved a witness verdict:
   - the crosswalk `forall` of the intersection fallback (no crosswalk in branch_9);
   - `dev_railway_signal_or_gate_lights` (branch_10 had both lights flashing and gate down, so neither decided the verdict alone);
   - every device leaf in the second copy of the device body (the non-lane-carrier branch). That branch was written as a separate quantifier over `travel_region`, so it duplicated every device and mark leaf.

   Changes made:
   - s7 is now one `existsRegion travel_region c` with a carrier guard. c is a lane (`existsRegion lane k (same k c)`), or s occupies no lane and c is no intersection. The device body appears once.
   - branch_9 now has a crosswalk that marks the opposite lane 101.
   - branch_10 now has the gate up, so the flashing lights decide the verdict alone.
2. **OK.**

After run 2 I edited only the header comment.

## Choices the node left open
- **`rel.surface_gap`:** read as the gap's distance (the two-argument measure). The record says "body gap" / "within … of s's body" and names no component.
- **"within" / "at most":** written as `≤`. "Below p.conflict_clearance" is written as `<`.
- **Closest approach (s4 and s9):** written `prim_closest_approach_* t s`, i.e. t approaches s. The primitive is symmetric in the centres.
- **Signal states:** "red_arrow or yellow_arrow of any direction" is written as the four `ArrowDir` spellings of each.
- **s7 carrier:** "a lane or a kind refining it" is written with a `lane` quantifier (which covers refining kinds). "No intersection" is written as no intersection region being the same as c.
- **s13:** the pedestrian p is not required to differ from s. The record doesn't say so, and s is a vehicle, which the pedestrian aggregate doesn't include.
- **s1:** `ru_subject s` is conjoined into the class of s, so that the claimed `ru.subject` is used.
- **Purposes:** `purposes := [.standingOrParking]` is added from the node's `purposes`. The skeleton lacked it.
- **No narrowings declared.**

## Witnesses
- **Planned:** forbid, permit, idle, blind, the two purpose controls, branch_1 (crosswalk + pedestrian) and branch_2 (police stop).
- **Added:**
  - branch_3: approaching traffic conflict, violated.
  - branch_4: oncoming car in s's path, s4 conflict limb, compliant.
  - branch_5: sidewalk + pedestrian, violated.
  - branch_6: hidden pedestrian observed not visible, violated.
  - branch_7: stop sign + stop line, compliant.
  - branch_8: red signal + crosswalk, compliant.
  - branch_9: flashing red + intersection fallback, compliant.
  - branch_10: railway lights flashing, compliant.
  - branch_11: `requiredBy` through a witness set member (a vehicle on a transit stop must halt), compliant.
  - branch_12: shoulder carrier, railway gate lowering, compliant.
  - branch_13: green signal, violated.
  - branch_14: police "proceed", violated.
- **Set member:** every witness carries the one-rule set member `haltMember` for `requiredBy`.

## Note on the gate's report
The gate reported, without judging, that 2 witnesses are not decided when the run's library stands in for the set members. With the run's library, `requiredBy .halt s` is presumably unknown, because no case requiring a halt is declared there yet. So a halt with no other exception would read unknown, not violated, until such cases exist. This follows from the record's s5 reading (`required_by`), not from the formula. It is recorded in node_report.json.

## Why I finished
The gate returned OK, and the files match the node's mapping.
