# Plan — batch 02 (run full221c-1208-2120, iteration 001)

**LVMC_11_60_030_A1.** Decision: read "stand or park" as the catalogued `drv.motion.standing`. Park is a subset of stand, and the concept carries the stand definition's passenger exception as an open door. "Street" is carried as a highway region plus `asm.within_city_limits`. The bus stop and bus stand are curb zones occupied by the bus, and both meet the duty. The route origin or destination point is the declared `fact.route_terminus_at_region`. The designation under 11.60.010 is read from the curb zone's recorded kind, as a status reading. Reason: every word lands on an atom, a concept, the assumption or the fact, so nothing is a residue. Reversal signal: a library ruling that "park" must be read apart from standing (for example, with a duration), or a source that records designation separately from the zone kind.

**LVMC_11_60_030_A2.** Decision: "Not stop" is read through the prohibited-stop definition (DEF-NRS-484A-260), with both of its exceptions carried on the obligation span:
- avoiding conflict with any other road user ahead or on a closing course;
- complying with a police officer, a stop sign, a red or flashing red signal, or a railway signal or gate.

The loading purpose is read as an open door. Loading zones and the route terminus meet the duty. An emergency (`fact.emergency_at_hand`) lifts it. Reason: the definition scopes itself to "when prohibited", and this is a prohibition. "Other traffic" is read as every other road user on a highway, and the reading is disclosed. Reversal signal: a review that asks for the `traffic` aggregate to be claimed explicitly, or that restricts "other traffic" to vehicles.

**LVMC_11_60_030_A4.** Decision: the duty is the halted position. The bus's right side must be within the stated eighteen inches of a road edge on its right, and the bus must be parallel to the curb within `p.curb_parallel_heading_tolerance`, taking the occupied lane's direction as the curb axis. The rule applies to a bus at rest with a door open at a stop, stand, loading zone or declared terminus. "Unduly impede" is bounded by that prescribed position (not a surrogate). Reason: no atom places a wheel, so the right-hand front wheel is read as the body side abeam the reference point. This is disclosed as a reading. Reversal signal: an atom that places wheels or vehicle corners, or a curb axis given by road-edge geometry rather than lane direction.

**LVMC_11_60_040.** Decision: the same shape as A1, with the taxicab aggregate and the `taxicab_stand` curb zone. The temporary-loading sentence is a residue of scope `none`: the standing definition already excludes a halt while actually loading or unloading (an open door), so the sentence changes no verdict. Reason: the duty is the same whether or not those words hold. Reversal signal: a reading of "expeditious" or "temporarily" that would forbid a long door-open halt; that would need a duration parameter.

**NRS_484B_267_2d.** Decision: the rule is engaged by a closest approach within the siren-warning horizon to a lit red, flashing, front warning lamp on a moving emergency or regulatory-agency vehicle going the same way. Engagement persists while the bodies stay abreast. The duty forbids driving abreast (moving with longitudinal overlap) and overtaking. Overtaking reuses the proposed concept `drv.interaction.draws_ahead_from_behind`, which the validator accepted. "Preparing to move" is read through its section 4 definition: a movement, a hand signal or a turn indicator, visible from s. The intention reading sits on d3. The lamp-standard compliance is abstracted (`equipment_specification_of_observed_use`). The crash-scene examples are a residue of scope `none`. An officer's direction lifts the duty. Reason: the validator rejected readings on a trigger span, so the approach is carried as its words say. Reversal signal: a ruling that abreast-at-a-distance (another lane far across) should not count.

**NRS_484B_267_2e.** Decision: violated only when all three hold for a full `p.pull_over_time` window:
- s stays in a lane adjacent to the emergency vehicle's lane;
- a neighbouring lane exists that is neither that lane nor adjacent to it;
- moving there is safe. That means no other road user occupies it within the required gap, which is the larger of a critical lane-change gap and the stopping distance chosen by surface. It also means the sight distance (capped by headlamp range in darkness) covers that gap.

"If possible" and "unless … unsafe or impossible" are operationalized and are not surrogates. Opposite-direction adjacency is read as the two leftmost lanes of opposed directions on a highway with no median or centre turn lane. Sharing the emergency vehicle's own lane meets the words literally; both readings are disclosed. Reason: the `traffic` aggregate is not admissible as an operationalization concept, so traffic is any road user other than s and e. Reversal signal: a review that sharing e's lane must violate, or that requires obstructions in the target lane to be read.

**NRS_484B_270_1.** Decision: interference is read as contact, or as a serious conflict (closest approach within the conflict horizon below the conflict clearance) in which s neither halts nor brakes at the response level. "Intentionally" is a surrogate operationalization through that conduct (intent is a state of mind). "Lawfully" is the rule set `lawful`, who `b`, scope `every`. Reason: this matches how the sibling 270-7a reads the same words. Reversal signal: a forbid scenario that turns `unknown` because the rider's rule set is incomplete. The forbid scenario depends on lawful(every) being decided for b.

**NRS_484B_270_2b_o1.** Already accepted in an earlier round and left out of this file unchanged, as the validator directed. No change.

**NRS_484B_270_2b_o2.** Decision: (replanned) the duty is judged only during the passing phase (`passes_alongside`). The rider must lie on s's right, and the surface gap must be at least the larger of the stated 3 feet and s's speed times `p.bicycle_passing_clearance_per_speed`. The exceptions to NRS 484B.213 and 484B.217 are compliance compositions with s mapped to s. The authorization to pass left of centre or in a no-passing zone "if it is safe" is a `permits` case, whose safety is an opposing-conflict test over `p.passing_completion_time`. The blind scenario masks the gap together with `kin.extent` and `rel.longitudinal_overlap`, because Core recomputes the gap otherwise. Reason: the closing phase belongs to o1's due-care duty, so o2 reads only the passing that its words govern. Reversal signal: a ruling that the 3-foot clearance applies during the approach as well.

**NRS_484B_270_2b_o3.** Decision: moving "again to the right side" is read as s entering the rider's lane, or coming into the rider's path ahead. It must happen after s passed alongside, with no observation since at which s was wholly behind. At that event, s must be safely clear: the rider wholly behind s, with a gap of at least the rider's speed times `p.overtaking_reentry_headway`. Reason: with one lane per direction, the right side is the rider's lane. Reversal signal: a ruling that the right side means the right half of the roadway rather than the rider's lane.

## For the operator

- The validator printed `accept` for all nine submitted nodes and the proposed concept `drv.interaction.draws_ahead_from_behind`. NRS_484B_270_2b_o1 was already accepted and is omitted per the validator; it was not replanned.
- The validator added the `purpose_standing_or_parking_halt` and `_move` pairs to A1, A2, A4 and 040. For A4 the move is `not_applicable`, because a halt is part of its applicability.
- These readings are disclosed rather than settled, so they may need operator review:
  - "other traffic" in the prohibited-stop definition (A2) is read as every road user;
  - the wheel-to-curb distance (A4) is read on the body side;
  - opposite-direction lane adjacency in 2e;
  - in 2e, travelling in the emergency vehicle's own lane meets the words literally.
- 270-1 relies on `lawful(every)` for the rider. If the rider's engaged rule set is declared incomplete, its forbid verdict will be `unknown` rather than `violated`.
- `aggregates.jsonl` is empty: no law-local aggregates were needed.
