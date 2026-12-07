# NRS_484B_307_12b — task result

## Final verdict
**OK** (10 witnesses, 12 names, composes nothing)

## Gate runs
1. `OK` — first run, on the rule and witnesses as first written. Nothing changed after it.

## How the node is written
- **Class (s1, s2):** `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- **Applicability (t1):** as the record states it: some highway `h` whose region s's footprint overlaps (`rel_occupies`), some lane `L` on `h` (`st_on_way`), and some lane control signal head `g` that governs `L` (`dev_governs`).
- **Obligation (o1 with c1, c2, c3):** for every highway `h` that s overlaps, every lane `L` on `h` that s's footprint overlaps, and every lane control signal head `g` that governs `L`, shows `red_x` and lies ahead of s, s must be at rest (`drv_motion_at_rest s [p.halt_speed_tolerance]`). The obligation restates the applicability's whole selection of `h` and `L` (rule 3c).
- **Facing (c2):** (dev_position(g) − kin_position(s)) · kin_heading(s) > 0, with the components multiplied out and compared with zero.
- **Case `in_red_x_lane`** (`requires .halt`): `when` is the same selection with an existing red_x head ahead; `shown` is at_rest.
- **Purpose:** `[.deviceInstruction]`.

## Choices the node left open
- None that change the meaning. The record's applicability does not include the red_x, facing or occupied-lane conditions (c1–c3), so I put them in the obligation's antecedent as the record's `obligation` text does. No narrowing is declared.

## Witnesses
- There is one straight eastbound highway with two lanes, L1 and L2, both on the highway. s drives along the middle of L1. The signal heads are 180 m along the road (ahead of s) or 20 m along it (behind s).
- forbid / purpose_on / drive: a red_x head over L1 is ahead of s, and s moves at 25 m/s, so the rule is violated.
- creep: the same scene with s at 1 m/s, so the rule is violated.
- halt: the same scene with s at 0 m/s, so s complies.
- permit: a green head is over L1 and a red_x head over L2, and s never touches L2, so s complies.
- branch_1: on L1, a red_x head is behind s and a green head ahead of it, so s complies.
- idle / purpose_off: there are no heads, so the rule does not apply.
- blind: the forbid scene with `dev.governs` masked, so the verdict is unknown.

## Why I finished
The gate returned `OK`. I found nothing wrong with the node and have no doubt left open, so I did not write a `node_report.json`.
