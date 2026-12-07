# NRS_484B_627_1b — task result

## Final verdict: OK

(9 witnesses, 21 names, composes nothing; 1 narrowing declared by the coder.)

## Gate runs

0. An accidental run on the unchanged skeletons gave `UNUSED_CLAIM` (the placeholders). The harness did not count it.
1. `WITNESS_FAIL`. `blind` was unknown for `absent_atom:st_lane_marking` as well as for the masked adjacency. The witness had not recorded the outer-edge markings, and with the adjacency masked the side test could not be decided. **Change:** recorded the outer edge lines (solid yellow left of lane 11, solid white right of lane 12).
2. `VACUOUS` on the obligation's copy of the beacon leaves (`dev_speed_limit_beacon`, `dev_governs b l`, `dev_speed_limit_beacon_flashing`). In the obligation, what the subject must do depends only on the highway `h`, not on the lane `l` that was selected. Applicability requires a selected lane, and it uses the same speed-and-beacon test. So no trace can let the obligation's copy of the beacon test change the verdict. **Change:** the s3 speed test (sign, kind, governs, beacon, `kin_speed < value − margin`) is now only in the applicability. The obligation restates the s6 lane selection in full.
3. `OK`.

## How the rule is written

- **Class:** `ru_aggregate s DEF-NRS-484A-130::motor_vehicle`.
- **Applicability:**
  - s2: `s` is not at rest.
  - s4 with the follower half of s3: some `t`, not `s`, of the traffic aggregate, moving, with `follows(t, s)` and `rel_surface_gap(t, s) ≤ kin_speed(t) · p.following_time_headway_dry`.
  - s6: some highway `h` and lane `l` with:
    - `s` occupies `l`, and `l` lies on `h` (`st_on_way`);
    - the lane direction · `s`'s heading ≥ p.following_heading_tolerance;
    - the adjacency count is at least two;
    - `l` is clearly marked: on a side where `st_lane_adjacency` records a neighbour, the marking is broken, solid, double_solid, solid_broken or dotted.
  - Speed half of s3, on `l`: some maximum `dev_speed_limit_sign` governing `l`, in effect by the beacon reading, with `kin_speed(s) < value − p.impeding_speed_margin`.
- **Obligation:** `(∀ h ∀ l. sel(l, h) → inRight(h)) ∨ necessaryToPass`.
  - `inRight(h)`: `s` occupies some lane on `h` of its direction whose ordinal equals its count, and every lane on `h` of its direction that `s` occupies has ordinal = count.
  - `necessaryToPass`: `onceWithin` or `within` p.pass_manoeuvre_time of: some `v`, not `s`, of the vehicle aggregate, moving, with `passes_alongside(s, v, p.following_heading_tolerance, p.halt_speed_tolerance)`. This is the meets-duty exception, placed beside the duty.
- **The literal two** is written as `.lit (Units.ratio 2 1) .count`. Units has no count constructor, and the gate accepted this form.

## Choices the node left open

- **s3, "in effect by the beacon reading"** (declared as a narrowing on s3): a maximum limit is in effect unless a speed limit beacon governing the same lane is observed not flashing. With no beacon on the lane, the posted limit is in effect.
- **s7:** the duty is stated for every selected lane (universal), so a subject that straddles two selected lanes owes it on each.
- **Placement of the s3 speed test:** it stays out of the obligation's restated lane selection. This choice was forced by gate run 2 and is recorded as a doubt in `node_report.json`.

## Witnesses

| Witness | Expected | Scene |
|---|---|---|
| forbid | violated | as planned |
| permit | compliant | as planned |
| idle | not applicable | as planned |
| blind | unknown | as planned, with `st.lane_adjacency` masked |
| branch_1 | compliant | as planned; the pass on the truck runs from t = 3 s to 7 s of an 11 s trace, so both the behind and ahead window copies are exercised |
| branch_2 | not applicable | as planned |
| branch_3 | not applicable | a dark beacon governs the lanes |
| branch_4 | violated | middle lane of three, clearly marked only on its left |
| branch_5 | violated | the subject straddles both lanes |

## Why I finished

The gate returned OK. One doubt remains, about where the s3 speed condition sits relative to rule 3c's "whole selection". It is recorded in `node_report.json`.
