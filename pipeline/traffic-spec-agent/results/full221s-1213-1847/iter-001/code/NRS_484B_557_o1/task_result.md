# NRS_484B_557_o1 — task result

**Final verdict: OK** (gate run 1 of 6: `OK — 10 witnesses, 12 names, composes nothing`).

## Gate runs
1. `OK` — first run, on the rule and the witnesses as written below. Nothing changed after it.

(Before that, one shell call with a pipe was refused by the hook; it was not a gate run.)

## How the rule is written
- **Class (r4):** `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- **Crossing selection (r1–r3, r5 event)**, the same formula `selectsC` in the applicability
  (`existsRegion railway_crossing c`) and the obligation (`forallRegion railway_crossing c`, as an
  antecedent), following rule 3c:
  - `st_railway_crossing_kind c railroad`
  - `drv_position_enters_region s c`
  - `since (rel_occupies s c) (governedApproach ∧ ¬rel_occupies s c)`. On an entry, this is the
    approach condition at the observation just before the entry, which is what the record says
    ("at the observation before"). Core has no `previous` operator, and this `since` steps back
    over exactly the entry observation.
  - `governedApproach`: a `stop_sign` device d `dev_governs` a `travel_region` l, s
    `rel_occupies` l, and some `highway` h has `st_on_way l h` and `st_on_way c h`.
- **Act (r5):** `drv_motion_at_rest s [p.halt_speed_tolerance]`, with
  15 ft ≤ `st_region_geometry_distance s c` ≤ 50 ft. The literals are written as `Units.feet 15` and `Units.feet 50`.
- **Search (obligation):** `since (occupies s c) (since (dist ≤ 50 ft ∧ ¬occupies s c) act)`.
  - The outer `since` evaluates the search at the observation before the entry.
  - The search ends at the latest observation farther than 50 ft (a new approach starts there).
  - It also ends at any earlier occupancy of c. Every such occupancy comes after the previous entry (or is that entry), and no act is possible on c because the distance there is 0. So this ends the search exactly where "the previous entry" does.
  - It is false when it reaches the recording's start, which gives violated.
  - It is unknown where an unobserved speed, distance or occupancy leaves it open, because `since` is three-valued.
- **Purpose:** `purposes := [.deviceInstruction]`.
- **Narrowings:** none of my own. The record's narrowings are not restated.

## Witnesses
- **Shared layout:** highway 1; eastbound approach lane 2 (with stop sign 10 where the scene has one); westbound lane 4; railroad crossing 3 at x ∈ [0, 10].
- **s:** a 4 m motor vehicle heading east. Observations are 1 s apart.
- **Planned witnesses**, all with the planned verdicts:
  - forbid, permit (halt with the front 8 m from the crossing), idle (the sign governs lane 4 only), blind (st.region_geometry masked; halt 10 m out), branch_1 (halt 2 m out), history_boundary (the recording starts 10 m out, moving), purpose on/off (the same scenes with and without the sign).
- **Added witnesses:**
  - `branch_2`: a streetcar crossing → not applicable.
  - `branch_3`: the governed lane lies on a different highway from the crossing → not applicable.

## Choices the node left open
- How to state "at the observation before" without a `previous` operator: `since` over the occupancy of c, as described above.
- How to state "the previous entry" as a bound: blocking on any occupancy of c, which is equivalent as argued above.

## Why I finished
The gate returned `OK` on the first run. The rule states the record's applicability and obligation
as written. I have no open doubt about the node's mapping.
