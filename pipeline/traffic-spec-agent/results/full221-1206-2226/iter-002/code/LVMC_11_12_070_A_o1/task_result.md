# LVMC_11_12_070_A_o1 — task result

**Final verdict: OK** (5 witnesses, 9 names, composes nothing).

## Gate runs
1. Skeleton files, unchanged: `DECLARATION_MISMATCH` (rule-set operators [] ≠ `#requiredBy:halt`). This run was not counted because the files matched the skeletons.
2. Rule and witnesses written: `BUILD_FAIL`. I had written region and device ids as strings, but `RegionId` and `DeviceId` are `Nat`. I switched to numeric ids.
3. `OK`. The gate also printed: "reported, not judged: 2 witness(es) not decided with the run's library as the rule-set members". This is information only. Each witness is judged with its own `setMembers`, and with the run's library standing in for those members, two of them come out undecided. It did not change the verdict.

## How the rule is written
- **s1**: the binder's class is `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- **s4**: `∃ c:travel_region. rel_occupies s c ∧ ∃ x:intersection. st_lane_enters c x ∧ drv_road_yield_controlled_carrier c ∧ (∃ h:highway. drv_road_priority_way_at x h) ∧ ¬ rel_occupies s x`.
  - These are the quantifier kinds the record names.
  - The obligation does not depend on c, so when the subject is on several such carriers the duty is owed through each of them, as the record requires.
- **s3**: `.requiredBy .halt "s"`. It goes in the obligation as an antecedent, because the record's obligation text says "where no rule requires it, the duty is met" (scenario branch_1 relies on this).
- **s2**: `drv_motion_at_rest s` with `p.halt_speed_tolerance`, read at the judged observation only.
- I declared no narrowings. Nothing the record left open needed a choice beyond its own words.

## Witnesses
- **Layout:** two highways (main and side) cross at an intersection that lies on both. Four approach lanes enter it, each recording its way.
- **Devices:** a stop sign governs both side-street lanes; the main-street lanes have no device.
- **Subject:** in the northbound side lane, short of the intersection. When moving it does 5 m/s; when at rest its speed is 0.
- **Rule-set member** (`setMembers`): one small rule, "a vehicle occupying a travel region a stop sign governs is required to be at rest" (case `stop`).
- **Expected verdicts:**
  - forbid: violated (moving under the stop sign).
  - permit: compliant (at rest).
  - idle: not applicable (no devices, so the carrier is decidedly not yield-controlled).
  - blind: unknown (`dev.governs` masked).
  - branch_1: compliant (yield sign instead of the stop sign, moving; the member's case is false, so no stop is required).

## Why I finished
The gate returned `OK` on run 3, and no doubt about the node's mapping is left open.
