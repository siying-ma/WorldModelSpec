# NRS_484A_450_2 — task result

**Final verdict: OK** (13 witnesses, 15 names, composes nothing)

## Gate runs
1. (uncounted, skeleton) DECLARATION_MISMATCH — `purposes [] ≠ ['device_instruction']`. A second uncounted skeleton run happened by mistake and gave the same result.
2. VACUOUS — obligation leaves `st_entrance_of ln c` and `st_stop_line_marked_by ln pavement` (inside "no pavement stop line marks c") moved no witness. Fix: added a pavement stop line marking only the cross-street lane to the edge layout, and a `branch_6` witness (violated) where lane 1's only stop line is sign-indicated, so the place falls to the intersection's edge.
3. OK.

After run 3 only comments changed (the witness header).

## The rule
- **Class:** `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- **Applicability (w3):** ∃ travel region c, ∃ intersection x: s occupies c ∧ `st_lane_enters c x` ∧ ∃ stop sign d: `dev_governs d c ∨ dev_governs d x`.
- **Obligation:** ∀ c, x with that same selection, the conjunction of three place branches in the words' order:
  - **Crosswalk:** every crosswalk k with `st_entrance_of k c`. The event is `drv_position_enters_region s k`, and the observation before shows s on a carrier k marks, outside k.
  - **Pavement stop line:** applies where no crosswalk marks c, to every stop line l with `st_entrance_of l c` and marked_by pavement. The event is s entering x, from a carrier l marks.
  - **Edge:** applies where neither marks c. The event is s entering x, from a carrier entering x.
  - **Halt:** `drv_motion_at_rest` (`p.halt_speed_tolerance`), with the footprint off the crosswalk (for a crosswalk) and off x, `prim_region_offset_along s place c > 0`, and `st_region_geometry_distance s place ≤ p.stop_point_tolerance`.
  - **History bound:** the approach start (s on a marked carrier, off, short of and farther than the tolerance from every mark of the kind marking c) or the previous occurrence of the event.
  - **Search:** `since` read one observation back through `rises`. Halt found → compliant; an end reached first → violated; the recording's start reached first → unknown (`definedWhen`).
- **Purposes:** `[.deviceInstruction]`. Declarations are otherwise as in the skeleton. No narrowings were declared.

## Choices the node left open
These are written into `node_report.json` as doubts:
- **Event at the first observation, or with no mapped carrier on the observation before:** read as *no event*. The record says *unknown*, but the language has no unknown constant to produce it. An unobserved association does leave the event unknown, as the record says.
- **"Several marks of the kind":** read as every crosswalk, or every stop line whatever its marked_by, recorded as marking c.
- **"On a carrier the place marks" for the edge place:** read as a carrier entering x.
- **Starting the search one observation before the event:** the `since` operators are read one observation back through `rises` (explained in the rule's header comment).

## Witnesses
| Witness | Expected | What it shows |
|---|---|---|
| forbid | violated | crosswalk place |
| permit | compliant | crosswalk place |
| idle | not applicable | the stop sign governs only the cross-street lane |
| blind | unknown | kin.speed masked |
| branch_1 | compliant | stop-line place |
| branch_2 | violated | edge place |
| branch_3 | violated | stop-line place (added) |
| branch_4 | compliant | edge place (added) |
| branch_5 | violated | the sign governs the intersection, not the lane (added) |
| branch_6 | violated | lane 1's only stop line is sign-indicated, so the place is the edge (added) |
| history_boundary | compliant | |
| purpose_device_instruction_on | violated | |
| purpose_device_instruction_off | not applicable | |

## Why I finished
The gate returned OK on run 3. The open doubts about the record's reading are in `node_report.json`.
