# NRS_484B_307_8c — task result

## Final verdict: OK

`OK — 13 witnesses, 25 names, composes NRS_484B_307_8a_o1`

## Gate runs

| # | counted | verdict | what changed after |
|---|---|---|---|
| 0 | no (skeleton) | CHECK_FAIL (no `.rule NRS_484B_307_8a_o1`) | wrote the rule and the witnesses |
| 1 | yes | OK | — (finished) |

## The rule

- **Class (f3):** `ru_aggregate` traffic ∧ vehicle.
- **Selection of the intersection `x` and approach lane `c` (`selection c x`)**:
  - `st_lane_enters c x`;
  - **f2:** `.since (rule 8a_o1 ∧ (occ s c ∨ occ s x)) haltEvent`. `haltEvent` is: s at rest (`drv_motion_at_rest`, p.halt_speed_tolerance), occupying c and not x, under steady red alone on c.
  - **f1/f4, steady red alone:** some traffic head governing c shows circular_red, and no traffic head governing c shows any other `SignalIndication` spelling.
  - **f6:** s is not at rest, or it occupies x. Also, steady red alone holds now, or held when s entered x (`drv_position_enters_region`) and s has occupied x since.
  - **f5:** c lies on a highway h0 (`st_on_way`). Then either the right alternative or the left one holds:
    - **Right (f5, f7, f8):** c's ordinal equals its count, and `int.right_turn` at x. The intersecting highway h (x lies on it, c does not) either has no one-way roadway and no median on it, or carries a one-way roadway whose direction is to the right of c's. "To the right" is a cross product of the `st_lane_direction` unit vectors below zero.
    - **Left (f9, f10, f11):** no lane is c's left neighbour, a one-way roadway lies on h0, and `int.left_turn` at x. The intersecting highway carries a one-way roadway pointing to the left (cross product above zero).
- **Applicability:** ∃ intersection x ∃ lane c, `selection c x`.
- **Obligation (f12–f14):** ∀ x ∀ c, `selection c x` → for every road user o ≠ s that is protected, it is not the case that s and o are in conflict while s is neither at rest nor decelerating at ≥ p.conflict_response_deceleration. The x/c selection is restated in full (rule 3c).
  - **Protected pedestrian:** a member of the pedestrian aggregate on a crosswalk at x, or in x. The crosswalk is at x when it is `st_entrance_of` a travel region entering x. It must be directed (`dev_governs_crossing`) by a pedestrian head showing walk or flashing don't-walk, or by a traffic head showing circular_green.
  - **Protected traffic:** a member of the traffic aggregate on a travel region entering x that a head shows green on (circular_green or a green arrow), or in x having entered it from such a carrier.
  - **Conflict:** `prim_closest_approach_within` and `prim_closest_approach_distance` below the clearance. The pedestrian horizon and clearance apply to a pedestrian, the conflict horizon and clearance otherwise.
- **Case `turn_on_red` (permits):** `when` is the obligation (s yields), and `shown` is s not at rest (it proceeds).
- **Purpose:** `deviceInstruction`.
- **Narrowings:** none declared.

## Choices the node left open

1. **The carrier c is quantified over `lane`.** Both alternatives need a lane (ordinal or left neighbour). `st.travel_region` is used for the protected road user's carrier and for the carrier a crosswalk marks.
2. **f9 "on a one-way highway".** `st.on_way` relates a region only to a highway, so this is written as "c's highway carries a one-way roadway". That is weaker than the record's "c lies on a one_way_roadway", and it is recorded as a doubt.
3. **Leftmost is written as "no lane is c's left neighbour".** I used `st_lane_adjacency` with side `left` rather than comparing the ordinal with a literal 1, which would have needed a literal the node does not declare. By the atom's contract the two are equivalent.
4. **The protected road user's carrier has no lane-first guard.** Recorded as a doubt.
5. **A pedestrian in x itself** counts as protected when any directed crosswalk at x exists. Recorded as a doubt.
6. **The "other indications" list includes `unknown` and `dark`.** Recorded as a doubt.

## Witnesses

All six planned witnesses are built:
- **forbid:** a pedestrian under walk on the exit-leg crosswalk; closest approach 1.24 m against a 3 m clearance.
- **permit**
- **idle:** circular_green, no halt.
- **blind:** `dev.traffic_signal` masked.
- **purpose on/off:** the same scenes, with the devices and without.

Seven branch witnesses exercise the alternatives:
- **branch_1:** a pedestrian in x itself, with the crosswalk directed by a traffic head's circular_green.
- **branch_2:** a car that entered x from its green approach.
- **branch_3:** a car on its green approach while s is still on its lane and moving.
- **branch_4:** the signal turns green after s entered on red.
- **branch_5:** s at rest inside x, so it complies.
- **branch_6:** the cross street is one-way to the right.
- **branch_7:** a left turn from the leftmost lane of a one-way highway onto a street that is one-way to the left.

## Why I finished

The gate returned OK on the first counted run. Four doubts I could not settle are recorded in `node_report.json` (spans f9, f14, f13 and f1).
