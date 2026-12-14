# NRS_484B_257_2_o2 — task result

**Final verdict: OK** (19 witnesses, composes nothing), after 2 gate runs.

## Gate runs
1. `VACUOUS` — the `st_lane_enters l x` leaf of the lanes-first guard (no lane the road user occupies
   enters x) was exercised by no witness, for s (in the applicability and again in the obligation's
   selection of x) and for v (`l2`, obligation). Added witnesses:
   - `branch_8` (violated): s's and v's approaches are directed roadway segments, and each body also
     overlaps a departure lane that enters no intersection.
   - `branch_9` (not_applicable): s's lane into x has no sign, and a signed roadway segment entering x
     is recorded beneath it. Lanes first, so s's approach is the unsigned lane.
   - `branch_10` (compliant): v's lane carries a stop sign and the roadway segment beneath it has
     none. Lanes first, so v is obligated.
2. `OK`.

## How the rule is written
- Class: `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
- Applicability: there is some intersection x that s occupies and has occupied since it occupied an
  approach carrier into x governed by a stop sign or a yield sign (`since`), with the carriers taken
  lanes first. No highway h has `drv_road_priority_way_at x h`, `drv_control_stop_go_signal_operating x`
  does not hold, and the police exception does not apply. The police exception (t01) is: s is a member
  of `DEF-NRS-484A-285::traffic`, and a `human_direction` device with role `police_officer` governs a
  travel region s occupies.
- Obligation: `situation → at_rest s`. The situation repeats the whole selection of x (rule 3c, with
  t02 and t09 included because they speak of x). It also requires some user v other than s, a vehicle,
  in one of two conflicts:
  - (a) v occupies x and has done so since occupying a non-yield-controlled approach carrier (lanes
    first), and the closest approach is within `p.conflict_horizon` and below `p.conflict_clearance`.
  - (b) v is not in x but on such a carrier, and the closest approach is within `p.yield_critical_gap`
    and below `p.conflict_clearance`.
- Case `unobligated_vehicle_conflict`: requires halt, with `when` = the situation and `shown` =
  `drv_motion_at_rest`. Purposes: `deviceInstruction`.

## Choices left open
- I applied the lanes-first guard (from the `st.lane_enters` contract) to v's approach carrier `c2`
  as well as to s's. The record says "lanes first" only for s's carrier, but the contract requires
  the guard wherever a rule ranges a carrier over `travel_region`.
- I passed the closest-approach primitives as `[s, v]`. The result is the same in either order.
- I declared no narrowings: every span is written as the record maps it.

## Witness geometry
- All witnesses have 3 instants, 0.4 s apart, with window 0–800 ms. s is a 5.5 m car heading north
  that straddles the entrance at the first instant.
- In forbid, halt, drive and creep, v drives west at 15 m/s on h's unsigned east approach. In every
  version of s's motion (at rest, 3 m/s, 0.5 m/s), the closest approach is about 1.2 s away at 1.4–2.0 m.
  That is within the 5 s gap and below the 2.5 m clearance.
- `forbid` uses the drive motion: s's halt before entering comes before the recording.

## Why I finished
The gate returned OK. I'm leaving one doubt open about t12–t14, recorded in `node_report.json`: the
conflict test depends on the subject's own velocity.
