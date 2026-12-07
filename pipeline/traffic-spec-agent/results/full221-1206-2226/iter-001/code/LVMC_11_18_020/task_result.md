# LVMC_11_18_020 — task result

**Final verdict: OK** (6 witnesses, 11 names, composes nothing).

## Gate runs
1. `OK`: first run, on the rule and witnesses described below. Nothing changed after it.

## The rule
- Class of `s`: `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- t1 selection `(d, c, w)`: zone sign `d` (quantifier kind `zone_sign`) with `dev_zone_sign_kind d school_crossing`,
  `not dev_zone_sign_end d`, `dev_governs d c`; travel region `c` (quantifier kind `travel_region`) with
  `rel_occupies s c`; crosswalk `w` (quantifier kind `crosswalk`) with `st_entrance_of w c`.
- Applicability: some such `(d, c, w)` exists.
- Obligation: for every such `(d, c, w)`, the whole selection written again (hard rule 3c), not
  (`drv_position_enters_region s w` and some road user `p` with `not same p s`, `not ru_aggregate p vehicle`,
  `rel_occupies p w`, and some travel region `l` with `rel_occupies p l` and
  `dir(l)·dir(c) > 0` read from the `st_lane_direction` x/y components).

## Choices the node left open
None that changed the meaning. The record fixes the selection, the quantifier ("every crosswalk w marking
the entrance…"), and how the side is read (a positive dot product of lane directions). I wrote the
dot-product comparison against a zero `.ratio` literal. No narrowings were declared.

## Witnesses
Two lanes run north–south (lane 1 northbound and governed by the School-Xing sign, lane 2 southbound).
Crosswalk 3 spans both lanes and is recorded as marking lane 1's entrance. The subject car enters the
crosswalk at t = 1 s. Occupancy comes from the footprints.
- forbid: a pedestrian is over lane 1, so the result is violated.
- permit: the pedestrian is over lane 2, so the result is compliant.
- idle: the sign governs only lane 2, so the rule is not applicable.
- blind: the same scene as forbid with `st.lane_direction` masked, so the result is unknown.
- branch_1: there is no other road user, so the result is compliant.
- branch_2: a motor vehicle is in the crosswalk over lane 1, so the result is compliant.

## Why I finished
The gate returned `OK` on the first run. No doubts are left open, so I did not write a `node_report.json`.
