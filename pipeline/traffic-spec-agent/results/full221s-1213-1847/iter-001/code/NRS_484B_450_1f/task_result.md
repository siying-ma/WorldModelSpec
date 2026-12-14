# NRS_484B_450_1f — task result

**Final verdict: OK** (3 gate runs out of 6): 17 witnesses, 26 names, composes nothing. The gate
also said: "reported, not judged: 1 witness(es) not decided with the run's library as the rule-set
members".

## Gate runs
1. **CHECK_FAIL**: `st_lane_enters` was read on carrier `c`, which ranges over `travel_region` and
   is taken from where `s` is, without the lane-first guard. I added `laneFirst`: `st_lane c ∨ ¬∃ lane l.
   rel_occupies s l ∧ st_lane_enters l x`, as the gate's message and the st.lane_enters contract
   prescribe.
2. **VACUOUS**: the guard's inner leaves (`rel_occupies s l` and `st_lane_enters l x`) did no work
   in any witness. I added `branch_11` (violated). In it, `s` is at rest on lane 10, which enters the
   intersection, and a stop sign is recorded as governing only the roadway beneath the lane, which
   is recorded as an approach to the same intersection. Under the guard the lane decides, so no device
   excuses the halt.
3. **OK**.

## How the rule is written
- Class (s1, s3): `ru_subject s ∧ ru_aggregate s DEF-NRS-484A-320::vehicle`.
- Applicability (s9): there is a crosswalk `w` with `st_region_geometry_distance s w ≤ 20 ft`
  (`Units.feet 20`).
- Obligation: `¬ drv_motion_at_rest s (p.halt_speed_tolerance)`, or one of the four `meets_duty`
  exceptions:
  - **s4**: some `u ≠ s` in the traffic aggregate where either
    - `in_path_ahead s u` holds and the surface gap is at most `p.queue_standstill_gap`, or
    - `prim_closest_approach_within s u (horizon)` holds and the closest-approach distance is below
      `p.conflict_clearance`.
  - **s5**: `requiredBy .halt "s"`.
  - **s6**: a `human_direction` device with role `police_officer` and indication `stop` governs a
    travel region that `s` occupies.
  - **s7**, either of:
    - an approach carrier `c` that `s` occupies, which enters intersection `x`, carries the
      lane-first guard, is governed by a stop sign or by a signal showing `circular_red`,
      `red_arrow(any)` or `flashing_red`, and `s` is within `p.stop_point_tolerance` of a stop line
      or crosswalk recorded as marking `c`'s entrance, or of `x`, while not occupying `x`;
    - a railway signal or gate (lights flashing, or gate lowering or down) governs a travel region
      that `s` occupies.
- Purpose: `[.standingOrParking]`. No narrowings declared.

## Choices left open and what I chose
- The surface gap is read as the distance between the bodies (the two-argument
  `rel_surface_gap`), with no component selected.
- The record does not say which s5 rules count. In every witness, `requiredBy` ranges over one
  small set member, `member_halt_at_temporary_control`. Its case requires a vehicle to halt where a
  temporary traffic-control device governs a travel region it occupies. Without a member,
  `requiredBy` would be unknown in every at-rest witness.
- Witnesses beyond the plan: `branch_2` to `branch_11`. Together they exercise:
  - the queue and the closest-approach limbs of s4;
  - s5 and s6;
  - the stop sign with a crosswalk entrance;
  - flashing red with only the intersection within tolerance;
  - `s` inside the intersection (violated);
  - the railway signal's lights and gate, one at a time;
  - the lane-first guard.
- In `branch_1`, only the stop line is recorded as marking the lane's entrance; the crosswalk
  marks none. This makes the stop-line limb the only one that holds there.

## Why I finished
The gate returned OK. One doubt remains, recorded in `node_report.json`: the lane-first guard the
gate requires reads `st_lane` and quantifies over `lane`, but the record does not list `st.lane`
among s7's atoms.
