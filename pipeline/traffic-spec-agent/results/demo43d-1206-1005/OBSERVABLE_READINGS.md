# Observable readings and identity-class carriers (as of iteration 1)

Rebuilt in full from the latest record of each node of the run each time it is written. A report: nothing here files a gap, returns a record, holds a law or grants a change.

## (a) Every observable reading, with the ids that carry its span

- `NRS_484A_450_2` span a1 "Every driver of a vehicle" · `agency` · carried by `ru.aggregate=DEF-NRS-484A-320::vehicle` · from `accepted_nodes.jsonl` — carried by identity classes only
- `NRS_484A_450_2` span a3 "indicated by a stop sign" · `status` · carried by `dev.stop_sign`, `dev.governs` · from `accepted_nodes.jsonl`
- `NRS_484A_450_2` span a4 "shall stop before entering the crosswalk on the near side of the intersection or, if there is no crosswalk, shall stop at a clearly marked stop line, or if none, then at the point nearest the intersecting highway" · `status` · carried by `st.crosswalk`, `st.stop_line`, `st.entrance_of`, `st.region_geometry`, `prim.region_offset_along`, `rel.occupies`, `st.highway`, `st.on_way`, `st.intersection`, `drv.motion.halted` · from `accepted_nodes.jsonl`
- `NRS_484A_450_2` span a5 "where the driver has a view of approaching traffic on the intersecting highway" · `perception` · carried by `st.sight_along_way` · from `accepted_nodes.jsonl`
- `NRS_484B_113_2` span g0 "The driver of a vehicle:" · `agency` · carried by `ru.aggregate=DEF-NRS-484A-320::vehicle` · from `accepted_nodes.jsonl` — carried by identity classes only
- `NRS_484B_127_1` span c1 "The driver of a vehicle" · `agency` · carried by `ru.aggregate=DEF-NRS-484A-320::vehicle` · from `accepted_nodes.jsonl` — carried by identity classes only
- `NRS_484B_127_2` span b1 "The driver of any truck or combination of vehicles" · `agency` · carried by `ru.aggregate=DEF-NRS-484A-305::truck`, `ru.aggregate=DEF-NRS-484A-050::combination_of_vehicles` · from `accepted_nodes.jsonl` — carried by identity classes only
- `NRS_484B_127_3` span h1 "Motor vehicles being driven" · `agency` · carried by `ru.aggregate=DEF-NRS-484A-130::motor_vehicle` · from `accepted_nodes.jsonl` — carried by identity classes only
- `NRS_484B_220_1` span d1 "Upon a highway designated and signposted for one-way traffic" · `status` · carried by `st.one_way_roadway`, `dev.regulatory_sign`, `dev.governs`, `rel.occupies` · from `accepted_nodes.jsonl`
- `NRS_484B_220_1` span d3 "shall be driven only in the direction designated" · `agency` · carried by `st.lane_direction`, `drv.motion.speed_along_carrier` · from `accepted_nodes.jsonl`
- `NRS_484B_223_1b` span s1 "If a highway has two or more clearly marked lanes" · `status` · carried by `st.highway`, `st.on_way`, `st.lane`, `st.lane_adjacency`, `st.lane_marking`, `rel.occupies` · from `iter-001/plan/blueprint.jsonl`
- `NRS_484B_223_1b` span s4 "must: (b) Not be moved from that lane until the driver has given the appropriate turn signal" · `agency` · carried by `sig.turn_indicator`, `sig.hand_signal`, `st.lane_adjacency`, `st.lane`, `rel.occupies`, `drv.lane.entering_adjacent_lane` · from `iter-001/plan/blueprint.jsonl`
- `NRS_484B_223_1b` span s5 "and ascertained that such movement can be made with safety" · `perception` · carried by `rel.longitudinal_overlap`, `rel.bearing`, `kin.speed`, `rel.occupies`, `st.lane`, `drv.lane.entering_adjacent_lane` · from `iter-001/plan/blueprint.jsonl`
- `NRS_484B_227_1_o1` span f2 "driven upon a divided highway" · `agency` · carried by `st.highway`, `st.median_or_divider`, `st.on_way`, `st.roadway`, `rel.occupies` · from `accepted_nodes.jsonl`
- `NRS_484B_227_1_o1` span f6 "except through an opening in the barrier or dividing section or space or at a crossover or intersection established by a public authority" · `status` · carried by `st.median_or_divider`, `st.intersection`, `rel.occupies` · from `accepted_nodes.jsonl`
- `NRS_484B_227_1_o2` span a2 "driven upon a divided highway" · `agency` · carried by `rel.occupies`, `st.highway`, `st.median_or_divider`, `st.on_way`, `st.roadway` · from `iter-001/plan/blueprint.jsonl`
- `NRS_484B_227_1_o2` span a4 "and must not be driven over, across or within any dividing space, barrier or section" · `agency` · carried by `rel.occupies`, `st.median_or_divider` · from `iter-001/plan/blueprint.jsonl`
- `NRS_484B_227_1_o2` span a6 "except through an opening in the barrier or dividing section or space or at a crossover or intersection established by a public authority" · `status` · carried by `rel.occupies`, `st.intersection`, `st.median_or_divider`, `st.on_way` · from `iter-001/plan/blueprint.jsonl`
- `NRS_484B_227_1_o3` span a2 "driven upon a divided highway" · `agency` · carried by `rel.occupies`, `st.highway`, `st.median_or_divider`, `st.on_way`, `st.roadway` · from `iter-001/plan/blueprint.jsonl`
- `NRS_484B_227_1_o3` span a6 "except through an opening in the barrier or dividing section or space or at a crossover or intersection established by a public authority" · `status` · carried by `rel.occupies`, `st.intersection`, `st.median_or_divider`, `st.on_way`, `kin.time` · from `iter-001/plan/blueprint.jsonl`
- `NRS_484B_250_1` span s2 "The driver of a vehicle" · `agency` · carried by `ru.aggregate=DEF-NRS-484A-320::vehicle` · from `accepted_nodes.jsonl` — carried by identity classes only
- `NRS_484B_250_1` span s11 "this section does not apply at intersections controlled by official traffic-control devices" · `status` · carried by `dev.governs`, `dev.traffic_signal`, `dev.stop_sign`, `dev.yield_sign`, `st.intersection`, `st.lane_enters`, `st.lane`, `st.roadway`, `st.shoulder`, `st.bicycle_lane_or_path` · from `accepted_nodes.jsonl`
- `NRS_484B_250_1` span s14 "is intending to" · `intention` · carried by `sig.turn_indicator`, `sig.hand_signal` · from `accepted_nodes.jsonl`
- `NRS_484B_250_2` span r6 "the driver of the vehicle on the left" · `agency` · carried by `ru.aggregate=DEF-NRS-484A-320::vehicle`, `rel.bearing` · from `accepted_nodes.jsonl`
- `NRS_484B_250_2` span r12 "this section does not apply at intersections controlled by official traffic-control devices" · `status` · carried by `dev.governs`, `dev.traffic_signal`, `dev.stop_sign`, `dev.yield_sign`, `st.intersection`, `st.lane_enters`, `st.travel_region` · from `accepted_nodes.jsonl`
- `NRS_484B_250_2` span r15 "is intending to" · `intention` · carried by `sig.turn_indicator`, `sig.hand_signal` · from `accepted_nodes.jsonl`
- `NRS_484B_250_4_o1` span s5 "the driver of the vehicle" · `agency` · carried by `ru.aggregate=DEF-NRS-484A-320::vehicle` · from `accepted_nodes.jsonl` — carried by identity classes only
- `NRS_484B_250_4_o1` span s6 "shall proceed as if a stop sign had been erected at each entrance to the intersection and shall stop at a clearly marked stop line or, if there is none, before entering the crosswalk on the near side of the intersection or, if there is none, at the point nearest the intersection where the driver has a view of approaching traffic on the through highway." · `status` · carried by `rel.occupies`, `st.lane_enters`, `st.travel_region`, `st.intersection`, `st.stop_line`, `st.entrance_of`, `st.region_geometry`, `prim.region_offset_along`, `st.crosswalk`, `st.sight_along_way`, `st.highway`, `st.on_way`, `drv.motion.halted` · from `accepted_nodes.jsonl`
- `NRS_484B_250_4_o2` span s11 "the driver" · `agency` · carried by `ru.aggregate=DEF-NRS-484A-320::vehicle` · from `accepted_nodes.jsonl` — carried by identity classes only
- `NRS_484B_253_o1` span t1 "The driver of a vehicle" · `agency` · carried by `ru.aggregate=DEF-NRS-484A-320::vehicle` · from `accepted_nodes.jsonl` — carried by identity classes only
- `NRS_484B_253_o2` span u3 "intending to turn to the left" · `intention` · carried by `rel.occupies`, `st.intersection`, `drv.motion.yawing_left`, `drv.motion.turned_left_since_entering` · from `accepted_nodes.jsonl`
- `NRS_484B_253_o2` span u10 "and the drivers of all other vehicles" · `agency` · carried by `ru.aggregate=DEF-NRS-484A-320::vehicle` · from `accepted_nodes.jsonl` — carried by identity classes only
- `NRS_484B_257_1_o1` span e5 "the driver of a vehicle" · `agency` · carried by `ru.aggregate=DEF-NRS-484A-320::vehicle` · from `accepted_nodes.jsonl` — carried by identity classes only
- `NRS_484B_257_1_o1` span e4 "When proper signs have been erected," · `status` · carried by `dev.stop_sign`, `dev.yield_sign`, `dev.governs`, `st.lane_enters`, `st.travel_region`, `rel.occupies`, `st.intersection` · from `accepted_nodes.jsonl`
- `NRS_484B_257_1_o1` span e6 "shall stop or yield at a clearly marked stop line or, if there is none, before entering the crosswalk on the near side of the intersection or, if there is none, then at the point nearest the intersection where the driver has a view of approaching traffic on the through highway." · `status` · carried by `dev.stop_sign`, `dev.yield_sign`, `kin.accel_longitudinal`, `st.stop_line`, `st.entrance_of`, `st.region_geometry`, `prim.region_offset_along`, `st.travel_region`, `st.crosswalk`, `rel.occupies`, `st.intersection`, `st.sight_along_way`, `st.highway`, `st.on_way`, `drv.motion.halted` · from `accepted_nodes.jsonl`
- `NRS_484B_257_1_o2` span f2 "the driver" · `agency` · carried by `ru.aggregate=DEF-NRS-484A-320::vehicle` · from `accepted_nodes.jsonl` — carried by identity classes only
- `NRS_484B_257_1_o2` span f6 "from such through highway" · `status` · carried by `st.highway`, `st.on_way`, `dev.stop_sign`, `dev.yield_sign`, `dev.governs`, `st.lane_enters`, `st.travel_region` · from `accepted_nodes.jsonl`
- `NRS_484B_257_2_o1` span g4 "The driver of a vehicle" · `agency` · carried by `ru.aggregate=DEF-NRS-484A-320::vehicle` · from `accepted_nodes.jsonl` — carried by identity classes only
- `NRS_484B_257_2_o1` span g8 "if a stop sign or a yield sign is erected at one or more entrances thereto" · `status` · carried by `dev.stop_sign`, `dev.yield_sign`, `dev.governs`, `st.lane_enters`, `st.travel_region`, `rel.occupies` · from `accepted_nodes.jsonl`
- `NRS_484B_257_2_o2` span g4 "The driver of a vehicle" · `agency` · carried by `ru.aggregate=DEF-NRS-484A-320::vehicle` · from `accepted_nodes.jsonl` — carried by identity classes only
- `NRS_484B_400_2a` span j1 "If the driver of a vehicle" · `agency` · carried by `ru.aggregate=DEF-NRS-484A-320::vehicle` · from `accepted_nodes.jsonl` — carried by identity classes only
- `NRS_484B_400_2b` span s1 "If the driver of a vehicle" · `agency` · carried by `ru.aggregate=DEF-NRS-484A-320::vehicle` · from `accepted_nodes.jsonl` — carried by identity classes only
- `NRS_484B_407` span s5 "where such vehicle cannot be seen by the driver of any other vehicle approaching from either direction within 500 feet." · `perception` · carried by `st.sight_distance` · from `accepted_nodes.jsonl`
- `NRS_484B_600_1a` span s1 "1. It is unlawful for any person to drive or operate a vehicle of any kind or character" · `agency` · carried by `ru.aggregate=DEF-NRS-484A-320::vehicle` · from `accepted_nodes.jsonl` — carried by identity classes only
- `NRS_484B_600_1c` span s1 "1. It is unlawful for any person to drive or operate a vehicle of any kind or character" · `agency` · carried by `ru.aggregate=DEF-NRS-484A-320::vehicle` · from `accepted_nodes.jsonl` — carried by identity classes only
- `NRS_484B_600_1c` span s4 "by a public authority" · `status` · carried by `dev.speed_limit_sign` · from `accepted_nodes.jsonl`
- `NRS_484B_600_1e` span s1 "1. It is unlawful for any person to drive or operate a vehicle of any kind or character" · `agency` · carried by `ru.aggregate=DEF-NRS-484A-320::vehicle` · from `accepted_nodes.jsonl` — carried by identity classes only

## (b) Readings whose span identity classes carry together with ids of another family (whether those ids are the conduct or the feature the words refer to is for the operator to check)

- `NRS_484B_250_2` span r6 "the driver of the vehicle on the left" · `agency` · carried by `ru.aggregate=DEF-NRS-484A-320::vehicle`, `rel.bearing` · from `accepted_nodes.jsonl`

## (c) Records with no observable reading whose span names a duty, a role or a status and is carried by identity classes only

(none)

## (d) Observable readings on a span that decides when the rule applies, by its role (whether the words belong to the category claimed is for the operator to check; nothing here judges a reading)

### condition

- `NRS_484B_253_o2` span u3 (condition) "intending to turn to the left" · `intention` · carried by `rel.occupies`, `st.intersection`, `drv.motion.yawing_left`, `drv.motion.turned_left_since_entering` · why: "The turning vehicle's intention to turn left is not observable (it is not the subject): it is read through the left turn under way within the intersection, as the words join it to 'the vehicle making the left turn'." · from `accepted_nodes.jsonl` (accepted)
- `NRS_484B_257_1_o2` span f6 (condition) "from such through highway" · `status` · carried by `st.highway`, `st.on_way`, `dev.stop_sign`, `dev.yield_sign`, `dev.governs`, `st.lane_enters`, `st.travel_region` · why: "'such through highway' is read through the signs: an intersecting highway none of whose approaches into the intersection carries a stop or yield sign; its legal designation is presumed from that sign pattern." · from `accepted_nodes.jsonl` (accepted)
- `NRS_484B_257_2_o1` span g8 (condition) "if a stop sign or a yield sign is erected at one or more entrances thereto" · `status` · carried by `dev.stop_sign`, `dev.yield_sign`, `dev.governs`, `st.lane_enters`, `st.travel_region`, `rel.occupies` · why: "the sign's being 'erected' by an authority is presumed from its presence." · from `accepted_nodes.jsonl` (accepted)
- `NRS_484B_407` span s5 (condition) "where such vehicle cannot be seen by the driver of any other vehicle approaching from either direction within 500 feet." · `perception` · carried by `st.sight_distance` · why: "'cannot be seen by the driver of any other vehicle approaching' is read through what could be seen at the place, st.sight_distance at x, whether or not a vehicle approaches; no driver's perception is read." · from `accepted_nodes.jsonl` (accepted)
- `NRS_484B_600_1c` span s4 (condition) "by a public authority" · `status` · carried by `dev.speed_limit_sign` · why: "That the speed was posted by a public authority is read from the presence of the speed limit sign governing the region; the authority's act is presumed from the sign." · from `accepted_nodes.jsonl` (accepted)

### exception

- `NRS_484B_227_1_o1` span f6 (exception) "except through an opening in the barrier or dividing section or space or at a crossover or intersection established by a public authority" · `status` · carried by `st.median_or_divider`, `st.intersection`, `rel.occupies` · why: "An opening, crossover or intersection 'established by a public authority' is read from its presence on the map; its official status is presumed." · from `accepted_nodes.jsonl` (accepted)
- `NRS_484B_227_1_o2` span a6 (exception) "except through an opening in the barrier or dividing section or space or at a crossover or intersection established by a public authority" · `status` · carried by `rel.occupies`, `st.intersection`, `st.median_or_divider`, `st.on_way` · why: "'established by a public authority' is the legal status of the opening, crossover or intersection, presumed from the feature's presence on the road." · from `iter-001/plan/blueprint.jsonl` (plan)
- `NRS_484B_227_1_o3` span a6 (exception) "except through an opening in the barrier or dividing section or space or at a crossover or intersection established by a public authority" · `status` · carried by `rel.occupies`, `st.intersection`, `st.median_or_divider`, `st.on_way`, `kin.time` · why: "'established by a public authority' is the legal status of the opening, crossover or intersection, presumed from the feature's presence on the road." · from `iter-001/plan/blueprint.jsonl` (plan)
- `NRS_484B_250_1` span s11 (exception) "this section does not apply at intersections controlled by official traffic-control devices" · `status` · carried by `dev.governs`, `dev.traffic_signal`, `dev.stop_sign`, `dev.yield_sign`, `st.intersection`, `st.lane_enters`, `st.lane`, `st.roadway`, `st.shoulder`, `st.bicycle_lane_or_path` · why: "That a sign or signal is official, placed by a public authority, is presumed from its presence on the road." · from `accepted_nodes.jsonl` (accepted)
- `NRS_484B_250_1` span s14 (exception) "is intending to" · `intention` · carried by `sig.turn_indicator`, `sig.hand_signal` · why: "The intention of 'one of the vehicles' (x or y) to turn left is read through the left signal that vehicle gives (turn indicator or hand signal); the turn under way is read by s15." · from `accepted_nodes.jsonl` (accepted)
- `NRS_484B_250_2` span r12 (exception) "this section does not apply at intersections controlled by official traffic-control devices" · `status` · carried by `dev.governs`, `dev.traffic_signal`, `dev.stop_sign`, `dev.yield_sign`, `st.intersection`, `st.lane_enters`, `st.travel_region` · why: "That a sign or signal is official, placed by a public authority, is presumed from its presence on the road." · from `accepted_nodes.jsonl` (accepted)
- `NRS_484B_250_2` span r15 (exception) "is intending to" · `intention` · carried by `sig.turn_indicator`, `sig.hand_signal` · why: "The intention of 'one of the vehicles' (x or y) to turn left is read through the left signal that vehicle gives; the turn under way is read by r16." · from `accepted_nodes.jsonl` (accepted)

### subject

- `NRS_484A_450_2` span a1 (subject) "Every driver of a vehicle" · `agency` · carried by `ru.aggregate=DEF-NRS-484A-320::vehicle` · why: "'driver' is read through the vehicle's controlled motion: a vehicle moving on the road is taken to be driven, and the duty binds the vehicle whoever or whatever controls it." · from `accepted_nodes.jsonl` (accepted)
- `NRS_484B_113_2` span g0 (subject) "The driver of a vehicle:" · `agency` · carried by `ru.aggregate=DEF-NRS-484A-320::vehicle` · why: "'driver' is read through the vehicle's controlled motion: a vehicle moving on the road is taken to be driven, and the duty binds the vehicle whoever or whatever controls it." · from `accepted_nodes.jsonl` (accepted)
- `NRS_484B_127_1` span c1 (subject) "The driver of a vehicle" · `agency` · carried by `ru.aggregate=DEF-NRS-484A-320::vehicle` · why: "'driver' is read through the vehicle's controlled motion: a vehicle moving on the road is taken to be driven." · from `accepted_nodes.jsonl` (accepted)
- `NRS_484B_127_2` span b1 (subject) "The driver of any truck or combination of vehicles" · `agency` · carried by `ru.aggregate=DEF-NRS-484A-305::truck`, `ru.aggregate=DEF-NRS-484A-050::combination_of_vehicles` · why: "'driver' is read through the vehicle's controlled motion: a vehicle moving on the road is taken to be driven." · from `accepted_nodes.jsonl` (accepted)
- `NRS_484B_127_3` span h1 (subject) "Motor vehicles being driven" · `agency` · carried by `ru.aggregate=DEF-NRS-484A-130::motor_vehicle` · why: "'being driven' is read through the vehicle's controlled motion: a vehicle moving on the road is taken to be driven." · from `accepted_nodes.jsonl` (accepted)
- `NRS_484B_250_1` span s2 (subject) "The driver of a vehicle" · `agency` · carried by `ru.aggregate=DEF-NRS-484A-320::vehicle` · why: "'driver' is read through the vehicle's controlled motion: the duty binds the vehicle x whoever or whatever controls it." · from `accepted_nodes.jsonl` (accepted)
- `NRS_484B_250_2` span r6 (subject) "the driver of the vehicle on the left" · `agency` · carried by `ru.aggregate=DEF-NRS-484A-320::vehicle`, `rel.bearing` · why: "'driver' is read through the vehicle's controlled motion: the duty binds the vehicle x whoever or whatever controls it." · from `accepted_nodes.jsonl` (accepted)
- `NRS_484B_250_4_o1` span s5 (subject) "the driver of the vehicle" · `agency` · carried by `ru.aggregate=DEF-NRS-484A-320::vehicle` · why: "'the driver' is read through the vehicle's controlled motion: the duty binds the vehicle's conduct whoever or whatever controls it." · from `accepted_nodes.jsonl` (accepted)
- `NRS_484B_250_4_o2` span s11 (subject) "the driver" · `agency` · carried by `ru.aggregate=DEF-NRS-484A-320::vehicle` · why: "'the driver' is read through the vehicle's controlled motion." · from `accepted_nodes.jsonl` (accepted)
- `NRS_484B_253_o1` span t1 (subject) "The driver of a vehicle" · `agency` · carried by `ru.aggregate=DEF-NRS-484A-320::vehicle` · why: "'driver' is read through the vehicle's controlled motion: the duty binds the vehicle x whoever or whatever controls it." · from `accepted_nodes.jsonl` (accepted)
- `NRS_484B_253_o2` span u10 (subject) "and the drivers of all other vehicles" · `agency` · carried by `ru.aggregate=DEF-NRS-484A-320::vehicle` · why: "'drivers' is read through the vehicles' controlled motion: the duty binds the vehicle x whoever or whatever controls it." · from `accepted_nodes.jsonl` (accepted)
- `NRS_484B_257_1_o1` span e5 (subject) "the driver of a vehicle" · `agency` · carried by `ru.aggregate=DEF-NRS-484A-320::vehicle` · why: "'the driver' is read through the vehicle's controlled motion." · from `accepted_nodes.jsonl` (accepted)
- `NRS_484B_257_1_o2` span f2 (subject) "the driver" · `agency` · carried by `ru.aggregate=DEF-NRS-484A-320::vehicle` · why: "'the driver' is read through the vehicle's controlled motion." · from `accepted_nodes.jsonl` (accepted)
- `NRS_484B_257_2_o1` span g4 (subject) "The driver of a vehicle" · `agency` · carried by `ru.aggregate=DEF-NRS-484A-320::vehicle` · why: "'The driver' is read through the vehicle's controlled motion." · from `accepted_nodes.jsonl` (accepted)
- `NRS_484B_257_2_o2` span g4 (subject) "The driver of a vehicle" · `agency` · carried by `ru.aggregate=DEF-NRS-484A-320::vehicle` · why: "'The driver' is read through the vehicle's controlled motion." · from `accepted_nodes.jsonl` (accepted)
- `NRS_484B_400_2a` span j1 (subject) "If the driver of a vehicle" · `agency` · carried by `ru.aggregate=DEF-NRS-484A-320::vehicle` · why: "'the driver' is read through the vehicle's controlled motion." · from `accepted_nodes.jsonl` (accepted)
- `NRS_484B_400_2b` span s1 (subject) "If the driver of a vehicle" · `agency` · carried by `ru.aggregate=DEF-NRS-484A-320::vehicle` · why: "'the driver of a vehicle' is read through the vehicle's controlled motion: the duty binds the vehicle's conduct whoever or whatever controls it (DEF-NRS-484A-080's subsections on automated driving systems decide who the driver is, not what the vehicle must do)." · from `accepted_nodes.jsonl` (accepted)
- `NRS_484B_600_1a` span s1 (subject) "1. It is unlawful for any person to drive or operate a vehicle of any kind or character" · `agency` · carried by `ru.aggregate=DEF-NRS-484A-320::vehicle` · why: "'drive or operate' is read through the vehicle's controlled motion: the duty binds the vehicle's conduct whoever or whatever controls it." · from `accepted_nodes.jsonl` (accepted)
- `NRS_484B_600_1c` span s1 (subject) "1. It is unlawful for any person to drive or operate a vehicle of any kind or character" · `agency` · carried by `ru.aggregate=DEF-NRS-484A-320::vehicle` · why: "'drive or operate' is read through the vehicle's controlled motion: the duty binds the vehicle's conduct whoever or whatever controls it." · from `accepted_nodes.jsonl` (accepted)
- `NRS_484B_600_1e` span s1 (subject) "1. It is unlawful for any person to drive or operate a vehicle of any kind or character" · `agency` · carried by `ru.aggregate=DEF-NRS-484A-320::vehicle` · why: "'drive or operate' is read through the vehicle's controlled motion: the duty binds the vehicle's conduct whoever or whatever controls it." · from `accepted_nodes.jsonl` (accepted)

### trigger

- `NRS_484A_450_2` span a3 (trigger) "indicated by a stop sign" · `status` · carried by `dev.stop_sign`, `dev.governs` · why: "A 'stop intersection indicated by a stop sign' is an intersection a stop sign governs for x's approach: the sign's presence is the evidence of the designation, whose official status is presumed." · from `accepted_nodes.jsonl` (accepted)
- `NRS_484B_220_1` span d1 (trigger) "Upon a highway designated and signposted for one-way traffic" · `status` · carried by `st.one_way_roadway`, `dev.regulatory_sign`, `dev.governs`, `rel.occupies` · why: "'designated and signposted' is read from the one-way roadway and the one-way sign governing it; their official status is presumed from their presence." · from `accepted_nodes.jsonl` (accepted)
- `NRS_484B_223_1b` span s1 (trigger) "If a highway has two or more clearly marked lanes" · `status` · carried by `st.highway`, `st.on_way`, `st.lane`, `st.lane_adjacency`, `st.lane_marking`, `rel.occupies` · why: "'clearly marked' is read by the ontology's convention: the dividing marking the scene records as a painted line on the side the lane shares with the lane moved into; its clarity or wear is not modelled, and a curb, no marking or an unobserved marking does not show the lanes marked." · from `iter-001/plan/blueprint.jsonl` (plan)
- `NRS_484B_227_1_o1` span f2 (trigger) "driven upon a divided highway" · `agency` · carried by `st.highway`, `st.median_or_divider`, `st.on_way`, `st.roadway`, `rel.occupies` · why: "'driven' is read through the vehicle's controlled motion: a vehicle moving on the road is taken to be driven." · from `accepted_nodes.jsonl` (accepted)
- `NRS_484B_227_1_o2` span a2 (trigger) "driven upon a divided highway" · `agency` · carried by `rel.occupies`, `st.highway`, `st.median_or_divider`, `st.on_way`, `st.roadway` · why: "'driven' is read through the vehicle's presence and controlled motion on the divided highway, whoever or whatever controls it." · from `iter-001/plan/blueprint.jsonl` (plan)
- `NRS_484B_227_1_o3` span a2 (trigger) "driven upon a divided highway" · `agency` · carried by `rel.occupies`, `st.highway`, `st.median_or_divider`, `st.on_way`, `st.roadway` · why: "'driven' is read through the vehicle's presence and controlled motion on the divided highway, whoever or whatever controls it." · from `iter-001/plan/blueprint.jsonl` (plan)
- `NRS_484B_257_1_o1` span e4 (trigger) "When proper signs have been erected," · `status` · carried by `dev.stop_sign`, `dev.yield_sign`, `dev.governs`, `st.lane_enters`, `st.travel_region`, `rel.occupies`, `st.intersection` · why: "'proper signs have been erected' is read through the presence of a stop or yield sign governing x's approach carrier; their propriety and erection by an authority are presumed from presence." · from `accepted_nodes.jsonl` (accepted)

Parts (e) and (f) are leads for the operator's review, a grouping only, not established defects: nothing in them merges a gap or judges a reading.

## (e) The run's gaps by the atom or operator they propose

(none)

## (f) Phrases a gap or a narrowing is on that the run's records carry in more than one way

- "if a stop sign or a yield sign is erected at one or more entrances thereto"
  - atoms: `NRS_484B_257_2_o2` g8 (condition)
  - narrowing: `NRS_484B_257_2_o1` g8 (condition)
- "intending to turn to the left"
  - atoms: `NRS_484B_253_o1` t3 (trigger)
  - narrowing: `NRS_484B_253_o2` u3 (condition)
- "the driver"
  - atoms: `NRS_484B_250_1` s13 (exception), `NRS_484B_250_2` r14 (exception), `NRS_484B_250_4_o2` s5 (subject), `NRS_484B_253_o2` u1 (condition), `NRS_484B_257_1_o2` e5 (subject)
  - narrowing: `NRS_484A_450_2` a5 (standard), `NRS_484B_113_2` g0 (subject), `NRS_484B_127_1` c1 (subject), `NRS_484B_127_2` b1 (subject), `NRS_484B_223_1b` s4 (obligation), `NRS_484B_250_1` s2 (subject), `NRS_484B_250_2` r6 (subject), `NRS_484B_250_4_o1` s5 (subject), `NRS_484B_250_4_o1` s6 (obligation), `NRS_484B_250_4_o2` s11 (subject), `NRS_484B_253_o1` t1 (subject), `NRS_484B_257_1_o1` e5 (subject), `NRS_484B_257_1_o1` e6 (obligation), `NRS_484B_257_1_o2` f2 (subject), `NRS_484B_257_2_o1` g4 (subject), `NRS_484B_257_2_o2` g4 (subject), `NRS_484B_400_2a` j1 (subject), `NRS_484B_400_2b` s1 (subject), `NRS_484B_407` s5 (condition)
- "the driver of a vehicle"
  - atoms: `NRS_484B_253_o2` u1 (condition), `NRS_484B_257_1_o2` e5 (subject)
  - narrowing: `NRS_484B_113_2` g0 (subject), `NRS_484B_127_1` c1 (subject), `NRS_484B_250_1` s2 (subject), `NRS_484B_253_o1` t1 (subject), `NRS_484B_257_1_o1` e5 (subject), `NRS_484B_257_2_o1` g4 (subject), `NRS_484B_257_2_o2` g4 (subject), `NRS_484B_400_2a` j1 (subject), `NRS_484B_400_2b` s1 (subject)
- "the driver of the vehicle"
  - atoms: `NRS_484B_250_4_o2` s5 (subject)
  - narrowing: `NRS_484B_250_2` r6 (subject), `NRS_484B_250_4_o1` s5 (subject)
- "the right-of-way"
  - atoms: `NRS_484B_257_1_o2` f4 (standard)
  - narrowing: `NRS_484B_250_1` s5 (standard), `NRS_484B_250_2` r8 (standard), `NRS_484B_253_o1` t5 (standard), `NRS_484B_253_o2` u13 (standard)
- "when proper signs have been erected"
  - atoms: `NRS_484B_257_1_o2` e4 (trigger)
  - narrowing: `NRS_484B_257_1_o1` e4 (trigger)

## (g) Declared facts the run's records read, with the laws that read them (what a data source must supply)

- `fact.travelling_in_same_organized_group` (membership, user_pair): the two road users are members of one organized group of road users travelling together — proposed, unreviewed
  - true when: the source's record of an organized group travelling together at the scene (an organizer's or escort's manifest, or the scenario author's assignment) lists both road users as its members; false when: the source holds a complete member list of every organized group travelling at the scene and no list holds both road users, or holds that no organized group travels at the scene
  - laws `NRS-484B-127-3` · nodes `NRS_484B_127_3`
