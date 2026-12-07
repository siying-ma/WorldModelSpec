# NRS_484B_227_1_o1 — task result

**Final verdict: OK** (1 gate run of 6: 7 witnesses, 10 names, composes nothing).

## Gate runs
1. `OK` — first submission; nothing changed after it.

## How the rule is written
- Class: `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- Applicability (t): some `highway` region h that s occupies (`rel_occupies s h`), with some
  `median_or_divider` d where `st_on_way d h`, and two `roadway` regions r1 ≠ r2 (`not (same r1 r2)`),
  both `st_on_way … h`.
- Obligation (o1): for every highway h selected as in the applicability (same whole selection, rule 3c),
  for every `lane` c and for every `roadway` c with `st_on_way c h` and `rel_occupies s c`,
  `not (drv_motion_moves_against_carrier s c [p.halt_speed_tolerance, p.following_heading_tolerance])`.
- Exception (ex, meets_duty): `.or duty exc`, where exc is: s occupies some `intersection`, or s occupies
  some `median_or_divider` o with `st_median_or_divider_opening o`.

## Choices the node left open
- Lanes and roadways are two separate universal quantifiers (one per claimed kind); the record's
  "every lane or roadway c lying on h" is their conjunction.
- The exception's median or intersection is not required to lie on h, as the record states it
  ("an intersection, or a median or divider whose opening attribute is true").
- No narrowing of my own was needed.

## Witnesses
- `forbid` (violated): s eastbound on the westbound lane of the left-hand roadway; roadways carry no
  direction, so the lane decides.
- `permit` (compliant): s eastbound on the eastbound lane/roadway (roadways directed).
- `idle` (not_applicable): undivided highway, one roadway, no median.
- `blind` (unknown): the permit scene with `st.lane_direction` masked.
- `branch_1` (violated): s against the left-hand roadway's direction where no lane is mapped (roadway leaf).
- `branch_2` (compliant): s straddles the median through its opening and the westbound lane (opening limb).
- `branch_3` (compliant): s against the westbound lane inside an intersection (intersection limb).

## Why I finished
The gate returned `OK` on the first run; no doubt about the node's mapping remains.
