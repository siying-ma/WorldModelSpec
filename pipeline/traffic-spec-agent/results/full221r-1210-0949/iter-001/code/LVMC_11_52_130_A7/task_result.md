# LVMC_11_52_130_A7: task result

**Final verdict: OK** (20 witnesses, 34 names, no compositions; the gate reported, without judging, 1 witness not decided when the run's library is used as the rule-set members).

## Gate runs
0. (Not counted: the files were still the skeletons.) DECLARATION_MISMATCH: `purposes` and the `requiredBy halt` operator were missing. I then wrote the rule and witnesses, with `purposes := [.standingOrParking]`.
1. VACUOUS: the leaf `rel_occupies s l` inside "s occupies no lane" did no work in the applicability or the obligation. My no-lane witnesses had no lane at all, so the `forall` was vacuously true. I rebuilt branch_4 and branch_14 so that s stands on a shoulder (region 11) with a travel lane (region 12) beside it that s does not occupy.
2. OK.

## How the rule is written
- **Class:** `ru_aggregate s DEF-NRS-484A-320::vehicle`.
- **Applicability:**
  - `ru_subject s`.
  - Not (official_vehicle ∧ kind postal ∧ fact.on_official_business s).
  - Some driveway entrance d with:
    - kind driveway, private_road or property;
    - ground distance to s's body at most p.curbside_feature_reach;
    - some travel region c that s occupies (a lane, or any travel region where s occupies no lane) with `prim_region_gap_along s d c` ≤ 5 ft;
    - not (standing ∧ d private ∧ fact.owner_or_invitee_of_region s d).
- **Obligation:** not at_rest, or one of the four exceptions:
  - **s4:** some traffic road user t ≠ s in s's path ahead, either within the queue gap or approaching to closer than the conflict clearance within the conflict horizon.
  - **s5:** `requiredBy halt s`.
  - **s6:** a police officer directing stop governs a travel region s occupies.
  - **s7:** a device directs the halt on a carrier c that s occupies (a lane, or where s occupies no lane, a non-intersection travel region):
    - (a) a stop sign, or a signal head showing a halt indication, governs c, and s is within the stop-point tolerance of a stop line or crosswalk marking c's entrance, or (when every one is observed not to mark it) of the intersection c enters;
    - (b) a railway signal or gate (flashing, or gate lowering or down) governs c, and s is within the crossing queue reach of a railway crossing it does not overlap.

## Choices the node left open
- **s9 carrier where s occupies no lane:** the record names "a roadway, one-way roadway or shoulder", but those kinds are not claimed, so I wrote "any travel region s occupies". It differs only for a bicycle lane or an intersection; an intersection has no direction, so it reads unknown rather than true. This is recorded as a doubt in `node_report.json`.
- **Kind atoms:** class atoms (`dev_stop_sign`, `st_stop_line`, `st_crosswalk`, `st_intersection`, `st_railway_crossing`, `dev_human_direction`, `dev_traffic_signal`, `dev_railway_signal_or_gate`) are repeated inside their quantifiers of the same kind. This adds no condition beyond the quantifier.
- **requiredBy members:** the witnesses name one small member rule: a road user on a crosswalk is required to halt. It holds only in branch_7.
- **forbid:** to get a decided violation, the driveway is recorded public (`privateWay := some false`), so the owner exception is decidedly false without declaring any fact.

No narrowings were declared.

## Witnesses
These are the planned witnesses plus branch_4 to branch_14:
- **branch_4:** shoulder, no lane, violated.
- **branch_5 / branch_6:** queue gap / closing conflict.
- **branch_7:** required by law.
- **branch_8:** police officer.
- **branch_9 / branch_10 / branch_11:** stop sign at a stop line / red signal at a crosswalk / stop sign at the intersection with no marks.
- **branch_12 / branch_13:** railway lights flashing / railway gate down.
- **branch_14:** stop sign on the shoulder carrier.

## Why I finished
The gate returned OK. One doubt is recorded in `node_report.json`.
