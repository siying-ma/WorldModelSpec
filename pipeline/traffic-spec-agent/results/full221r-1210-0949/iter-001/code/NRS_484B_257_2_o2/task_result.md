# NRS_484B_257_2_o2 — task result

**Final verdict: OK** (17 witnesses, composes nothing). Two gate runs were used out of six.

## Gate runs
1. **VACUOUS**: the obligation repeats the h1 exception for the selected intersection. Its leaves (the traffic aggregate, the police role, and the police officer governing x or c) did nothing in any witness. That is expected: the applicability already excludes the exception wherever there is only one intersection.
   - Fix: added `branch_12` and `branch_13` (both compliant). In each, s enters two intersection regions at once, x and x2, both recorded over the same junction square. Each region has its own stop-signed approach lane. A police officer governs x (`branch_12`) or s's lane c into x (`branch_13`), so the duty at x is lifted. At x2 no vehicle is in conflict, so the rule is still engaged through x2.
2. **OK**.

## How the rule is written
- **Class (h2):** `ru_aggregate s DEF-NRS-484A-320::vehicle`.
- **Selection (h5, h6, i7):** the rule needs an intersection x, of kind `intersection`, and an approach carrier c, of kind `travel_region`. s must have occupied x continuously since its latest entry: `since (rel_occupies s x) (drv_position_enters_region s x ∧ …)`.
  - At that entry, s occupied c, c enters x (`st_lane_enters`), and a stop sign or a yield sign governs c (`dev_governs` under the matching device quantifiers).
  - c is taken the way the `st.lane_enters` contract prescribes: either c is a lane (`st_lane c`), or no lane s occupied at the entry enters x.
- **Exception h1 (lifts_duty):** written negated inside the selection of x and c. It holds when s is a member of `DEF-NRS-484A-285::traffic` and one of these is true:
  - a `human_direction` device with role `police_officer` governs x or c;
  - `drv_control_stop_go_signal_operating x` holds.
  
  It speaks of the selected region, so the obligation repeats the whole selection, exception included (rule 3c).
- **Obligation (i2–i6):** at every selected x, for every road user o, if all of the following hold, s must be at rest (`drv_motion_at_rest`, p.halt_speed_tolerance) or have `kin_accel_longitudinal ≤ −p.conflict_response_deceleration`:
  - o is of the vehicle aggregate and is not s;
  - o is not so obligated: no stop or yield sign governs a carrier o occupies now, or occupied at its latest entry into x, that enters x (with the same lane guard as for s);
  - o occupies x, or it occupies a travel region entering x and `st_region_geometry_distance o x < kin_speed o × p.yield_critical_gap`;
  - o approaches s: `prim_closest_approach_within o s [horizon]` holds and `prim_closest_approach_distance o s [horizon] < p.conflict_clearance`.
- **No narrowings of my own.** Everything above follows the record's elements, operationalizations and applicability/obligation text.

## Choices the node left open
- **The approach-carrier guard:** written as the `st.lane_enters` contract prescribes, using the claimed `st.lane` as the atom `st_lane c`.
- **o's carrier:** "the one it occupies, or occupied at its latest entry into x" is written as `rel_occupies o k ∨ since (rel_occupies o x) (enters_region o x ∧ rel_occupies o k)`. The lane guard is applied to the same disjunction.
- **"Decelerating at least p":** written as longitudinal acceleration ≤ −p.
- **Police officer direction:** read by the role only. The record's h1 element names no indication.

## Witnesses
| Witness | Expected | What it shows |
|---|---|---|
| `forbid` | violated | The planned scene. |
| `permit` | compliant | Decelerates at 2 m/s², then holds at rest while o passes. |
| `idle` | not applicable | No devices. |
| `blind` | unknown | `dev.governs` masked. |
| `branch_1` | compliant | All-way stop. |
| `branch_2` | violated | Yield sign on c. |
| `branch_3` | compliant | Yield sign on c2. |
| `branch_4` | not applicable | Police officer at x. |
| `branch_5` | not applicable | Police officer at c. |
| `branch_6` | not applicable | Stop-and-go signal at x. |
| `branch_7` | violated | o already within x, having entered from an unsigned lane. |
| `branch_8` | compliant | Same, but o entered from a signed lane. |
| `branch_9` | violated | s approaches through a signed roadway segment; the lane over it enters no intersection. |
| `branch_10` | compliant | o approaches through such a signed segment. |
| `branch_11` | compliant | s at rest while o approaches within the clearance. |
| `branch_12` | compliant | Second intersection region; police officer at x. |
| `branch_13` | compliant | Second intersection region; police officer at c. |

## Why I finished
The gate returned OK on the node as mapped. One doubt is recorded in `node_report.json`: the exception's police limb is read by role only.
