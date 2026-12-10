# NRS_484B_603_1 — task result

**Final verdict: OK** (18 witnesses, 26 names, composes NRS_484B_600_1a)

## Gate runs
1. (uncounted, skeleton as written) CHECK_FAIL — the composition with NRS_484B_600_1a was missing. I then wrote the rule and the witnesses.
2. WITNESS_FAIL — `permit`: the path length grew by 14 m between t=1000 and t=2000, but the position moved 16 m. I moved the last position to x = -48 m so the two agree.
3. OK.

## How the rule is written
- **Class:** `ru_aggregate s DEF-NRS-484A-320::vehicle`.
- **Applicability:** a disjunction of the listed situations, as the record's applicability gives them:
  - **h7 (intersection):** some intersection i where s's footprint overlaps i (crossing), or s occupies a `travel_region` c with `st_lane_enters c i` (approaching).
  - **h8 and h10 "winding":** one leaf, `within .path p.curve_approach_reach s (st_curvature s > p.curvature_resolution)`. The `within` window includes the observation being judged, so it covers going around a curve and a winding road now, and approaching a curve ahead.
  - **h9 (crest):** some crest k whose distance from s's body (`st_region_geometry_distance`) is at most p.crest_vicinity_reach, with v·c > v·p. Here v is s's velocity, c is k's reference point and p is s's position. This is the "moving toward" dot product, written without a literal.
  - **h10 "narrow":** a lane s occupies whose `st_lane_width` is at most p.narrow_lane_width, or a `narrow_highway` zone sign that governs a travel region s occupies.
  - **h11 and h12 (pedestrians):** a pedestrian whose surface-gap distance from s is at most p.pedestrian_vicinity_reach, or who reaches the closest approach within the pedestrian horizon at a distance below the pedestrian clearance.
  - **h11 and h13 (other traffic):** a member of the traffic other than s that reaches the closest approach within p.conflict_horizon at a distance below p.conflict_clearance.
  - **h14 (weather or road conditions):** precipitation, a wet road, ice or snow, darkness, or `env_visibility` below p.headlamp_sight_distance.
- **Obligation:** `.rule "NRS_484B_600_1a" [(s,s)]`, or `kin_accel_longitudinal s < -p.deceleration_resolution`.
- **Narrowings:** none declared.

## Choices the node left open
- **h7:** the lane-first guard from the `st.lane_enters` contract is not written. Inside an existential it does not change any decided value: a lane that enters i already makes the disjunct true. This is recorded as a doubt in `node_report.json`.
- **h8/h10:** going around a curve, a winding highway and approaching a curve all share one curvature leaf through `within` (which includes the current observation). Writing them as separate identical leaves would leave each duplicate unable to change any verdict on its own.

## Witnesses
- **Planned:** `forbid`, `permit`, `idle`, `blind`, `branch_1`.
- **Added (`branch_2`–`branch_14`):** each puts s in exactly one listed situation, with NRS_484B_600_1a violated (sight distance 10 m at 15 m/s) and s not slowing, so every leaf of the applicability decides some witness on its own.
- `branch_8` places a pedestrian whose closest-approach distance (2.75 m) is below the pedestrian clearance but above the vehicle clearance. This keeps the pedestrian leaf and the traffic leaf apart.

## Why I finished
The gate returned OK.
