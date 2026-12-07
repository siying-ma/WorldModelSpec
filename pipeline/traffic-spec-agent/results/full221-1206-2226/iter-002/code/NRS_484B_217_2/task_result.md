# NRS_484B_217_2 — task result

**Final verdict: OK** (12 witnesses, composes NRS_484B_413_2)

## Gate runs

1. `BUILD_FAIL`: a type mismatch in the witness file's inline `let sc := fun …` trace builder.
   I split it into the top-level `sceneAt`, `sparseTimes` and `denseTimes`.
2. `WITNESS_FAIL`: branch_1 and branch_7 came back unknown, `absent_atom:st_lane_adjacency`. I had
   recorded the opposing lane as each lane's left neighbour. Core's `st_lane_left_of` /
   `st_lane_right_of` read a neighbour *of the same direction*, and with no ordinal or count the
   right side stayed unknown inside NRS_484B_413_2's lane-change test. Fix: no neighbour recorded
   between opposing lanes; each lane is ordinal 1 of 1, so adjacency is decided.
   (An accidental identical re-run was not counted.)
3. `WITNESS_FAIL`: branch_8 came back compliant. In that version the car moved from the inner
   opposing lane to the outer one, against their direction. NRS_484B_413_2's lane-change branch
   does not engage there. I rebuilt branch_8 (see below).
4. `OK`.

## How the rule is written

- Class: `ru_aggregate(s, DEF-NRS-484A-320::vehicle)`.
- Applicability (a4/a5): there is a lane m with `selection m`, and m is either governed by a
  no-passing zone sign that is not an end sign, or carries the yellow solid / double_solid /
  solid_broken striping on its left.
  - `selection m`: some highway h with st.on_way(m, h); some lane l0 the subject occupies on h;
    moves_along(s, m) and not moves_against(s, m); `prim_region_gap_along(s, m, m) = 0`.
- Obligation (a3 plus the exceptions, `meets_duty` beside the duty): for every lane l, if the
  subject occupies l and moves against it, then
  `strip ∧ signalAtEntry l ∧ noImpediment ∧ (toAdjoiningHighway ∨ (leftTurn l ∧ rule NRS_484B_413_2 ∧ safe))`.
  This is subsection 3 ∨ subsection 4 with their shared conjuncts factored out. It is logically
  equivalent: b4 and c7 are the same bound, and both subsections need the striping and the left
  signal at the entry.
- `strip` rebinds m with the whole `selection` and requires the striping. The applicability's
  "sign or striping" disjunction is absorbed: conjoined with the striping, it is the striping.
- `signalAtEntry l` = `since(occ l, enters_region(s, l) ∧ (indicator left ∨ hand signal left))`.
- `toAdjoiningHighway` = `within .time p.left_turn_completion_time`, the subject occupying some
  intersection.
- `leftTurn l` = `within .time p.left_turn_completion_time`,
  heading_change_since_entry(s, l; step `p.heading_since_step_carla_scene_graph`) ≥ p.turn_heading_min.
- `noImpediment` = no road user u that is
  - in the traffic aggregate, and
  - oncoming (`rel_oncoming`, p.oncoming_heading_tolerance) or following (`rel_same_direction`,
    p.following_heading_tolerance, and `rel_bearing(s, u, behind)`), and
  - comes within p.yield_critical_gap to a closest approach below p.conflict_clearance.
- `safe` is the same test against every road user, within p.conflict_horizon.
- No `same` exclusion of the subject is needed: its relative velocity to itself is zero, so
  `closestApproach` is `none`, i.e. false.
- No narrowing of my own; the c1 residue is the record's.

## Witnesses

| witness | verdict | what it is / what it exercises |
|---|---|---|
| forbid | violated | the no-passing sign, no striping, no signal |
| permit | compliant | stays in lane m |
| idle | not applicable | no sign, broken white line, passing a slower car |
| blind | unknown | forbid with `dev.governs` and `st.lane_marking` masked |
| branch_1 | compliant | striping, left indicator, turn into a driveway |
| branch_2 | violated | an oncoming car: closest approach 3.8–4.6 s ahead, inside the critical gap but outside the conflict horizon, so only the impediment test fails |
| branch_3 | violated | no signal |
| branch_4 | violated | a standing pedestrian: fails `safe` only |
| branch_5 | violated | a following car: the `same_direction` / `behind` limb |
| branch_6 | compliant | straight on into an intersection: subsection 3's b2 limb |
| branch_7 | compliant | hand signal only |
| branch_8 | violated | NRS 484B.413 not complied with: the c5 composition leaf |

- The car is sampled every 50 ms from the observation before it enters the opposing lane. That is
  what the heading-change step allows.
- branch_8 is a test of the composition, not a driving pattern. A 2.6 m wide vehicle moves from
  the outer to a narrow (2.5 m) inner eastbound lane, a same-direction lane change. At that same
  observation its body reaches the opposing lane: a lateral move of 2.65 m within one 50 ms
  interval. Its left indicator is lit only over the last 2.7 m of path, so NRS_484B_413_2 is
  violated there.

## Choices the node left open

- I wrote the two exceptions factored, as equivalent to the record's two-way disjunction (above).
- `rel_bearing` "longitudinal component negative" is written with the Boolean `rel_bearing … "behind"`,
  which is exactly `v.1 < 0`.

## Why I finished

The gate returned OK. One doubt about c5 is filed in `node_report.json`. NRS_484B_413_2 engages
only at a same-direction lane change or at an intersection turn, and an intersection turn already
satisfies subsection 3. So the c5 composition decides only when a same-direction lane change and
the entry into the opposing lane fall on the same observation.
