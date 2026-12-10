# NRS_484B_250_2 — task result

**Final verdict: OK** (gate run 4 of 6): 22 witnesses; no_effect 1 (`NRS_484B_250_4_o1`) and 2
(`NRS_484B_250_4_o2`) checked on their target/node witnesses.

## Gate runs

1. **WITNESS_FAIL**: the highway structures (21–23) were point structures. Where occupancy is
   observed, every structure needs a boundary. *Change:* highways became rectangles.
2. **WITNESS_FAIL**: in branch_6, o's yaw rate did not match its constant heading (trace lint).
   *Change:* rebuilt branch_6 with consistent kinematics. o drives south through x, then turns 25° at
   each of the last two 50 ms samples (500 deg/s), so it has turned 50° since its entry. Vehicles are
   smaller (2 m × 1 m) so that the bodies do not overlap while the centres still close to 1.78 m.
3. **VACUOUS**: 11 leaves flagged:
   - s's lanes-first guard, in both the applicability and the obligation.
   - The obligation's copy of "x is controlled", read through carriers.
   - The yield-sign-through-carrier leaf in the applicability.

   *Changes:*
   - The guard is logically idle in the applicability's existential: a lane s occupies that enters x
     is itself a carrier. I dropped it there and kept it in the obligation, where the carrier is
     universal.
   - Added branch_11: s on lane c1 over a roadway approach segment on another highway. The rule is
     compliant only because the guard is there.
   - Added branch_12/13/14: a stop sign, a yield sign and an uncovered signal head, each governing
     only a departure lane that enters no intersection. Each is violated.
4. **OK**.

## How the node is written

- **Class:** `ru_aggregate s DEF-NRS-484A-320::vehicle`. The same atom is used for o.
- **Applicability:** some intersection x has a travel region c that s occupies and that enters x
  (`st_lane_enters`), and x is not controlled.
- **Controlled (s7):**
  - An uncovered `traffic_signal`, a `stop_sign` or a `yield_sign` governs either x itself (`same g x`)
    or a travel region g that enters x.
  - This is carried, negated, in the applicability and again in the obligation's selection of x
    (rule 3c).
- **Obligation:** the rule quantifies over every intersection x and every travel region c. Where
  `approach(s,c,x)` holds, x is not controlled and s enters x (`drv_position_enters_region`), there is
  no vehicle o ≠ s that meets all of these:
  - o is on s's right (`rel_bearing s o right`).
  - It is in conflict with s: `prim_closest_approach_within` with `p.conflict_horizon`, and
    `prim_closest_approach_distance` < `p.conflict_clearance`.
  - It comes from a carrier c2:
    - o enters x from c2 at some observation within `p.simultaneous_entry_time` behind
      (`onceWithin`) or ahead (`within`) of s's entry.
    - c2 lies on a highway that c does not lie on (`st_on_way`).
    - The opposed-left-turn exception does not hold.
- **Approach (lanes first):** u occupies c, c enters x, and either c is a lane (`st_lane`) or no lane
  that u occupies enters x.
- **Exception (s8–s11):** the record's obligation places it per vehicle o. It holds where the dot
  product of the `st_lane_direction` unit vectors of c and c2 is below −`p.oncoming_heading_tolerance`,
  and any one of these is true:
  - s's `int.left_turn` at x is declared.
  - o's `sig_turn_indicator` shows left.
  - o's `sig_hand_signal` shows left.
  - o has entered x at some point so far (`since tt (enters o x)`), and
    `drv_motion_heading_change_since_entry(o, x; p.heading_since_step_carla_scene_graph)` ≥
    `p.turn_heading_min`.
- **Operationalization s2:** the time windows over `drv.position.enters_region` described above.
- **Narrowings:** none of mine. Residues, abstractions and declarations are unchanged.

## Choices the node left open

- **When the exception is read:** at s's entry (the judged observation). This also keeps the declared
  intention out of any look-ahead window.
- **The "once o has entered x" guard:** written as `since tt (enters o x)`. Where o has not yet
  entered, the turn limb is then false instead of unknown.
- **o's carrier:** taken lanes first, like s's (per the `st.lane_enters` contract), and read at o's
  entry observation.
- **s's carrier guard in the applicability:** left out as idle (see run 3).

## Why I finished

The gate returned OK. I wrote `node_report.json` with the doubts I could not settle: where the
exceptions are placed, and whether the opposed-left-turn exception can ever bite under the record's
reading.
