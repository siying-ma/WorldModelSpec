# NRS_484B_307_7a_o2 — task result

**Final verdict: OK** (10 witnesses, 15 names, composes nothing)

## Gate runs
1. **OK**: the first full writing of the rule and its 10 witnesses.
2. **OK**: a re-run after I changed only the rule file's header comment, where I recorded the reading.

## How the rule is written
- **Class of `s`:** `ru_aggregate s DEF-NRS-484A-285::traffic` ∧ `ru_aggregate s DEF-NRS-484A-320::vehicle`.
- **Applicability:** `existsRegion intersection x`, then one of two branches:
  - **approach:** `s` overlaps a travel region `c` that is not an intersection and that enters `x`. A traffic signal head `h` governing `c` shows `flashing_yellow_arrow` (left, right or u_turn), and `s` does not overlap `x`.
  - **within:** `since (occupies s x) (enters_region s x ∧ since (enters_region s x) Q)`, where `Q` is the carrier-and-arrow condition. Because entry is an event, the inner `since` holds exactly when `Q` held at the latest entry or at the observation just before it.
- **Obligation:** for every intersection `x`, if the whole applicability selection (`facingAt`) holds there, then every road user `u` other than `s` that is in a conflict is yielded to:
  - **pedestrian conflict:** `u` is a pedestrian, the lawful-presence assumption holds, and `u` is within `x` or within a crosswalk `k` that marks the entrance (`st_entrance_of k a`) of a travel region `a` entering `x`. The danger of a crash uses `prim_closest_approach_within` and `prim_closest_approach_distance`, with the pedestrian-crossing horizon and clearance.
  - **other-traffic conflict:** `u` is traffic, is not a pedestrian (the record's "otherwise"), the lawful-use assumption holds, and `u` is within `x`. The danger of a crash uses the conflict horizon and clearance.
  - **yielding:** `drv_motion_at_rest s (p.halt_speed_tolerance)`, or `kin_accel_longitudinal s ≤ −p.conflict_response_deceleration`.

## Choices the node left open
- I read "vehicular traffic" as the **conjunction** of the two aggregates. This is recorded as a doubt.
- I read the two assumptions inside the conflict antecedents, next to the presence each one qualifies. This is recorded as a doubt.
- I declared no narrowings.

## Witnesses
- **Planned:** `forbid`, `permit` (halts inside the intersection while in conflict, then completes the turn), `idle` (steady red arrow) and `blind` (forbid with `dev.traffic_signal` masked).
- **Added:**
  - `branch_1`: brakes at 3 m/s², compliant.
  - `branch_2`: pedestrian on the adjacent crosswalk, violated.
  - `branch_3`: pedestrian within the intersection, violated.
  - `branch_4`: on the approach lane with a crossing car in the intersection, violated.
  - `branch_5`: the arrow is shown only by a head governing the intersection itself, not applicable.
  - `branch_6`: pedestrian on the crosswalk well clear of `s`'s path, compliant.

## Why I finished
The gate returned OK, and the rule states what the node records. I wrote `node_report.json` with two doubts that remain open: the s1 class conjunction, and where the l1/l2 assumptions are read.
