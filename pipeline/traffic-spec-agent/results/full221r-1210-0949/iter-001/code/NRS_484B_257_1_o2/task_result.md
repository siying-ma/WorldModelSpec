# NRS_484B_257_1_o2 — task result

**Final verdict: OK** (14 witnesses, 22 names, composes nothing)

## Gate runs
0. By mistake I ran the gate three times on the unchanged skeletons (UNUSED_CLAIM each time). The harness did not count these runs, because the files still matched the skeletons. I also made one call with an extra `--help` argument, which the hook refused.
1. **VACUOUS**, from the first counted run. Two parts:
   - Applicability and obligation: the lane guard's `st_lane_enters l x` did not affect any witness.
   - Obligation: the copy of the e1 exception (`ru_aggregate s traffic`, `dev_human_direction_role … police_officer`, `dev_governs dp c`, `dev_governs dp x`) did not affect any witness either.

   Fix:
   - `branch_8` now gives s a lane beside its roadway approach, and that lane is recorded as entering no intersection.
   - New `branch_9` and `branch_10`: a second intersection record X2 that s also enters (from lane C2, which has a stop sign). A police officer directs traffic at X (branch_9) or on C (branch_10). The duty is therefore lifted at X and not at X2, and at X2 no protected vehicle approaches, so both expect compliant.
2. **OK**.

## How the rule is written
- **Selection** `(x, c, h)`. This is written once and used in both the applicability (`∃x ∃h ∃c`) and the obligation (`∀x ∀h ((∃c selection) → …)`), as rule 3c requires. It holds when:
  - s has occupied x since its latest entry. At that entry s occupied c, c enters x, and c meets the carrier guard from the `st.lane_enters` contract: c is a lane, or no lane s occupies enters x.
  - Before that entry, s was at rest on c outside x and stayed on c until it entered. Where a yield sign governs c, decelerating at least `p.deceleration_resolution` on c also counts.
  - A stop sign or yield sign governs c.
  - `drv.road.priority_way_at x h` holds, and c does not lie on h.
  - The e1 exception does not hold. It is negated inside the selection because it names c and x: s is traffic and either a police officer governs c or x, or a stop-and-go signal operates for x.
- **Obligation.** It applies to every other vehicle o that is protected and in conflict with s:
  - **Protected** means one of:
    - o has occupied x since an entry made from a travel region c2 that enters x and lies on h;
    - o occupies such a c2, and its body's distance to x is less than its speed times `p.yield_critical_gap`.
  - **In conflict** means `prim.closest_approach_within` over `p.conflict_horizon`, with a closest-approach distance below `p.conflict_clearance`.
  - For each such o, s must be at rest or have a longitudinal acceleration ≤ −`p.conflict_response_deceleration`.

## Choices left open
- I wrote "decelerating at least" as inclusive (`≤ −p`) in both g1 and g2, because that is how the record words it. The convention for `p.deceleration_resolution` says a deceleration exactly equal to it "reads as no slowing", which would mean strict `<`. This only matters at exactly that value; I recorded it as a doubt in `node_report.json`.
- I declared no narrowings.

## Witnesses
- The planned ones: forbid, permit, idle, blind (`st.on_way` masked), branch_1.
- Branches I added:
  - branch_2: yield sign, s slowed rather than stopped → violated
  - branch_3: police officer on C → n/a
  - branch_4: police officer at X → n/a
  - branch_5: green signal at X → n/a
  - branch_6: o has already entered X from the through highway → violated
  - branch_7: s brakes at 2 m/s² while in conflict → compliant
  - branch_8: s's approach is a roadway segment → violated
  - branch_9, branch_10: second intersection record → compliant
- branch_9 and branch_10 are artificial: they lay two intersection records over the same footprint. Without that, the exception copy the obligation carries under rule 3c could not be exercised.

## Why I finished
The gate returned OK, with the node's whole mapping written and no defect in the node that I could establish.
