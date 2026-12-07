# LVMC_11_12_070_B — task result

**Final verdict: OK** (6 witnesses, composes LVMC_11_12_070_A_o2).

## Gate runs
1. Skeleton, unchanged (not counted): CHECK_FAIL, because the compliance composition was missing. I then wrote the rule and the witnesses.
2. CHECK_FAIL. In the obligation, a bare `.ruleApplies "LVMC_11_12_070_A_o2"` can only bring a violation. The gate admits `.ruleApplies` only as the `when` of an `atLast` whose body is the `.rule`. I rewrote it as `.atLast .time 0 "v" (ruleApplies …) (rule …)`. A zero-length window holds only the judged observation, so this reads "applied and complied with there", which is the record's wording.
3. WITNESS_FAIL. The adapter refuses lane-entry info (`lane.enters_intersection`) on an intersection, and I had put `entersNoIntersection` on the intersection to decide `st_lane_enters x x`. I removed it and added `¬ st_intersection c` to c's selection (see the choices below).
4. VACUOUS on `rel_occupies s x` (the `φ` of `since`). That leaf only matters when s's body has already left lane c at its entry observation. In forbid, permit and branch_1, s's entry now puts the body wholly inside x (centre x = -2).
5. OK.

## Choices the node left open
- **The intersection excluded from c (s5).** I added `¬ st_intersection c`. Without it, c = x, which s always occupies at its entry, leaves `st_lane_enters x x` unknown, because the relation can never be recorded on an intersection. Every side-street entry (idle) would then be unknown rather than not applicable. The conjunct removes no region the relation could hold of, and it mirrors the "approach" of `drv.road.priority_way_at`. This adds a conjunct the record does not state, so it is in `node_report.json` as a doubt.
- **"Applied and complied" (s1).** Written as `atLast .time 0 v (ruleApplies) (rule)`; reasoning and doubt in `node_report.json`.
- **The obligation's re-selection.** It re-selects x by the whole of the applicability's selection (enters, the c/h existentials, since, lane_enters, on_way, priority_way_at). The duty is stated for every such x (`forallRegion … implies`).
- **The rest of the obligation.** `occ v x` here, together with `since (occ v x) (enters v x ∧ A_o2 applied∧complied)`. The present occupancy is written explicitly as well, so it holds whatever `since`'s φ carries.
- I added no narrowings.

## Witnesses
The scene is a T-junction: intersection 1, main street highway 20 with eastbound approach lane 10, side street highway 21 with northbound approach lane 11, and a stop sign on lane 11.
- **forbid:** v enters x while s is halted 75 m back, then stays in x; s enters at t = 8 s.
- **permit:** s waits until v has left.
- **idle:** s enters from lane 11.
- **blind:** the forbid trace with `dev.governs` masked.
- **branch_1:** s alone.
- **branch_2:** v enters with s 8 m away at 15 m/s, so A_o2 is violated and s is compliant.

Forbid and branch_2 depend on the run's `p.yield_critical_gap` through A_o2, but I could not see its value. Forbid sets s's speed to 0 when v enters, and branch_2's gap is 0.53 s, so both hold for any plausible value.

## Why I finished
The gate returned OK. The two doubts I could not settle are in `node_report.json`.
