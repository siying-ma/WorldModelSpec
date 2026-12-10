<!-- batch-01 -->
# Plan — batch-01 (iter-001)

`aggregates.jsonl` is empty: no node needs a law-local aggregate. Every class the lines name is either an admitted aggregate or a class atom. The one exception is "recreational vehicle", which is filed as a gap.

**Concept `drv.interaction.draws_ahead_from_behind` (proposed).** Decision: add a formula concept for the event at which road user a, having lain wholly behind road user b earlier, comes to have b wholly behind it. It is built on `drv.interaction.wholly_behind` in both directions. The history search runs back to the previous time b lay wholly behind a, or to the start of the recording. Reason: the accepted `drv.interaction.passes_from_behind` is fenced because it inlined wholly_behind. Both LVMC-11-30-030 ("overtake and pass such stopped vehicle") and LVMC-11-40-180-C ("before overtaking and passing such pedestrian") need this event, and the new concept calls wholly_behind instead of inlining it. The blind scenario masks `kin.extent` beside `rel.longitudinal_overlap` so Core cannot recompute the overlap. Reversal signal: the fence on passes_from_behind is lifted, or a reviewer reads "overtake and pass" as needing a lateral move out of the lane (then a side condition belongs in the concept).

**LVMC_11_16_020.** Decision: the subject's speed must not exceed the literal 15 mph. This applies either where a school zone sign governs the region the subject occupies and the trace declares `asm.pupils_in_class_hours` and `asm.school_session_day`, or where the trace declares the new assumption `asm.on_school_grounds_or_parking_lot`. "At all times" is a residue with no effect. Reason: a school zone (DEF-NRS-484B-063) is read through its sign, as the ontology reads signed zones. School hours and session days cannot be observed, so they are declared, and no trace can locate school grounds or school parking lots. Reversal signal: a map layer for school property, or a reviewer who reads "prima facie" as something other than a maximum.

**LVMC_11_30_030.** Decision: the subject must not draw ahead from behind (the new concept) of another vehicle that is at rest within `p.stop_point_tolerance` of a crosswalk, while a pedestrian occupies that crosswalk. The subject must travel the same way as that vehicle and have lain wholly behind it earlier. Reason: "to permit a pedestrian to cross" is a purpose, read through what explains the halt, namely a pedestrian on that crosswalk. "Approaching from the rear" is the earlier wholly-behind state plus the same direction of travel. Reversal signal: test traces where the stopped vehicle halted for a pedestrian who had already cleared the crosswalk. Those report not_applicable here and may need a "recently occupied" window.

**LVMC_11_30_130_o1 (due care).** Decision: this is a surrogate. When a pedestrian on a roadway is in conflict with the vehicle (closest approach within `p.pedestrian_crossing_conflict_horizon`, closer than `p.pedestrian_crossing_conflict_clearance`), the vehicle must be at rest or braking at `p.conflict_response_deceleration` or harder. Any contact with such a pedestrian violates. "Notwithstanding the foregoing provisions of this Chapter" is a residue with no effect: it keeps this duty standing against the other rules, but neither adds nor removes a condition. Reason: this follows the NRS 484B.280 reading of the same words. Reversal signal: a reviewer wants "notwithstanding" to override other rules' exceptions. That would need a composition, not a residue.

**LVMC_11_30_130_o2 (horn when necessary).** Decision: a warning is necessary when, for a full `p.perception_reaction_time`, the vehicle has been moving and a pedestrian on a roadway has been in conflict with it. The horn (`sig.horn`) must then have sounded within that window. This is a non-surrogate operationalization (traffic-conflict technique). Reason: "when necessary" is a standard. Conflict that lasts at least one reaction time is the narrowest observable trigger a driver could act on. Reversal signal: horn-annotated test data showing drivers are expected to warn earlier, or only when braking cannot avoid the conflict.

**LVMC_11_30_130_o3 (proper precaution toward a child).** Decision: this is a surrogate with the same braking-or-at-rest test as o1. It applies only to a road user of class `ru.child` who is visible from the vehicle (`rel.visible`, a perception reading of "upon observing") and is on a roadway in conflict with it. Reason: it is the same kind of care standard as o1, restricted to the class and visibility the words name. Reversal signal: a reviewer wants "proper precaution" to demand more than due care, for example a lower speed whenever a child is visible regardless of conflict.

**LVMC_11_40_080.** Decision: there is one node, since the validator counts one obligation in the law. A bicycle, electric bicycle or electric scooter must not make a turn that a governing no_left_turn, no_right_turn or no_u_turn sign prohibits. For left and right turns this is leaving the intersection after a heading change of at least `p.turn_heading_min` since entry; for a U-turn it is `drv.motion.turns_to_opposite_direction`, read with an occasion whose window is `p.u_turn_window`. The sign span d1 is read at some moment during the U-turn, and the dismount exception d4 is read where the U-turn is recognized. The dismount exception (lifts_duty) is blocked by an atom gap `ru.rider_mounted`: no atom distinguishes a person walking the machine from a rider standing on the pedals. "In which event such person shall then obey the regulations applicable to pedestrians" is a residue with no effect, because the pedestrian rules judge the person through their own subjects. Reason: there is a single counted obligation, and the gap is real. `ru.rider_posture` cannot express being off the machine. Reversal signal: the atom is admitted (the exception then becomes live), or the operator wants the pedestrian-regulation clause enforced as a second duty through `lawful` as_class pedestrian.

**LVMC_11_40_180_C_o2 (audible signal before passing).** Decision: this is a rule-4c act owed before an event. At each observation where the subject, on a sidewalk, draws ahead of a pedestrian from behind, a horn, bell or whistle (`sig.horn`, `sig.siren`) must have sounded at some earlier observation while the subject still lay wholly behind that pedestrian. The search runs back to the previous such pass or to the start of the recording. A signal given before the recording does not count (scenario history_boundary). o1 (yield) was accepted earlier and is not re-planned or re-emitted. Reason: the node was returned only because it could not be composed with the fenced concept; the new concept fixes that. Reversal signal: a reviewer accepts a spoken warning as an audible signal. No atom observes speech.

**LVMC_11_52_110.** Decision: a motor vehicle that is standing unattended (occupant count zero) within the city (`asm.within_city_limits`) must have its engine stopped and its parking brake set. On a grade steeper than `p.grade_resolution`, its front wheels must also be turned toward the nearer road edge of the highway it stands on. Reason: this follows the accepted NRS 484B.533 mapping of the same words. "Effectively" is read as the brake being set, because brake force is not observed. Reversal signal: a source that reports brake holding force, or a reviewer who limits the wheel requirement to grades where a curb exists.

**LVMC_11_52_130_A13.** Decision: a vehicle must not be at rest within the literal 30 ft (body outline to device) of any roadside-mounted traffic control signal or device (`dev.mounting` roadside). Three exceptions meet the duty: a halt to avoid conflict with traffic (a road user in the path ahead within `p.queue_standstill_gap`, or approaching to within the conflict thresholds); a halt that some other rule requires (`required_by` halt); and a halt directed by a police officer, a stop sign, a signal showing a stop indication, or an active railway signal or gate. Reason: "stop" in the place-prohibition sense is DEF-NRS-484A-260, "any halting, even momentarily". Its exceptions are the law's own words on h4–h6. A device's presence alone never counts as an instruction to halt. Reversal signal: a reviewer reads "official traffic control signal or device" as signals only, not signs. The atom list on h8 would then shrink to the signal kinds.

**LVMC_11_52_305_A.** Decision: the class is a commercial vehicle, recreational vehicle (gap), trailer, or vehicle combination, with length of at least the literal 24 ft or unladen mass over the literal 8000 lb. Such a vehicle must not be standing on a city street (`asm.within_city_limits`) next to a residence district, school or park (`asm.street_adjacent_to_residence_school_or_park`, new assumption), unless a parking_permitted sign governs the spot. For commercial vehicles, two further exceptions lift the duty: being at rest with a door open for no longer than `p.commercial_loading_dwell_time`, or the source's `fact.essential_work_nearby`. The size limits are read as qualifying every listed class. The "residence district" definition is a residue with no effect, because the adjacency is declared under it. "Recreational vehicle" is filed as an atom gap `ru.recreational_vehicle` (a local legal classification under LVMC 11.02.110). The "combination of vehicle and trailer" span claims both the trailer aggregate and `ru.vehicle_combination`. Reason: no class atom carries the recreational-vehicle definition, and the trailer aggregate itself excludes recreational vehicles. Reversal signal: the gap is resolved, or a reviewer reads the size limits as applying to combinations only.

## For the operator

- **Gaps (2, both atom):** `ru.rider_mounted` (LVMC_11_40_080 d4, the dismount exception; general, road_users) and `ru.recreational_vehicle` (LVMC_11_52_305_A i9; local legal classification under LVMC 11.02.110, road_users). Until they are resolved, the 080 exception is never taken, and recreational vehicles report not_applicable under 305-A.
- **New concept:** `drv.interaction.draws_ahead_from_behind`, used by LVMC_11_30_030 and LVMC_11_40_180_C_o2. It replaces the fenced `passes_from_behind` for these lines.
- **New assumptions:** `asm.on_school_grounds_or_parking_lot` (LVMC_11_16_020) and `asm.street_adjacent_to_residence_school_or_park` (LVMC_11_52_305_A). Trace authors must declare them. The second must be declared under the line's own definition of a residence district (abutting parcels over 300 ft mainly residential, not a business district).
- **Surrogates:** LVMC_11_30_130_o1 (due care) and o3 (proper precaution). Their verdicts are evidence, not legal conclusions.
- **Readings worth a look:** "prima facie" is read as a maximum (11-16-020). The 24 ft / 8000 lb limits are read as qualifying every listed class (11-52-305-A). "Notwithstanding the foregoing provisions" is treated as a residue rather than an override composition (11-30-130). The pedestrian-regulations clause of 11-40-080 is a residue, not a second duty. "Effectively setting the brake" is read as the parking brake being set (11-52-110).
- **Not re-emitted:** LVMC_11_40_180_C_o1 is already accepted and is left out of this blueprint.
- **Validator:** all 10 nodes and the concept record report `accept`.

<!-- batch-02 -->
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

<!-- batch-03 -->
# Plan — batch-03 (run full221c-1208-2120, iteration 001)

No law-local aggregates are needed; `aggregates.jsonl` is empty. Every class is an admitted aggregate claimed as `ru.aggregate=<id>`.

**NRS_484B_270_7b.**
- **Decision:** One node. A rider of a bicycle, electric bicycle or electric scooter who draws ahead of a motor vehicle from behind must, at every observation of that pass, have:
  - no contact with any road user;
  - a body gap of at least `p.bicycle_passing_clearance` to the vehicle while abreast of it;
  - no serious conflict with any other road user.
- **Reason:** The mapping index used `drv.interaction.passes_from_behind`, which is fenced. "Overtake and pass" means coming up from behind and drawing ahead, so this node uses `drv.interaction.draws_ahead_from_behind` instead. That concept was proposed this iteration and is reused here by id; it is not proposed again. "Safely without endangering" is a standard. It is turned into tests using the door-and-mirror clearance and the traffic-conflict technique, and is not a surrogate.
- **Reversal signal:** If a later catalogue makes a passing-clearance concept or a side-of-pass concept admissible, the abreast gap test should be rebased on it.

**NRS_484B_283_1c.**
- **Decision:** A vehicle that draws ahead of another vehicle, where that vehicle is at rest within `p.stop_point_tolerance` of a crosswalk and was approached from the rear with aligned headings, violates the rule when a pedestrian overlapped that crosswalk at any observation of the pass.
- **Reason:** What the driver "determined" and the stopped vehicle's purpose cannot be observed. They are read through the outcome: a pedestrian on the crosswalk shows that the vehicle stopped to let a pedestrian cross (observable_reading, category purpose). The exception is `meets_duty`.
- **Cross-references (no_effect):** Every rule cited in the reference is recorded as `cumulative`:
  - 484B.287(1)(a)–(e) bind only pedestrians.
  - 484B.290 and 484B.350(1)(a)–(b) add duties for drivers but permit no pass.
- **Reversal signal:** If the catalogue gains a concept for a pedestrian waiting to cross at a curb, it should be added to the exception.

**NRS_484B_307_2a.**
- **Decision:** A yield node only. "May proceed straight through or turn" has no "only", so it confines nothing and serves just to mark the traffic the yield binds. The "unless another device ... prohibits" clause is a residue with scope `none`, because it limits the permission and not the duty.
- **Reason (how yielding is tested):** For each protected road user that comes within the conflict horizon and clearance, the subject must be at rest or decelerating by at least `p.conflict_response_deceleration`. Pedestrians use the pedestrian crossing parameters.
- **Reason ("lawfully"):** "Lawfully" is cut into its own span (`l1`, and `l2` where it appears a second time). It is carried by an assumption: `asm.lawful_presence_in_intersection_or_adjacent_crosswalk`, `asm.lawful_presence_in_adjacent_crosswalk` or `asm.lawful_use_of_intersection`. The words that follow it are carried by presence atoms. A narrowing is not allowed on a condition span, which is why an assumption is used. The `lawful` rule-set operator was rejected for two reasons: an "every" scope over an incomplete rule set would never be true, and a case cannot read rule-set operators.
- **Reason ("at the time the signal is exhibited"):** This is read as the latest onset (a rise) of the display on the head that governs the subject's carrier.
- **Reversal signal:** If rule-set operators become readable with complete scopes, "lawfully" should be rebased on `lawful`.

**NRS_484B_307_3a.**
- **Decision:** A yield node built like 2a:
  - pedestrians in an adjacent crosswalk and other traffic in the intersection are protected;
  - both are counted from the onset of the circular green plus green turn arrow on one head.
- **Reason:** The permission covers every movement, so it confines nothing. The advisory sentence about opposing traffic is definitional, with a residue.
- **Reversal signal:** If heads that display the arrow separately from the circular green are recorded as different heads, the trigger should range over pairs of heads governing the same carrier.

**NRS_484B_307_4a_o1 / 4a_o2.**
- **Decision:** Two nodes.
  - **o1:** "May proceed only in the direction indicated" becomes a movement duty, judged where the subject leaves the intersection after entering on a green turn arrow alone. It uses `drv.motion.heading_change_since_entry`, compared against `p.turn_heading_min` or `p.u_turn_heading_min`.
  - **o2:** The yield. There are no time words, so protection is presence at the judged observation.
- **Reason:** "Only" confines the entry, so it is an obligation. "So long as the arrow is illuminated" is read at the entry.
- **Reversal signal:** If a lane-level movement concept (exit carrier relative to entry carrier) is admitted, the heading-change test should be replaced with it.

**NRS_484B_307_5a_o1 / 5a_o2.**
- **Decision:** Two nodes.
  - **o1:** "Must not turn right or left" on a green straight-through arrow alone. The magnitude of the heading change since entry, read at the exit, must be below `p.turn_heading_min`.
  - **o2:** The yield, protecting those present at the onset of the arrow.
- **Reason:** These are separate duties with separate events.
- **Reversal signal:** Same as 4a.

**NRS_484B_307_7a_o1 / 7a_o2.**
- **Decision:** Two nodes.
  - **o1:** Joins the caution standard, judged at entry, with the movement duty, judged at exit.
    - "Cautiously" is operationalized through the traffic-conflict technique: at entry, any conflicting road user requires the subject to be at rest or decelerating. It is not a surrogate.
    - The exception "other such movement as is permitted by other signal indications displayed at the same time" is `meets_duty`. The exception is cut into three spans:
      - "or other such movement" is the exception span, carried by the heading change at exit;
      - "as is permitted" is carried by the assumption `asm.no_red_permission_beside_flashing_yellow_arrow`;
      - "by other signal indications displayed at the same time." is carried by the signal atoms.

      Only green and yellow indications are read: circular indications permit any movement, and arrows permit their own direction.
    - Two branch scenarios cover a flashing yellow arrow with circular green, going straight (compliant), and an entry into conflict without slowing (violated).
  - **o2:** The yield to pedestrians and to other traffic within the intersection, at the judged observation.
- **Reversal signal:** If caution is to bound the entry speed itself, a speed parameter from the catalogue would be needed.

**NRS_484B_307_9a_o1 / 9a_o2.**
- **Decision:** Two nodes.
  - **o1:** The movement duty on a steady red with a green turn arrow. The reference to paragraph (b) is composed as an exception reading case `proceed_on_unchanging_red_arrow` of NRS_484B_307_9b at the entry observation. A branch scenario has a motorcycle going straight under that case (not applicable).
  - **o2:** The yield. Its reference to 9b is a `cumulative` no_effect, because 9b's own permission requires the same yield in its item (4).
- **Reason:** In both nodes the advisory sentence is definitional, with a residue.
- **Reversal signal:** If 9b's case is renamed or split, the o1 composition must follow it.

## For the operator

- **Concept substitution:** `drv.interaction.draws_ahead_from_behind` replaces the fenced `passes_from_behind` in NRS_484B_270_7b and NRS_484B_283_1c, against the mapping index. The concept is reused by id and not re-proposed.
- **"Lawfully":** In every 307 node it is its own span, carried by a new `asm.*` assumption (three ids in total, plus `asm.no_red_permission_beside_flashing_yellow_arrow` in 7a). If a reviewer prefers the `lawful` rule-set operator once scopes are complete, these assumptions are what would be replaced.
- **No-effect witnesses:** NRS_484B_283_1c carries 20 witness scenarios and NRS_484B_307_9a_o2 carries 2. In each pair, the `_complied` scenario is expected `violated` and the `_broken` scenario is expected `compliant`.
- **Movement duties:** Every "only" confinement (4a, 7a, 9a) and the turn prohibition (5a) is judged with `drv.motion.heading_change_since_entry` at the exit from the intersection.
- **No new proposals:** No parameters or concepts are proposed, and no literals are used.

<!-- batch-04 -->
# Plan — batch 04

No law-local aggregates (`aggregates.jsonl` is empty). No gaps. No new concepts: the proposed
`drv.interaction.draws_ahead_from_behind` (from an earlier batch of this iteration) is reused by id.

## NRS_484B_300_1 — obedience to devices

**Decision.** One node. "to disobey" is the obligation span. Its element ties a device's
instruction to the travel regions the device governs and the subject occupies. The words "the
instructions of any official traffic-control device placed in accordance with …" are carried by the
rule-set operator `lawful(purpose device_instruction, s)`: they name no rule, but the body of rules
that state a governing device's instruction. The node declares no purpose itself, so it does not sit
inside the scope it reads. The subject ("any driver") is the admitted vehicle aggregate. The
justification quotes the driver definition ("drives or is in actual physical control of a
vehicle"), and the agency reading is disclosed. "unless at the time otherwise directed by a police
officer" is a `lifts_duty` exception: a police officer's direction governing the subject's region.
"Otherwise" is read as the officer directing at all. Where the officer's indication agrees with the
device, lifting the device duty changes no conduct required of the subject.

**The reference "Except as otherwise provided in NRS 484B.307" is decided node by node:**
- Three cases provide otherwise and are composed as `exception` reading the case:
  - (8)(c) `turn_on_red_after_stop`
  - (8)(d) `proceed_on_unchanging_red`
  - (9)(b) `proceed_on_unchanging_red_arrow`
- The pedestrian nodes (2)(b), (4)(b), (8)(b) and (9)(c) are `no_effect` disjoint: a pedestrian is no vehicle.
- Every other 307 node is `no_effect` cumulative. Each states a device instruction itself, which this node reads, and relieves none.
- (12)(a) is a permission and cannot be violated. Its `_broken` witness uses the nearest trace, which leaves its case.
- NRS-484B-307-11 has no node in the library, so nothing is disposed for it.

**Reversal signal.** The gate refuses an obligation read wholly through `lawful`, or a later library
shows a 307 case that relieves the red/arrow duty beyond the three composed.

## NRS_484B_363_4 — no overtaking in a school zone

**Decision.** One node.
- **Obligation.** "overtake and pass" maps to `drv.interaction.draws_ahead_from_behind` (s draws ahead of b).
- **The other vehicle.** b is quantified, not a binder: of the vehicle aggregate, moving (not `drv.motion.at_rest`) and heading the same way (`rel.same_direction`).
- **The zone.** The zone and the exceptions reuse the mapping of NRS_484B_363_3 / 363_4. The zone is the travel region a school or school_crossing zone sign governs.
- **Exceptions (a), (b) and the class-hours clause of (c)** are the catalogued assumptions `asm.school_session_day`, `asm.school_operation_half_hour_period` and `asm.pupils_in_class_hours`.
- **Beacon exceptions.** "Operational" beacon is a status reading through the beacon's presence. (c) is beacons governing the zone, all not flashing. (d) is no beacon governing the zone, and `prim.conditions_hold` false for the designating sign.
- **Supplementary (9)** defines exactly what `dev.speed_limit_beacon` denotes.

**Different mapping from the index.** The earlier record mapped the obligation to
`drv.interaction.passes_from_behind`. That concept is now fenced, so the successor event concept
replaces it.

**Reversal signal.** The gate refuses a non-act event concept without `occasion`, or
`draws_ahead_from_behind` is not accepted.

## NRS_484B_450_1g — no halting within 30 feet of a roadside signal

**Decision.** One node, purpose `standing_or_parking`.
- **Obligation.** "stop" takes DEF-NRS-484A-260 (the "when prohibited" definition, so any halting). Standing and parking are kinds of halt, so the duty is: not at rest.
- **Exceptions.** Each is `meets_duty`, and each reuses the sibling NRS 484B.450 mappings:
  - Conflict with other traffic: path-ahead queue gap or closest approach, per the ontology's conflict reading.
  - "in compliance with law": `required_by(halt, s)`.
  - Police officer: a stop direction governing the subject's region.
  - Device: halted at the stopping place under a stop sign or a red/flashing-red head, or a railway signal or gate active.
- **Place.** The index mapping is reused. The approach carrier is governed by the head (or enters an intersection the head governs). The head's position is ahead along the carrier's direction, and the along-direction distance less half the body length is within the literal 30 ft.

**Different mapping from the index.** "located at the side of a highway" now maps to `dev.mounting`
(roadside) plus the carrier lying on a highway. The earlier record used `dev.traffic_signal`, which
does not carry mounting. The new atom matches the reading of LVMC_11_52_130_A13.

**Reversal signal.** A labelled recording where a far-side head makes the "approach" distance
measured to the head wrong.

## NRS_484B_560_7b_o1 / _o2 — devices and police at a railroad crossing

**Decision.** Two nodes, because the two objects of "fail to obey" are two duties.
- **o1** carries "(b) To fail to obey" with a device-governance element. "an official traffic-control device" carries `lawful(purpose device_instruction, s)`.
- **o2** carries "or the directions of a police officer" as its obligation; the shared verb is the sibling span. Obeying is read for the stop indication only: at rest once the stop direction has held for `p.immediate_stop_window`. This is the same pattern as NRS_484B_350_1a. Proceed, slow and turn impose no check (disclosed narrowing). o2 declares the `requires` case `officer_directs_stop` with its halt, drive and creep witnesses.
- **"at a railroad crossing"** is a crossing of kind railroad (DEF-NRS-484A-200 excludes streetcars). The subject is on the crossing, or its body is within the catalogued `p.crossing_queue_reach`.

**Reversal signal.** A labelled case where an officer's proceed indication is disobeyed at a
crossing. That would require a motion check for proceed.

## NRS_486_351_2 — no lane sharing by motorcycles, mopeds, trimobiles

**Decision.** One node.
- **Subject.** The three admitted DEF-NRS-486 aggregates.
- **Obligation.** For every other vehicle sharing a lane with the subject: no `drv.interaction.draws_ahead_from_behind`, and no `drv.interaction.abreast` (lateral gap bound `p.in_lane_abreast_lateral_gap`).
- **The exception, subsection (3).** Both road users are motorcycles or mopeds. `fact.consent_to_travel_abreast` is declared in both directions (the consent "of the drivers"). No third road user on that lane is abreast of either, so the rank is at most the literal two.
- **"Except as provided in subsection 3,"** is a residue of scope none. It only announces the appended subsection, whose spans carry the exception.

**Different mapping from the index.** `passes_from_behind` is replaced by
`draws_ahead_from_behind`, because the former is fenced.

**Reversal signal.** A labelled recording of filtering beside a stationary car in one lane being
judged lawful.

## For the operator

- NRS 484B.300(1) and NRS 484B.560(7)(b) o1 read `lawful` with scope `device_instruction`. Their verdicts are only as complete as the set of rules declaring that purpose, and are unknown where the scope is declared incomplete.
- NRS 484B.300(1) composes the 307(8)(c), (8)(d) and (9)(b) cases as whole-duty exceptions. During such a turn or proceed, other device instructions are not checked by this node; they still bind through their own rules.
- NRS-484B-307-11 is cited by NRS 484B.300(1) but has no node; if one is planned later, this node's reference must dispose of it.
