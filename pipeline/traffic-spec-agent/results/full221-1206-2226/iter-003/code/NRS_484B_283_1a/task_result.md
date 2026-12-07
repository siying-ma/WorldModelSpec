# NRS_484B_283_1a — task result

**Final verdict: OK** (gate run 2 of 6)

## Gate runs
1. **VACUOUS**: no witness exercised the opposite-half limb where s turns onto a lane (`rel_occupies s lb`, `st_lane_connectivity lb lc`, `opposed lq lc`). I added `branch_7`, where s turns right from lane 122 (which leads into southbound lane 123) and p stands in the crosswalk on northbound lane 124, in conflict with s. Expected verdict: violated.
2. **OK**: 29 witnesses pass. The rule composes NRS_484B_287_1b, and all 9 `no_effect` pairs were checked.

## The rule
- **Classes:** `ru_aggregate` with DEF-NRS-484A-320::vehicle for s and DEF-NRS-484A-165::pedestrian for p.
- **Applicability:** the following conditions must all hold:
  - There is a highway h and a crosswalk c such that p overlaps c and c lies on h.
  - `drv_control_stop_go_signal_operating(c)` does not hold.
  - Either:
    - **(i)** p is on the same half as s. This means one of:
      - p overlaps a lane lp lying on h, and lp's normalised direction has a dot product ≥ `p.following_heading_tolerance` with either a lane s overlaps that lies on h, or a lane lying on h that a lane s overlaps leads into.
      - p and s overlap the same one-way roadway lying on h.
    - **(ii)** p is on the opposite half and in danger. p overlaps a lane on h whose direction has a dot product ≤ −tolerance with either a lane s overlaps or a lane s's lane leads into. In addition, s and p are in conflict: `prim_closest_approach_within` holds for the horizon and `prim_closest_approach_distance` is below the clearance.
  - The exception does not hold: `.not (.ruleCase "NRS_484B_287_1b" "conflict_with_vehicle_on_highway" [("s","p")])`.
- **Obligation:** any one of the following:
  - `drv_motion_at_rest(s, p.halt_speed_tolerance)`
  - `kin_accel_longitudinal(s) ≤ −p.conflict_response_deceleration`
  - the closest approach is not within the horizon
  - the closest-approach distance is ≥ the clearance

## Choices the node left open
- **Where s10 goes.** I put s10 in the applicability as limb (ii), because that is where the record's applicability places it. The skeleton's comment grouped it with the obligation.
- **s's lane in limb (ii).** I followed the record's wording: s's lane is not required to lie on h. In limb (i) it must.
- **No narrowings declared.** The record's own wording covers every span.
- **Witness additions.** Beyond the planned scenes I added:
  - `branch_4`: the opposite-half danger limb alone
  - `branch_5`: one-way roadway with no lanes
  - `branch_6`: being at rest is what complies
  - `branch_7`: opposite-half danger via the lane s turns onto

  Wherever a value might be read as unrecorded, the scenes record it explicitly: `leadsTo := some []` on lanes, `governsCrossing := some []` on traffic heads, and `entranceObserved` on crosswalks.

The doubt about s10's placement and the "lies on h" asymmetry is filed in `node_report.json`.

## Why I finished
The gate returned OK on run 2.
