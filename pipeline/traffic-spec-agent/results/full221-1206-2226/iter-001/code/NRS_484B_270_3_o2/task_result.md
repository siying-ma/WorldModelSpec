# NRS_484B_270_3_o2 — task result

**Final verdict: OK** (gate run 1 of 6: `OK — 16 witnesses, 19 names, composes nothing`).

## Gate runs
1. `OK`. No further changes were needed.

## How the rule is written
- **Class (b3):** `ru_aggregate s "DEF-NRS-484A-130::motor_vehicle"`.
- **Applicability (b5):** some region of kind `bicycle_lane_or_path` that `s` occupies (`rel_occupies`).
- **Obligation:** the b4 duty, written as `s` occupying no bicycle lane or path, `or`-joined with the exceptions. Every exception's kind is `meets_duty`:
  - **The DEF-NRS-484A-260 stop exception (b4):** `drv_motion_at_rest`(p.halt_speed_tolerance), and a `stop_sign`, or a `traffic_signal` showing circular_red / red_arrow(left|right|straight|u_turn) / flashing_red, governs (`dev_governs`) a `travel_region` that `s` occupies.
  - **(a) b7:** `within` or `onceWithin` p.driveway_access_time, `s` occupies a `driveway_or_alley_entrance` whose kind is `alley` or whose private attribute is true.
  - **(b) b8:** `ru_aggregate s DEF-NRS-484A-320::vehicle` ∧ `ru_disabled s`.
  - **(c) b9:** `onceWithin` p.conflict_avoidance_time, some user `o` ≠ `s` in the DEF-NRS-484A-285::traffic aggregate for which `prim_closest_approach_within` holds and `prim_closest_approach_distance` < p.conflict_clearance (both primitives use horizon p.conflict_horizon).
  - **(d) b10:** `fact.on_official_business [s]`. **(f) b13:** `fact.emergency_at_hand [s]`.
  - **(e) b11:** a `human_direction` device with role police_officer governs a travel region `s` occupies. `s` complies if it is at rest when the indication is stop, or not at rest when the indication is proceed, slow or turn(any direction).
- **Cases:** the record's seven cases.
  - `halted_for_device_in_bicycle_lane` (requires halt): `when` is the device situation with exceptions (a)–(f) negated; `shown` is at_rest.
  - Each permits case: `when` is its exception's formula; `shown` is `s` occupying a bicycle lane or path.

## Choices the node left open
- I added no narrowings. The record stated every reading itself: "any direction" for red_arrow, and the turn indication as a group.
- I wrote the duty term `¬(occupies a bicycle lane)` explicitly beside the exceptions, which matches the skeleton's "beside the duty". The applicability already makes it false wherever the rule is engaged, but it keeps b4 visible in the obligation.

## Witnesses
- **The ten planned witnesses**, built on a bicycle lane (y 0–2 m) with a general lane north of it. Every scene declares both facts false and records the subject as not disabled, so the exceptions are decided rather than unknown.
- **Extra branches:**
  - `branch_4`: a head-on conflict with a wrong-way car, then a swerve into the bicycle lane.
  - `branch_5`: official business.
  - `branch_6`: police stop, car at rest.
  - `branch_7`: police proceed, car moving.
  - `branch_8`: emergency.
  - `branch_9`: exiting a public alley, which exercises `onceWithin` and kind `alley`.

## Why I finished
The gate returned OK on the first run, and no doubt about how the record maps its spans is left open.
