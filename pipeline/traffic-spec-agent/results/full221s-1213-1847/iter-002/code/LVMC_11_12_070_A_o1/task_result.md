# LVMC_11_12_070_A_o1 — task result

## Final verdict: OK

## Gate runs
1. Skeleton files, unchanged (not counted): CHECK_FAIL — no formula read `LVMC_11_20_040` as compliance.
2. Rule and witnesses written: **OK** (6 witnesses, 9 names, composes LVMC_11_20_040).

## Rule as written
- Class `s`: `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- Applicability (a3): there is an intersection `x` and a travel region `c` such that
  - `rel_occupies s c` and `st_lane_enters c x`, taking lanes first: `st_lane c`, or else no lane `l` that s
    occupies enters `x`. This is the guard that st.lane_enters's contract gives for a quantifier over `travel_region`;
  - some highway `h` satisfies `drv_road_priority_way_at x h`;
  - for every highway `h` with `drv_road_priority_way_at x h`, `¬ st_on_way c h` ("c lies on no such h").
  The intersection itself never qualifies as `c`, because it lies on the priority way.
- Obligation (a2/a2b): `.rule "LVMC_11_20_040" [("s","s")]`, the record's compliance composition. The rule states no halt of its own.
- No narrowings: the record left no open choice that needed one. The forall form of "c lies on no such h" follows
  the record's words; the record's applicability also writes it that way.

## Witnesses
- forbid (violated): s on stop-controlled minor lane c runs into x at 6 m/s.
- permit (compliant): s stops 10 cm short of the pavement stop line, then enters.
- idle (not_applicable): s on an approach lane of the through highway itself.
- blind (unknown): forbid with `st.lane_enters` masked.
- branch_1 (not_applicable): an all-way stop, so no way has priority at x. This exercises the `somePriorityWay` leaf.
- branch_2 (violated): the approach carrier is a one-way roadway segment entering x, with no lane. s also overlaps an
  outbound lane that is recorded as entering no intersection. This exercises the non-lane branch of the guard.

## Doubt reported (node_report.json)
- a3: this node needs s to occupy the carrier at the judged observation. LVMC_11_20_040 is engaged at entry when s
  occupied the carrier at that observation or the one before. With coarse sampling, an entry that jumps from c
  entirely into x would be a violation of LVMC_11_20_040 that this node misses. The witnesses keep the body across c and x at entry.

## Why I finished
The gate returned OK. The rule follows the record, and the remaining doubt is filed in node_report.json.
