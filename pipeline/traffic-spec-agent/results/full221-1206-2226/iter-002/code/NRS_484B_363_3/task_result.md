# NRS_484B_363_3 — task result

**Final verdict: OK** (28 witnesses, 17 names, composes nothing).

## Gate runs
0. (Skeleton, not counted) UNUSED_CLAIM on every claim. I ran it by mistake before editing.
1. **VACUOUS**: three obligation leaves were never exercised: `dev_governs bf r` and
   `dev_speed_limit_beacon_flashing bf` (xd3), and `prim_conditions_hold z s` (xe2). In my
   occasion witnesses the beacon flashed, or the sign's window held, at the recognition instant
   itself. That instant is also under way, so the "now" reading already decided the exception and
   the "throughout" reading was redundant. Fix: I added `branch_15` (the beacon flashes only at
   t = 11–12 s and is dark at recognition) and `branch_16` (the sign's window ends while the turn
   is under way). Both expect violated. The rule was not changed.
2. **OK**.

## How the rule is written
- s1: `ru_aggregate(s, "DEF-NRS-484A-320::vehicle")`.
- o1: `rises(drv_motion_turns_to_opposite_direction(s; p.u_turn_window, p.u_turn_heading_min))`.
  The duty is judged once, when the turn is recognized.
- Occasion: under way is `|kin_yaw_rate(s)| > p.yaw_rate_resolution`. A `some_moment` span is
  written `onceWithin(time, W, s, U ∧ φ)` and a `throughout` span
  `¬onceWithin(time, W, s, U ∧ ¬φ)`, both as rule 6b gives them.
- c1, the zone pair: `∃ travel_region r, ∃ zone_sign z`, with kind ∈ {school, school_crossing},
  not an end sign, and governs(z, r).
  - In the applicability: s occupies r at the observation, or at some moment of the window. This
    follows the record's applicability.
  - In the obligation: the same selection is bound again, and s's occupancy of r is read at some
    moment of the window (rule 3c).
- xa: a child is present when some road user c has `ru_child`, occupies a highway region w, and
  some travel region r2 that z governs lies on w (`st_on_way`) with
  `prim_region_gap_along(c, r2, r2) = 0`. The exception holds when no child is present now and
  none is present throughout the turn.
- xb, xc: the two assumptions must be true. They are trace-wide, so they sit in the applicability
  only.
- (d): a beacon governs r (xd1, read at the observation), `asm.pupils_in_class_hours` holds
  (xd2), and every beacon governing r is not flashing, now and throughout (xd3).
- (e): no beacon governs r (xe1), and `prim_conditions_hold(z, s)` is false now and throughout
  (xe2).
- Exceptions (a), (d) and (e) speak of the zone pair. They are therefore negated inside the pair's
  quantifiers, in both the applicability and the obligation.
- The kinds `st.highway`, `st.travel_region`, `dev.zone_sign` and `dev.speed_limit_beacon` are
  carried by the quantifier kinds. The gate accepted this as use of those claims.

## Choices the node left open
- None that changes the reading, so `narrowings` is empty.
- Every witness judges only the recognition instant: `window = (14000, 14000)`.
- In the witnesses (not in the rule):
  - `branch_2` uses a speed-zone sign to stand for "no school zone sign".
  - The extra branches test single leaves:
    - `branch_7`: end sign.
    - `branch_8`: beacon present, so (e) cannot hold.
    - `branch_9`: pupils not in class.
    - `branch_10`: outside the operating period.
    - `branch_11`: the sign governs another stretch.
    - `branch_12`: child off the street.
    - `branch_13`: child on another street.
    - `branch_14`: no turn, flashing beacon.
    - `branch_15` and `branch_16`: as described under gate run 1.

## Why I finished
The gate returned OK. I have no open doubt about the node's mapping, so I wrote no
`node_report.json`.
