# NRS_484B_250_1 — task result

**Final verdict: OK** (gate run 3 of 6): 22 witnesses, composes nothing; the no_effect checks for
NRS_484B_250_4_o1/o2/o3 passed on their target/node witnesses.

## Gate runs

1. **WITNESS_FAIL**
   - `blind` came out unknown because of `absent_atom:st_lane_enters`, not because of the masked
     `dev.governs`. The device check's carrier quantifier (over travel regions entering x)
     included x itself, and x has no entrance record.
     Fix: the same "a carrier is no intersection" guard the approach carriers already use.
   - `branch_3`: the adapter lint rejected a vehicle that had a yaw rate but kept its heading.
     Fix: the heading now turns 4.5° per 50 ms scene at 90 deg/s, using a sin/cos table in
     millionths.
2. **VACUOUS**: three groups of leaves did not change any witness's verdict:
   - the lanes-first guard leaves for s and for v (`rel_occupies`/`st_lane_enters` on `l`, `l2`);
   - the obligation's copy of the device check.

   Added `branch_11` and `branch_12`:
   - `branch_11`: s and v approach on roadway segments recorded as entering x. Each also touches a
     lane recorded as entering no intersection.
   - `branch_12`: a stop sign governs another intersection and that intersection's own approach
     lane.
3. **OK**.

## How the record is written, and the choices it left open

- **Applicability** (follows the record's applicability text): ∃ intersection x, ∃ travel region c:
  s's approach carrier into x is c (lanes first), and no official traffic-control device controls
  x.
  - **Approach carrier:** s occupies c, c enters x, and either c is a lane (`st_lane`) or no lane s
    occupies enters x.
  - **Control (g6):** an uncovered traffic signal head, a stop sign or a yield sign governs x or a
    carrier entering x.
- **Obligation** (follows the record's obligation text): for every x and c selected in the same way
  (rule 3c), `drv_position_enters_region s x` implies that no vehicle v is owed the right of way.
  - **Owed to (g4):** v is not s, belongs to the vehicle aggregate and occupies x. For some carrier
    c′, v has occupied x at every observation (`since`) after one where it occupied x with c′ as its
    approach carrier (lanes first). c′ lies on a highway that c does not lie on.
  - **Exception:** this does not hold where the g7–g10 exception does: c and c′ are opposed (the dot
    product of their lane directions is below −`p.oncoming_heading_tolerance`), **and** at least one
    of these holds:
    - s's `int.left_turn` at x;
    - v's left turn indicator;
    - v's left arm signal;
    - v's `drv_motion_heading_change_since_entry` ≥ `p.turn_heading_min`, with step
      `p.heading_since_step_carla_scene_graph`.
- **Choice 1: a carrier is never an intersection.** I added `¬ st_intersection` to the carrier
  reading, both for approach carriers and for carriers a device governs. This is not a narrowing:
  the `st.lane_enters` contract says carriers are lanes, roadways, shoulders or bicycle
  lanes/paths. Without the guard, x's missing entrance record makes the formula unknown whenever a
  vehicle is wholly inside x.
- **Choice 2: where the exception sits.** The g7–g10 exceptions (`lifts_duty`) are written negated
  inside the obligation, per vehicle v and carrier c′, as the record's obligation states. The
  skeleton's docstring listed them under the applicability, but they speak of the vehicle the duty
  is owed to, and the planned scenarios `branch_1` and `no_effect_*_node` need the rule to apply
  with no v present.
- **Choice 3: when signals and intention are read.** Signals and the declared intention are read at
  the judged observation, the one at which s enters x.
- **No narrowings declared.** `narrowings` stays empty.

## Why I finished

The gate returned OK, and the doubts that remain are in `node_report.json` (carrier guard;
placement of the exceptions; only v's heading change is read for g10).
