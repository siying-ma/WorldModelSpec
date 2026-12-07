# NRS_484B_250_2: task result

**Final verdict: OK** (22 witnesses; no_effect 1 and 2 checked).

## Gate runs
1. **BUILD_FAIL**: a parenthesis count was wrong in `owed`. I split the exception out into `excepted` and fixed the closing parentheses.
2. **VACUOUS**: the obligation's copy of ex1 (the `dev_governs d x`, `st_lane_enters cg x` and `dev_governs d cg` leaves) moved no witness. Whenever a device was present, the applicability was already false. I added branch_13 and branch_14. In each, s enters two intersection regions recorded on one square at the same instant. Intersection 10 is uncontrolled and nobody is owed precedence there. Intersection 15 is controlled, directly by a signal head in branch_13 and through s's approach lane by a stop sign in branch_14, and v is owed precedence there. Both expect compliant.
3. **WITNESS_FAIL**: branch_13 came out unknown (`absent_atom:st_lane_enters`). Core reads `st_lane_enters` of an intersection region as unknown, and intersection 15 is a travel region that the signal governs. That left the control of 10 unknown. I added `¬st_intersection cg` to ex1's carrier quantifier. Under `st.lane_enters`'s contract a carrier is never an intersection, and `st.intersection` is claimed by ex1's element.
4. **OK**.

## Rule as written
- Class: `ru_aggregate s DEF-NRS-484A-320::vehicle`.
- Applicability: there is an intersection x and a travel region c such that:
  - s enters x (`drv_position_enters_region`);
  - c enters x (`st_lane_enters c x`);
  - s occupied c at the observation before. This is written as `since (occ s x) (¬occ s x ∧ occ s c)`, which at an entry is exactly "on c and outside x at the previous observation";
  - no signal head, stop sign or yield sign governs x or a non-intersection carrier entering x (ex1).
- Obligation: for every (x, c) meeting the same whole selection, ex1 included (rule 3c), there is no vehicle v ≠ s such that all of the following hold:
  - v's approach carrier cv enters x. cv is the carrier v occupies now outside x, or the one it occupied at the observation before its latest entry, written with the same `since` form;
  - no highway carries both c and cv (`st_on_way`);
  - std1: v entered x within the window behind (`onceWithin`), or v is outside x on cv with `st_region_geometry_distance ≤ kin_speed × window`;
  - v is to s's right (`rel_bearing right`);
  - std2: `prim_closest_approach_within` holds and the closest-approach distance is `< clearance`;
  - the pair is not excepted (ex2–ex4). It is excepted where the dot product of the two carriers' directions is `< −tolerance` and one of these holds: s's declared `int.left_turn` at x, v's `sig_turn_indicator` left, v's `sig_hand_signal` left, or v is in x with a heading change since its entry `≥ p.turn_heading_min`, read with step `p.heading_since_step_carla_scene_graph`.

## Choices the node left open
- **"The observation before":** written with the strong `since` described above rather than a time window, so no window parameter was borrowed for it.
- **ex2–ex4 placement:** the record's obligation places them per pair, so they sit inside v's quantifier and are not in the applicability.
- **Intersections as carriers:** I excluded intersections from ex1's carrier quantifier, as described under gate run 3. I did not add the same exclusion to the c and cv quantifiers, which keep the record's `travel_region` kind. Both points are recorded as doubts in `node_report.json`.
- No narrowings were declared.

## Witnesses
- **The node's eight planned witnesses:**
  - forbid, permit, idle and blind;
  - no_effect_1 and no_effect_2 (target and node). The target scenes share one trace: s comes onto lane 11, halts with an inoperative, uncovered, dark signal head governing that lane, then enters.
- **branch_1 to branch_5** (not_applicable): the ex1 device kinds and targets. A signal head governs x; a stop sign governs s's lane; a stop sign governs x; a yield sign governs v's lane; a yield sign governs x.
- **branch_6 to branch_8** (compliant): v approaches from a nearly opposite carrier (cosine −0.96) and the exception is met by v's left turn indicator, v's left arm signal, or s's declared left-turn intention.
- **branch_9** (violated): the carriers are opposed but there is no left turn.
- **branch_10** (violated): v shows a left indicator but is not opposed.
- **branch_11** (compliant): sampled every 50 ms. v entered x and has turned through 150° when s enters.
- **branch_12** (violated): v entered x 1 s before s.
- **branch_13 and branch_14** (compliant): as described under gate run 2.

## Why I finished
The gate returned OK after four runs. The open doubts on ex1, on the c/cv carrier quantifiers (t) and on where ex2–ex4 are placed are in `node_report.json` for review.
