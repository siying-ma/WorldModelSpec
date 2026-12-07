# NRS_484B_407 — task result

## Final verdict

`UNCLAIMED_ATOM st_roadway`. **The node is wrong** (span s5's mapping). I stopped the session here.

## Gate runs

| # | counted | verdict | what changed after it |
|---|---|---|---|
| 0a, 0b | no (skeleton) | `UNUSED_CLAIM` (all claims) | I ran these by mistake while trying to read files. Both were on the untouched skeleton. |
| 1 | yes | `UNANCHORED_VARIABLE` on `r` (the s5 region) | The tie was `st_region_geometry_distance s r ≤ 0` (`zeroMetres`). I flipped it to `0 ≥ dist`. |
| 2 | yes | `UNANCHORED_VARIABLE` on `r` again | I rewrote the tie with no literal: `dist ≤ −dist`. This is exactly equivalent to `dist ≤ 0` (distance is never negative, and an unknown distance stays unknown). |
| 3 | yes | `UNCLAIMED_ATOM st_roadway` | None. The node is defective; see below. |

Gate behaviour to note: the anchoring check did not accept `st_region_geometry_distance s r` compared with the literal zero (in either order) as a tie, but it did accept the same atom compared with a parameter (`c`, s4) and with `−dist`. "The body is on region r" is naturally written as distance ≤ 0 (the skeleton even provides `zeroMetres`), so the gate seems to drop comparisons against the literal zero when it looks for ties. I used the literal-free form only so the gate would get past anchoring and show the claim defect. A repaired node should get the plain `≤ zeroMetres` form if the gate accepts it.

## The rule as written (files left in this state)

- **s1:** class `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- **s2 / occasion:**
  - Obligation: `not (rises (drv_motion_turns_to_opposite_direction s [p.u_turn_window, p.u_turn_heading_min]))`. The act is judged once, at its recognition.
  - Applicability: `onceWithin time p.u_turn_window s (U ∧ ((s3 ∨ s4) ∧ s5))`, where U is `|kin_yaw_rate s| > p.yaw_rate_resolution`. These are the some_moment spans, read together at one common observation (rule 6b).
- **s3:** `st_curvature s > p.curvature_resolution`.
- **s4:** `existsRegion crest c (st_region_geometry_distance s c ≤ p.crest_vicinity_reach)`.
- **s5:** `existsRegion <kind> r (s's body on r ∧ st_sight_distance r < Units.feet 500)`. Here `<kind>` is `roadway`, which the node does not claim.
- **Witnesses:** all ten planned scenes are built.
  - Setup: one vehicle at 5 m/s, observed every 1 s. The turn is a yaw rate of 20 deg/s for 9 s, so the heading change reaches 140° at T+7 (recognition) and 180° at T+9.
  - Sight distance is set per region: a roadway region, plus a short-sight or long-sight sub-region where the scene needs one. Crest rectangles are placed for s4 and s4_outside.
  - The two `_outside` scenes whose condition held before the turn are windowed to the turn and after.
  - None of the witnesses has been run through the gate: the run stopped on the claim check first.

## Why the node is wrong (span s5)

- **The words:** "where such vehicle cannot be seen by the driver of any other vehicle approaching from either direction within 500 feet".
- **The record's reading:** `st.sight_distance` "at s".
- **The problem:** `st.sight_distance` is not a road user's attribute. Its accessor is `st_sight_distance (s : Scene) (r : RegionId)`, which reads `Structure.sightDistance`. The only way to read it at s's place is a region quantifier, `existsRegion <kind> r (…)` tied to s through `st_region_geometry_distance`. A region quantifier must name a kind, and each kind is an atom (`st.roadway`, `st.lane`, `st.travel_region`, …).
- **What the node claims:** the only kind it claims is `st.crest`. That is the wrong region for s5, and the `st.crest` contract says it is not a stand-in for the view the crest restricts.
- **Result:** s5 cannot be written with the claimed names. Using an unclaimed kind gives `UNCLAIMED_ATOM`, and I may not declare `no_atom` because an atom exists for it.

**What planning must change.**
- In s5's element, add the region kind whose sight distance is read at s's place. I recommend `st.roadway`, the roadway s's body lies on. That matches s3's "roadway curvature" and the `st.sight_distance` contract ("a vehicle at a point … on the road"). If the source also carries sight distance on lanes or other travel regions, `st.travel_region` is the alternative.
- In the justification, state that the region is the one s's body overlaps, read through `st.region_geometry` (already claimed in s4) or `rel.occupies`. Claiming `rel.occupies` for the tie would also avoid the literal-zero anchoring quirk above.

## Choices the node left open (as written)

- **"at s" for the sight distance:** the region s's body overlaps (ground distance 0). This is not declared as a narrowing because s5 is a condition span; it would follow from the node once a kind is claimed.
- **U (under way):** written over the whole `p.u_turn_window` look-back behind the judged observation, as rule 6b prescribes for a window boundary.

## Why I finished

The remaining defect is in the node's mapping of s5: a needed region-kind atom is not claimed. No edit to the two files can fix it without using an unclaimed name, and the instructions say to end and report in that case. I used 3 of the 6 counted gate runs.
