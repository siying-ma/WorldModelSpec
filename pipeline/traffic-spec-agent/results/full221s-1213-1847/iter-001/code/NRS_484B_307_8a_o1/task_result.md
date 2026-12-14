# NRS_484B_307_8a_o1 — task result

**Final verdict: OK** (gate run 3 of 6): 22 witnesses, 16 names, composes nothing.

## Gate runs
1. **CHECK_FAIL**: the edge event's "occupied c at the observation before" was written as
   `¬ rises (rel_occupies s c)`. That is the inlined body of `drv.position.enters_region`.
   Fix: I rewrote it as `¬ drv_position_enters_region s c`, which means the same thing.
2. **VACUOUS**: all witnesses passed, but no scene exercised these guards:
   - the non-lane carrier guard (`rel_occupies s l`, `st_lane_enters l x`)
   - the mark-precedence guards ("no stop line marks c", "no crosswalk marks c"), in both the applicability and the obligation
   - the crosswalk duty's antecedent (`st_entrance_of cw c`, `enters cw`)
   - the crosswalk reset's "short of" comparison

   Fix: I added witnesses branch_9 to branch_15 (below). The rule did not change.
3. **OK**.

## How the rule is written
- **Class (s4):** `ru_aggregate s traffic ∧ ru_aggregate s vehicle`.
- **Carrier (s2/s5):** c is a travel region that s occupies and that enters x (`st_lane_enters c x`). c must also be a lane, or else no lane s occupies may enter x. This is the guard `st.lane_enters` states.
- **Steady red alone (s2):** some `traffic_signal` head governs c, and every head governing c shows `circular_red` and none of the 22 other spellings of the state enumeration.
- **Governing mark and event (s6):** the mark is taken in this order:
  1. stop lines recorded as marking c, entered here (`drv_position_enters_region`);
  2. if no stop line marks c, crosswalks marking c, entered here;
  3. if neither marks c, the edge of x: s enters x and did not enter c at this observation.
- **Act:** `drv_motion_at_rest`, on c, `prim_region_offset_along s mark c > 0`, `st_region_geometry_distance s mark ≤ p.stop_point_tolerance`, and the footprint on neither the mark nor x.
- **Reset:** s is on c, short of every mark of that kind marking c, and more than the tolerance from each.
- **Search:** let `W := since (¬occupies mark ∧ ¬reset) act`. The duty is W at the observation just before the event. Core has no "previous observation" operator, so I wrote it as `rises (occupies s mark ∨ ¬W)`. At the event the mark is occupied, so this is exactly "the mark was not occupied before and W held there".
  - A previous occurrence of the event ends the search through the mark-overlap term.
  - The recording's start ends it as "not found" (violated), as the record says.
- **Obligation:** it quantifies every carrier and every mark of the selected kind, so the duty is met only if it is met through each one. It restates the whole carrier selection, per rule 3c.
- **Purposes:** `[.deviceInstruction]`, from the node's `purposes`. The skeleton did not list it.
- **Narrowings:** none of my own.

## Witnesses added beyond the plan
| witness | expected | what it shows |
|---|---|---|
| branch_2 | compliant | crosswalk-only approach; a halt at the crosswalk (6 m from x) suffices |
| branch_3 | compliant | stop line and crosswalk; a halt at the stop line suffices for the crosswalk |
| branch_4 | violated | a green head on the neighbouring lane does not lift the red on c |
| branch_5 | not_applicable | the red head governs only the other lane |
| branch_6 | violated | stop-line reset: s halts, backs out of the zone, then drives through |
| branch_7 | violated | the same reset at the edge of x |
| branch_8 | violated | after passing the line and backing behind it, s passes again with no new halt |
| branch_9 | not_applicable | stop line passed under green, crosswalk entered under red |
| branch_10 | not_applicable | crosswalk passed under green, x entered under red |
| branch_11 | compliant | a truck enters the stop line and the crosswalk at one observation |
| branch_12 | compliant | a truck enters c's crosswalk, c2's crosswalk and x at one observation |
| branch_13 | compliant | two adjacent crosswalk regions both mark c |
| branch_14 | violated | crosswalk reset |
| branch_15 | violated | a roadway approach segment with a lane beside it that enters no intersection |

## Choices the node left open
- **Edge event:** "having occupied c at the observation before" is read beside the carrier selection's occupancy of c at the event observation. So s must also occupy c at the observation where it enters x. See the doubt in `node_report.json`.
- **Signal must exist:** the applicability requires at least one head governing c. The record's "every head governing c" would otherwise hold vacuously, and the planned `purpose_device_instruction_off` witness expects not_applicable.
- **Several marks of one kind:** each mark's event is judged with its own act, following the record's "the mark".

## Why I finished
The gate returned OK. The doubts I could not settle are in `node_report.json`.
