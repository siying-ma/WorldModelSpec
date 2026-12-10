# NRS_484B_267_2e — task result

**Final verdict: OK** (gate run 3 of 6): 17 witnesses, 29 names, composes nothing, 1 coder narrowing.

## Gate runs
1. **VACUOUS**: six leaves of the opposite-direction adjacency copy inside the target-lane test (does l3 lie next to a lane e occupies?) moved no witness. These were `st_on_way` of l3 / lf / median / centre turn lane, the direction dot product, and the left-neighbour atom of lf. In a road laid out like a real one, that copy only decides when the subject's lanes include the leftmost lane of its direction. I added `branch_13` (compliant): s straddles E1/E2 beside an oncoming e in W1, and a car 10 m ahead in E2 makes E2 unsafe. E1, the other lane beside s, is then ruled out only by the opposite-direction adjacency.
2. **VACUOUS**: the median and centre-turn-lane `st_on_way` leaves of that copy were still unused, because branch_13 had neither structure. I added a separate road (highway 40) with its own median and centre turn lane to branch_13. They lie on another highway, so changing either leaf flips the verdict.
3. **OK**.

## How the rule is written (also in the rule file's header)
- Class of s: `ru_aggregate s DEF-NRS-484A-320::vehicle`.
- **Applicability:**
  - s occupies a lane.
  - No `human_direction` device of role `police_officer` governs a travel region s occupies (d8, lifts_duty, negated).
  - Some road user e satisfies `eQualifies`:
    - e is not s;
    - e is in the authorized-emergency-vehicle aggregate, or is `ru_official_vehicle` of kind `regulatory_agency`;
    - e shows a lit red flashing front warning lamp;
    - e is moving or preparing to move: not `drv_motion_at_rest` (p.halt_speed_tolerance), or visible from s showing a lit turn indicator (left, right or both) or a hand signal other than `no_signal`;
    - e occupies a lane;
    - `onceWithin` p.siren_warning_horizon, the closest approach is within the horizon at a distance below p.siren_warning_clearance.
- **Obligation:** violated only where, for one such e, the following held at every observation of p.pull_over_time behind:
  - s occupies a lane adjacent (as e10 reads it) to a lane e occupies;
  - some l3 neighbouring a lane s occupies is neither a lane e occupies nor adjacent to one;
  - moving into l3 is safe: no other road user on l3 has a surface gap to s below D, visibility is at least D, and in darkness the headlamp distance is at least D.
- D is the larger of speed × critical gap and the stopping distance, with the deceleration chosen by ice, else wet, else dry. "Twice the deceleration" is written as a + a, so no literal 2 is needed.

## Choices the node left open
- **Leftmost lane (e10, declared narrowing `reading`):** the record says "ordinal 1", but the node declares no literal 1. I wrote it as "no lane is its left neighbour of the same direction" (`st_lane_adjacency a left x` false for every lane x). Under the st.lane_adjacency contract this is false on the left of a lane of ordinal 1 and true for a recorded left neighbour.
- **"For such an e":** the existential over e stands outside the window, so one e stays fixed through it. e's full qualification is restated in the obligation, checked at the judged observation.
- **"Nor adjacent to one" (e9):** adjacency is read as e10 reads it, including across the centre.
- **"Other than s and e" (e11):** the gap test only excludes s. l3 is by construction a lane e does not occupy, so excluding e there is redundant, and a leaf for it could never be exercised.
- **Witness window:** every witness speaks about 8–11 s, where the 8 s window behind lies inside the recording.

## Why I finished
The gate returned OK. One doubt about the "such an e" reading is recorded in `node_report.json`.
