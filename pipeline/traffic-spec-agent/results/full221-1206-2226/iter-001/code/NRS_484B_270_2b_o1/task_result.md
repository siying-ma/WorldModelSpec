# NRS_484B_270_2b_o1 — task result

**Final verdict: OK** (7 witnesses, 9 names, composes nothing)

## Gate runs
1. On the untouched skeletons, run by mistake twice: `UNUSED_CLAIM` both times. The harness did not count these runs because the files were identical to the skeletons.
2. `VACUOUS`: the fallback limb of B7 (`rel_occupies b L2` under negation, `rel_occupies s L`) was not exercised by any witness. I added `branch_3`, where the cyclist rides on a shoulder in no lane and the lane counted is the one `s` occupies. It is expected to be violated.
3. `OK`.

That makes 2 counted runs out of a budget of 6.

## How the rule is written
- **B4 (class of `s`):** `ru_aggregate s "DEF-NRS-484A-130::motor_vehicle"`.
- **Applicability:** `existsUser b` of the following:
  - `b` is not `s`;
  - **B2:** `b` is in one of the three admitted aggregates: bicycle, electric bicycle or electric scooter;
  - **B3:** `not drv_motion_at_rest b`, using `p.halt_speed_tolerance`, and `rel_same_direction s b`, using `p.following_heading_tolerance`;
  - **B1:** `drv_interaction_passes_alongside s b`, using `(p.following_heading_tolerance, p.halt_speed_tolerance)`;
  - **B7:** `existsRegion lane L` where `L` is either a lane `b` occupies, or a lane `s` occupies when `b` occupies no lane, and `st_lane_adjacency_count L = 1` (count).
- **Obligation:** `forallUser b (selected b → ¬rel_contact s b ∧ kin_accel_longitudinal b > −p.conflict_response_deceleration)`.
  - `selected b` restates the applicability's whole selection, as rule 3c requires.

## Choices the node left open
- **The literal "one":** I wrote it as `.lit (Q.ofInt 1) .count`, because `Units` has no constructor for a count. The gate accepted it, with no `BARE_LITERAL`.
- **`st.lane`:** carried by the quantifier kind `existsRegion (.lit "lane")`.
- **`st.lane_adjacency`:** carried by its accessor measure `st_lane_adjacency_count`.
- **Narrowings:** none declared. The due-care surrogate and the agency reading are the record's own.

## Witnesses
- **Road:** a straight road running east, one lane in each direction, each 4 m wide.
- **Users:** the car (`s`) travels at 15 m/s; the cyclist rides at 6 m/s. They are abreast at all 3 observations.

| Witness | Expected | Setup |
|---|---|---|
| `forbid` | violated | 0.3 m gap; the cyclist brakes at 2.5 m/s² |
| `permit` | compliant | 2.3 m gap; cyclist acceleration 0 |
| `blind` | unknown | as `permit`, with `kin.accel_longitudinal` masked |
| `idle` | not applicable | the car alone |
| `branch_1` | not applicable | as `forbid`, on a road with two eastbound lanes (count 2) |
| `branch_2` | violated | the bodies touch; cyclist acceleration 0 |
| `branch_3` | violated | the cyclist is on the shoulder, not in a lane; the car's lane has count 1; the cyclist brakes |

## Why I finished
The gate returned `OK`. The node maps its spans consistently, and I left no doubt open.
