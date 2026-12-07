# Plan — batch 18 (NRS 484B.267(2)(b)–(f), NRS 484B.270(1), (2)(a), (2)(b))

There are 12 nodes in `blueprint.jsonl`. `aggregates.jsonl` is empty: these laws need no aggregate of their own, and every road-user class they use is already admitted. In the last validator run, 11 nodes are accepted and 1 is returned (`NRS_484B_267_2f_o2`, explained below). `NRS_484B_267_2e` is accepted as a gap record.

## Nodes

**NRS_484B_267_2b — "Proceed with caution".** Decision: split into an obligation span "(b) Proceed" and a standard span "with caution". "Proceed" is read as not `drv.motion.at_rest`. "With caution" is a surrogate: no closest approach to the emergency or regulatory vehicle within `p.conflict_horizon` below `p.conflict_clearance`. The shared 267 trigger has these parts:
- "Approaching" means a closest approach within `p.siren_warning_horizon` below `p.siren_warning_clearance`, whichever party moves.
- "Preparing to move" uses the definition in subsection 4.
- The flashing lights come from DEF-NRS-484A-480-3: a red flashing lamp visible from the front.
- The "including, without limitation" list is a residue with scope none.
- The law-enforcement direction is a `lifts_duty` exception.

Reason: the text gives no measure of caution, and conflict avoidance toward the protected vehicle is the closest observable stand-in. Reversal signal: an accepted library definition of "caution", or a sibling 267 node that reads caution through speed instead of clearance.

**NRS_484B_267_2c — "Be prepared to stop".** Decision: the obligation span is "to stop", with stop meaning complete cessation of movement (DEF-NRS-484A-255), as `drv.motion.at_rest`. "Be prepared" is a surrogate: s can stop short of the protected vehicle in its path ahead. That means the gap is at least the distance covered at `kin.speed` over `p.perception_reaction_time`, plus the braking distance at `p.stopping_deceleration_dry`. Reason: "prepared" is a capability, and the stopping-distance envelope is its standard observable form. Reversal signal: a definition of "stop" in the run that means slowing rather than coming to rest, or a reviewer reading "prepared" as a speed cap.

**NRS_484B_267_2d — not drive abreast of or overtake.** Decision: this applies only when the protected vehicle is moving (not at rest) in the same direction (`rel.same_direction`, `p.following_heading_tolerance`). It is violated by longitudinal overlap ("abreast") or by `drv.interaction.passes_from_behind` ("overtake"). Reason: both verbs have direct observable readings in the library. Reversal signal: a reading of "abreast" that requires lateral adjacency in a neighbouring lane, rather than any longitudinal overlap.

**NRS_484B_267_2e — drive in a lane not adjacent to the lane of the protected vehicle.** Decision: this is a gap record. "Adjacent" needs a relation between two lanes that lie side by side and share a boundary. `st.lane_adjacency` only counts lanes in a direction, `st.centre_line` covers only the centre marking, and `st.region_geometry` has no adjacency predicate. The proposed atom is `st.lane_beside` (distinction: place). "If possible" is read through `p.pull_over_time`. The "unless ... unsafe or impossible" clause is read as no gap of at least `p.lane_change_critical_gap` in the target lane, or visibility, ice or snow conditions. Reason: without a lane-to-lane adjacency atom, the duty cannot be coded without making one up. Reversal signal: `st.lane_beside`, or an equivalent, is admitted. The node can then be coded unchanged apart from the atom.

**NRS_484B_267_2f_o1 — on approach: proceed as required by subsection 1.** Decision: "(1) Approaches the driver's vehicle" is the condition, and the obligation is compliance with NRS_484B_267_1a, 1b_o1, 1b_o2 and 1c (all accepted). The reference words are their own span, as the validator requires. Reason: the paragraph adds no duty of its own beyond pointing back to subsection 1. Reversal signal: subsection 1 nodes are re-split, so the composed ids would need updating.

**NRS_484B_267_2f_o2 — on stop: proceed as required by NRS 484B.607.** Decision: this is the same shape as f_o1, with condition "(2) Stops", and it composes NRS_484B_607_1a–1d. The validator returns it because those nodes are neither accepted nor in this plan. Reason: any other way of coding it would restate 484B.607 inside 267 and give two sources of truth. Reversal signal: NRS 484B.607 nodes are accepted under these ids, and this node then validates as written.

**NRS_484B_270_1 — not intentionally interfere with a lawful rider.** Decision:
- Subject: a motor vehicle. Protected user: the bicycle, electric bicycle and electric scooter aggregates.
- "Lawfully": a `lawful` rule set (scope every, who r).
- "Interfere": a close approach to the rider, read through the closest-approach primitives.
- "Shall not intentionally" is a surrogate: the interference is counted only where s keeps its course without braking (`kin.accel_longitudinal` above minus `p.conflict_response_deceleration`) and is not at rest. Intention is recorded as an observable_reading narrowing.

Reason: intent cannot be observed, and keeping course into a conflict without any response is the standard trace evidence for it. Reversal signal: an accepted intention model in the library, or a reviewer reading "interfere" as forcing the rider to brake rather than closing on the rider.

**NRS_484B_270_2a_o1 / NRS_484B_270_2a_o2 — due care, and moving to the immediate-left lane where there is more than one lane.** Decision:
- o1 reads "exercise due care" as a surrogate: no contact, and the rider is not forced into evasive braking.
- o2 reads "move the vehicle to the lane to the immediate left" under condition (a): the count of lanes in the rider's direction is more than the literal one. The requirement holds only where that lane is available and the move is reasonably safe.
- The due-care lead-in is read under each item's lane condition. One line uses (a) "more than one lane" and the other uses (b) "only one lane", so together they cover every lane count without overlap.
- "Traffic" in "lanes for traffic" is not claimed as an aggregate: it names the lanes' use, not road users.

Reason: the lead-in duty attaches to the overtaking itself. Splitting it by item keeps each node with a single applicability. Reversal signal: a reviewer reading the lead-in as a separate unconditioned duty. That would merge the two due-care obligations into one node with no lane condition.

**NRS_484B_270_2b_o1 — due care where there is only one lane.** Decision: this uses the same surrogate as 2a_o1 (no contact, and no rider braking at or below minus `p.conflict_response_deceleration`). The condition is a lane count of one in the rider's direction. Reason and reversal signal: as for 2a_o1.

**NRS_484B_270_2b_o2 — pass to the left, at a safe distance of at least 3 feet.** Decision: the rider lies on s's right (`rel.bearing`) while s passes alongside. `rel.surface_gap` (the distance "between any portion of the vehicle and the bicycle") must be at least the larger of the literal 3 ft and `kin.speed s` × `p.bicycle_passing_clearance_per_speed`.

The final sentence becomes:
- a `permits` case, carried on the permission span, for passing left of the centre or in a no-passing zone;
- "if it is safe", read as no other road user's closest approach below `p.conflict_clearance` within `p.passing_completion_time`;
- compliance compositions with NRS_484B_213_1, 213_2a, 213_2b, 213_2c and 217_2 for "Except as otherwise provided".

Reason: "safe distance" is a standard with a floor and is not just the floor. The speed-graded part keeps it from collapsing into the 3-foot literal. Reversal signal: a reviewer holding that 3 feet is the whole standard. Setting `p.bicycle_passing_clearance_per_speed` to 0 then gives that reading without any structural change.

**NRS_484B_270_2b_o3 — not move back to the right until safely clear.** Decision: the node applies after s has overtaken the rider (`passes_from_behind`, with the rider wholly behind s since then). "Move again to the right side" means entering the lane the rider occupies, or entering the rider's path ahead (`drv.interaction.in_path_ahead b s`); the second covers a pass made within a wide lane. "Safely clear" means `rel.surface_gap` is at least `kin.speed b` × `p.overtaking_reentry_headway`. Reason: the right side of the highway matters here only as the place where the rider rides. Reversal signal: a library atom for "right half of the roadway". That would allow a literal reading of "right side of the highway" that does not depend on the rider's lane.

## For the operator

- **NRS_484B_267_2f_o2 stays returned** until nodes NRS_484B_607_1a, 1b, 1c and 1d are accepted. The node is complete otherwise: once those ids exist, it validates with no changes. If 484B.607 is split under other ids, only the four `compositions` entries need renaming.
- **NRS_484B_267_2e is a gap record.** It proposes the atom `st.lane_beside`: two lanes of one roadway lying side by side and sharing a lane line (distinction: place). Its nearest existing atoms are `st.lane_adjacency`, `st.centre_line` and `st.region_geometry`. None of them states adjacency between two specific lanes.
- **New parameter proposal `p.bicycle_passing_clearance_per_speed`** (0.05 s; lateral clearance per unit of the passing vehicle's speed, so about 0.75 m at 15 m/s). It is used in 270_2b_o2 for both "safe distance" spans, alongside the 3 ft literal. New in this batch and not yet in the catalogue: `p.overtaking_reentry_headway` (2.0 s) and `p.passing_completion_time` (10.0 s). All other parameters reuse catalogue names and values.
- **Readings a reviewer may want to override:**
  - "Stop" in 267_2c means complete cessation (DEF-NRS-484A-255).
  - "Approaching" in 267 means a closest approach, whichever party moves.
  - The 270(2) due-care lead-in is split by each item's lane condition, (a) or (b).
  - "Traffic" in "lane for traffic" is not claimed as an aggregate; the validator also rejects `ru.aggregate=…` in operationalization concepts.
  - In 270_2b, the authorization to pass left of the centre or in a no-passing zone is a `permits` case on o2. It lifts no duty in this node; it is for the rules that forbid those manoeuvres (213, 217 and the no-passing-zone rules) to read.
