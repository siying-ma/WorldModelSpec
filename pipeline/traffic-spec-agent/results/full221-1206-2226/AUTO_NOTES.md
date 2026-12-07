# Feedback from iteration 1

selection asked in 4 batch(es) of at most 20 (definition, term) pairs, a definition never split
selection: 31 aggregate, 46 not an aggregate, 0 gap, of 77 defined term(s)
aggregate `DEF-LVMC-11-02-070::commercial_vehicle` admitted: included 1, covered 16, unresolved 0
aggregate `DEF-LVMC-11-02-082::electric_bicycle` admitted: included 1, covered 6, unresolved 0
aggregate `DEF-LVMC-11-02-083::electric_scooter` admitted: included 1, covered 5, unresolved 1; downgraded to unresolved: ru.official_vehicle (gate_contradiction)
aggregate `DEF-LVMC-11-02-090::limo` admitted: included 1, covered 13, unresolved 0
aggregate `DEF-LVMC-11-02-110::recreational_vehicle` admitted: included 0, covered 0, unresolved 18
aggregate `DEF-LVMC-11-02-120::rtc_bus` admitted: included 1, covered 15, unresolved 0
aggregate `DEF-LVMC-11-02-140::taxicab` admitted: included 0, covered 0, unresolved 17
aggregate `DEF-LVMC-11-02-150::shuttle_bus` admitted: included 1, covered 14, unresolved 0
aggregate `DEF-LVMC-11-02-150::tour_bus` admitted: included 1, covered 14, unresolved 0
aggregate `DEF-LVMC-11-02-170::trailer` admitted: included 0, covered 0, unresolved 4
aggregate `DEF-NRS-484A-020::authorized_emergency_vehicle` admitted: included 1, covered 17, unresolved 0
aggregate `DEF-NRS-484A-025::bicycle` admitted: included 1, covered 2, unresolved 1; downgraded to unresolved: ru.trailer (gate_contradiction)
aggregate `DEF-NRS-484A-030::bus` admitted: included 1, covered 16, unresolved 0
aggregate `DEF-NRS-484A-050::combination_of_vehicles` admitted: included 1, covered 1, unresolved 15; downgraded to unresolved: ru.fire_apparatus (underdetermined), ru.limousine (underdetermined), ru.moped (underdetermined), ru.motor_vehicle (underdetermined), ru.motorcycle (underdetermined), ru.official_vehicle (underdetermined), ru.school_bus (underdetermined), ru.taxicab (underdetermined), ru.tour_or_shuttle_bus (underdetermined), ru.tow_car (underdetermined), ru.trimobile (underdetermined), ru.truck (underdetermined)
aggregate `DEF-NRS-484A-125::moped` admitted: included 1, covered 15, unresolved 0
aggregate `DEF-NRS-484A-130::motor_vehicle` admitted: included 10, covered 1, unresolved 6; downgraded to unresolved: ru.bus (underdetermined), ru.commercial_motor_vehicle (underdetermined), ru.emergency_vehicle (underdetermined), ru.fire_apparatus (underdetermined), ru.transit_bus (underdetermined)
aggregate `DEF-NRS-484A-135::motorcycle` admitted: included 1, covered 0, unresolved 15; downgraded to unresolved: ru.bus (underdetermined), ru.commercial_motor_vehicle (underdetermined), ru.emergency_vehicle (underdetermined), ru.fire_apparatus (underdetermined), ru.limousine (underdetermined), ru.motor_vehicle (underdetermined), ru.official_vehicle (underdetermined), ru.school_bus (underdetermined), ru.taxicab (underdetermined), ru.tour_or_shuttle_bus (underdetermined), ru.tow_car (underdetermined), ru.transit_bus (underdetermined), ru.trimobile (underdetermined), ru.truck (underdetermined), ru.vehicle_combination (underdetermined)
aggregate `DEF-NRS-484A-160::passenger_vehicle` admitted: included 0, covered 0, unresolved 16
aggregate `DEF-NRS-484A-165::pedestrian` admitted: included 1, covered 2, unresolved 0
aggregate `DEF-NRS-484A-230::school_bus` admitted: included 1, covered 14, unresolved 0
aggregate `DEF-NRS-484A-270::taxicab` admitted: included 1, covered 13, unresolved 1; downgraded to unresolved: ru.transit_bus (gate_contradiction)
aggregate `DEF-NRS-484A-280::tow_car` admitted: included 1, covered 16, unresolved 0
aggregate `DEF-NRS-484A-305::truck` admitted: included 1, covered 16, unresolved 0
aggregate `DEF-NRS-484A-285::traffic` admitted: included 23, covered 2, unresolved 0
aggregate `DEF-NRS-484A-320::vehicle` admitted: included 18, covered 0, unresolved 0
aggregate `DEF-NRS-484A-460-2::high_occupancy_vehicle` admitted: included 18, covered 0, unresolved 0
aggregate `DEF-NRS-484B-017::electric_bicycle` admitted: included 1, covered 6, unresolved 0
aggregate `DEF-NRS-484B-018::electric_scooter` admitted: included 1, covered 0, unresolved 4; downgraded to unresolved: ru.bicycle (underdetermined), ru.commercial_motor_vehicle (underdetermined), ru.rail_vehicle (underdetermined), ru.vehicle_combination (underdetermined)
aggregate `DEF-NRS-486-038::moped` admitted: included 1, covered 15, unresolved 0
aggregate `DEF-NRS-486-041::motorcycle` admitted: included 1, covered 15, unresolved 0
aggregate `DEF-NRS-486-057::trimobile` admitted: included 1, covered 16, unresolved 0
concept `drv.position.enters_region`: gate OK — 3 witnesses, 1 names, reads 1 atom(s)
concept `drv.position.leaves_region`: gate OK — 3 witnesses, 1 names, reads 1 atom(s)
concept `drv.motion.at_rest`: gate OK — 3 witnesses, 1 names, reads 1 atom(s)
concept `drv.motion.moves_along_carrier`: gate OK — 3 witnesses, 3 names, reads 3 atom(s)
concept `drv.motion.moves_across_carrier`: gate OK — 3 witnesses, 3 names, reads 3 atom(s)
concept `drv.interaction.passes_alongside`: gate OK — 3 witnesses, 3 names, reads 3 atom(s)
concept `drv.motion.moves_against_carrier`: gate OK — 3 witnesses, 3 names, reads 3 atom(s)
concept `drv.motion.reversing`: gate OK — 3 witnesses, 2 names, reads 2 atom(s)
concept `drv.interaction.wholly_behind`: gate OK — 3 witnesses, 2 names, reads 2 atom(s)
concept `drv.interaction.wholly_behind`: accepted; the review's notes are recorded on it — Tested a road user with a large lateral offset whose longitudinal projection lies wholly behind the other user's projection. The body holds, agreeing with the contract; no lateral-alignment …
concept `drv.interaction.abreast`: gate OK — 3 witnesses, 3 names, reads 3 atom(s)
concept `drv.interaction.in_path_ahead`: gate OK — 3 witnesses, 2 names, reads 2 atom(s)
concept `drv.motion.circulates_clockwise_about`: gate OK — 3 witnesses, 3 names, reads 3 atom(s)
concept `drv.motion.standing`: gate OK — 3 witnesses, 2 names, reads 2 atom(s)
concept `drv.interaction.follows`: gate OK — 3 witnesses, 2 names, reads 2 atom(s)
concept `drv.interaction.follows`: review failed — divergence 1 (fails_wrongly) at t=0 ms: Tracks a and b share a straight lane, with b ahead and their headings aligned. A third user c is outside that lane, but shares a different, diagonally directed … — contract: holds, body: fails; contract: "b is ahead of a in the same lane along the lane direction (rel.ahead_behind_in_lane), their headings are aligned …" — upheld: In the executed scene track 3 at [10, 10] occupies only structures 2 and 3, not structure 1, the lane that tracks 1 and 2 share. The contract excludes only a road user ahead of a and behind b "in that lane", so it holds. The body's quantifier accepts ahead relations in any lane, and that changes what the contract denotes, so it fails wrongly. — "no third road user of the scene, of whatever class, is ahead of a and behind b in that lane"
concept `drv.position.lateral_intrusion`: gate OK — 3 witnesses, 2 names, reads 4 atom(s)
concept `drv.interaction.passes_oncoming`: gate OK — 3 witnesses, 2 names, reads 2 atom(s)
concept `drv.road.yield_controlled_carrier`: gate OK — 3 witnesses, 6 names, reads 5 atom(s)
concept `drv.interaction.passes_from_behind`: gate OK — 3 witnesses, 3 names, reads 3 atom(s)
concept `drv.interaction.passes_from_behind`: accepted; the review's notes are recorded on it — The body agrees with the contract on a two-observation pass with a large lateral offset: wholly behind followed by wholly ahead, with aligned headings.; The body correctly fails at the first observation when a is already wholly ahead and has never been wholly behind b in the recording.
concept `drv.motion.turns_to_opposite_direction`: gate OK — 3 witnesses, 1 names, reads 1 atom(s)
concept `drv.lane.enters_neighbour_lane`: gate OK — 3 witnesses, 7 names, reads 6 atom(s)
concept `drv.motion.heading_change_since_entry`: gate OK — 3 witnesses, 3 names, reads 3 atom(s)
concept `drv.motion.heading_change_since_entry`: accepted; the review's notes are recorded on it — The body correctly returned 30 deg for an entry 1.5 seconds earlier with step = 1000 ms and observations every 500 ms; step did not act as a look-back window.; The body correctly returned -10 deg for a half-second of rightward yaw after entry, excluding the entry sample's earlier yaw.; The long pre-entry observation-gap case could not be evaluated because the harness required denser sampling across that gap. No divergence is claimed for it.
concept `drv.motion.heading_change_since_entry_into_kind`: gate OK — 3 witnesses, 6 names, reads 3 atom(s)
concept `drv.motion.heading_change_since_entry_into_kind`: accepted; the review's notes are recorded on it — The body agreed with the contract on the evaluated traces: zero at an initially occupied observation, continued accumulation across adjoining regions of the same kind, and continued accumulation after …; Unknown occupancy immediately following known occupancy cannot itself hide a new entry. This case could not be evaluated: the harness classified its unknown result as incomplete occupancy …; When u first appears after the recording begins, already occupying the region, the contract specifies zero. The harness classified this test as incomplete occupancy observations, so no divergence was …
concept `drv.road.priority_way_at`: gate OK — 3 witnesses, 6 names, reads 9 atom(s); narrowings declared by the coder: 1
concept `drv.road.priority_way_at`: review failed — divergence 1 (holds_wrongly) at t=0 ms: The intersection lies on h, but h has no incoming approach at this intersection. The only incoming travel region belongs to another way and is stop-controlled … — contract: fails, body: holds; contract: "Not denoted: a designation of the way recorded anywhere but in its devices, an intersection where every approach or none …" — upheld: In the executed scene the only travel region entering intersection 1 is lane 4 (on way 3), which stop sign 5 governs. Every approach to x is therefore yield-controlled, and h has no uncontrolled approach. The contract expressly excludes such an intersection, so it fails there, while the body holds only because its universal condition over h's approaches is vacuously true. — "Not denoted: a designation of the way recorded anywhere but in its devices, an intersection where every approach or none is yield-controlled, or the alternating priority a steady signal gives."
concept `drv.position.halted_short_of_entrance_mark`: gate OK — 5 witnesses, 10 names, reads 11 atom(s)
concept `drv.control.stop_go_signal_operating`: gate VACUOUS — drv.control.stop_go_signal_operating@w: obligation leaf 27: atom st_crosswalk [TrafficSpec.Arg.var "r"]; drv.control.stop_go_signal_operating@w: obligation leaf 28: atom st_stop_line [TrafficSpec.Arg.var "r"]; drv.control.stop_go_signal_operating@w: obligation leaf 31: atom st_entrance_of [TrafficSpec.Arg.var "r", TrafficSpec.Arg.var "c#0"]; drv.control.stop_go_signal_operating@w: obligation leaf 33: atom dev_pedestrian_signal_state [TrafficSpec.Arg.var "p#0", TrafficSpec.Arg.lit "walk"] (one of 3 literal variants of this atom; none exercised)
`LVMC_11_12_070_A_o1`: held — uses ['drv.road.priority_way_at'], pending (under repair or waiting); no attempt counted
`LVMC_11_12_070_A_o2`: held — uses ['drv.road.priority_way_at'], pending (under repair or waiting); no attempt counted
`LVMC_11_12_070_B`: held — uses ['drv.road.priority_way_at'], pending (under repair or waiting); no attempt counted
`LVMC_11_12_080_A`: held — uses ['drv.interaction.follows'], pending (under repair or waiting); no attempt counted
`LVMC_11_12_080_B`: held — uses ['drv.interaction.follows'], pending (under repair or waiting); no attempt counted
`LVMC_11_16_040`: held — uses ['drv.road.priority_way_at'], pending (under repair or waiting); no attempt counted
`LVMC_11_30_020_o1`: held — uses ['drv.control.stop_go_signal_operating'], pending (under repair or waiting); no attempt counted
`LVMC_11_30_020_o2`: held — uses ['drv.control.stop_go_signal_operating'], pending (under repair or waiting); no attempt counted
`LVMC_11_30_070_A`: held — uses ['drv.control.stop_go_signal_operating'], pending (under repair or waiting); no attempt counted
`LVMC_11_52_040_A`: not coded, composes or calls `LVMC_11_52_070` (unpublished), not usable for building; kept for the next iteration, no attempt counted
`LVMC_11_52_040_B`: not coded, composes or calls `LVMC_11_52_070` (unpublished), not usable for building; kept for the next iteration, no attempt counted
`LVMC_11_52_130_A1`: not coded, composes or calls `LVMC_11_52_130_A3` (unpublished), not usable for building; kept for the next iteration, no attempt counted
`NRS_484B_127_1`: held — uses ['drv.interaction.follows'], pending (under repair or waiting); no attempt counted
`NRS_484B_127_2`: held — uses ['drv.interaction.follows'], pending (under repair or waiting); no attempt counted
`NRS_484B_127_3`: held — uses ['drv.interaction.follows'], pending (under repair or waiting); no attempt counted
`NRS_484B_208_1`: held — uses ['drv.interaction.follows'], pending (under repair or waiting); no attempt counted
`NRS_484B_217_2`: not coded, composes or calls `NRS_484B_413_2` (unpublished), not usable for building; kept for the next iteration, no attempt counted
`NRS_484B_253_o1`: not coded, composes or calls `NRS_484B_413_2` (unpublished), not usable for building; kept for the next iteration, no attempt counted
`NRS_484B_253_o2`: not coded, composes or calls `NRS_484B_413_2` (unpublished), not usable for building; kept for the next iteration, no attempt counted
`NRS_484B_257_1_o1`: held — uses ['drv.control.stop_go_signal_operating', 'drv.road.priority_way_at'], pending (under repair or waiting); no attempt counted
`NRS_484B_257_1_o2`: held — uses ['drv.control.stop_go_signal_operating', 'drv.road.priority_way_at'], pending (under repair or waiting); no attempt counted
`NRS_484B_250_1`: not coded, composes or calls `NRS_484B_250_4_o1` (unpublished), `NRS_484B_250_4_o2` (unpublished), not usable for building; kept for the next iteration, no attempt counted
`NRS_484B_250_2`: not coded, composes or calls `NRS_484B_250_4_o1` (unpublished), `NRS_484B_250_4_o2` (unpublished), not usable for building; kept for the next iteration, no attempt counted
`NRS_484B_257_2_o1`: held — uses ['drv.control.stop_go_signal_operating', 'drv.road.priority_way_at'], pending (under repair or waiting); no attempt counted
`NRS_484B_257_2_o2`: held — uses ['drv.control.stop_go_signal_operating', 'drv.road.priority_way_at'], pending (under repair or waiting); no attempt counted
`NRS_484B_267_2a`: not coded, composes or calls `NRS_484B_600_1a` (unpublished), not usable for building; kept for the next iteration, no attempt counted
`NRS_484B_267_1c`: not coded, composes or calls `NRS_484B_267_1b_o1` (unpublished), not usable for building; kept for the next iteration, no attempt counted
`NRS_484B_270_2b_o2`: not coded, composes or calls `NRS_484B_213_1` (unpublished), `NRS_484B_213_2a` (unpublished), `NRS_484B_213_2b` (unpublished), `NRS_484B_213_2c` (unpublished), `NRS_484B_217_2` (unpublished), not usable for building; kept for the next iteration, no attempt counted
`NRS_484B_270_3_o1`: not coded, composes or calls `NRS_484B_297_6_o1` (unpublished), `NRS_484B_297_6_o2` (unpublished), not usable for building; kept for the next iteration, no attempt counted
`NRS_484B_270_4`: not coded, composes or calls `NRS_484B_270_3_o1` (unpublished), `NRS_484B_270_3_o2` (unpublished), not usable for building; kept for the next iteration, no attempt counted
`NRS_484B_287_1a`: not coded, composes or calls `NRS_484B_290_o1` (unpublished), `NRS_484B_290_o2` (unpublished), `NRS_484B_290_o3` (unpublished), not usable for building; kept for the next iteration, no attempt counted
`NRS_484B_287_1b`: not coded, composes or calls `NRS_484B_290_o1` (unpublished), `NRS_484B_290_o2` (unpublished), `NRS_484B_290_o3` (unpublished), not usable for building; kept for the next iteration, no attempt counted
`NRS_484B_287_1c`: held — uses ['drv.control.stop_go_signal_operating'], pending (under repair or waiting); no attempt counted
`NRS_484B_287_1d`: not coded, composes or calls `NRS_484B_290_o1` (unpublished), `NRS_484B_290_o2` (unpublished), `NRS_484B_290_o3` (unpublished), not usable for building; kept for the next iteration, no attempt counted
`NRS_484B_287_1e`: not coded, composes or calls `NRS_484B_290_o1` (unpublished), `NRS_484B_290_o2` (unpublished), `NRS_484B_290_o3` (unpublished), not usable for building; kept for the next iteration, no attempt counted
`NRS_484B_283_1a`: held — uses ['drv.control.stop_go_signal_operating'], pending (under repair or waiting); no attempt counted
`NRS_484B_283_1b`: not coded, composes or calls `NRS_484B_287_1a` (unpublished), `NRS_484B_287_1b` (unpublished), `NRS_484B_287_1c` (unpublished), `NRS_484B_287_1d` (unpublished), `NRS_484B_287_1e` (unpublished), `NRS_484B_290_o1` (unpublished), `NRS_484B_290_o2` (unpublished), `NRS_484B_290_o3` (unpublished), `NRS_484B_350_1a` (unpublished), `NRS_484B_350_1b` (unpublished), not usable for building; kept for the next iteration, no attempt counted
`NRS_484B_283_1c`: not coded, composes or calls `NRS_484B_287_1a` (unpublished), `NRS_484B_287_1b` (unpublished), `NRS_484B_287_1c` (unpublished), `NRS_484B_287_1d` (unpublished), `NRS_484B_287_1e` (unpublished), `NRS_484B_290_o1` (unpublished), `NRS_484B_290_o2` (unpublished), `NRS_484B_290_o3` (unpublished), `NRS_484B_350_1a` (unpublished), `NRS_484B_350_1b` (unpublished), not usable for building; kept for the next iteration, no attempt counted
`NRS_484B_283_1d1`: not coded, composes or calls `NRS_484B_287_1a` (unpublished), `NRS_484B_287_1b` (unpublished), `NRS_484B_287_1c` (unpublished), `NRS_484B_287_1d` (unpublished), `NRS_484B_287_1e` (unpublished), `NRS_484B_290_o1` (unpublished), `NRS_484B_290_o2` (unpublished), `NRS_484B_290_o3` (unpublished), `NRS_484B_350_1a` (unpublished), `NRS_484B_350_1b` (unpublished), not usable for building; kept for the next iteration, no attempt counted
`NRS_484B_283_1d2`: not coded, composes or calls `NRS_484B_287_1a` (unpublished), `NRS_484B_287_1b` (unpublished), `NRS_484B_287_1c` (unpublished), `NRS_484B_287_1d` (unpublished), `NRS_484B_287_1e` (unpublished), `NRS_484B_290_o1` (unpublished), `NRS_484B_290_o2` (unpublished), `NRS_484B_290_o3` (unpublished), `NRS_484B_350_1a` (unpublished), `NRS_484B_350_1b` (unpublished), not usable for building; kept for the next iteration, no attempt counted
`NRS_484B_283_1d3_o1`: not coded, composes or calls `NRS_484B_287_1a` (unpublished), `NRS_484B_287_1b` (unpublished), `NRS_484B_287_1c` (unpublished), `NRS_484B_287_1d` (unpublished), `NRS_484B_287_1e` (unpublished), `NRS_484B_290_o1` (unpublished), `NRS_484B_290_o2` (unpublished), `NRS_484B_290_o3` (unpublished), `NRS_484B_350_1a` (unpublished), `NRS_484B_350_1b` (unpublished), not usable for building; kept for the next iteration, no attempt counted
`NRS_484B_283_1d3_o2`: not coded, composes or calls `NRS_484B_287_1a` (unpublished), `NRS_484B_287_1b` (unpublished), `NRS_484B_287_1c` (unpublished), `NRS_484B_287_1d` (unpublished), `NRS_484B_287_1e` (unpublished), `NRS_484B_290_o1` (unpublished), `NRS_484B_290_o2` (unpublished), `NRS_484B_290_o3` (unpublished), `NRS_484B_350_1a` (unpublished), `NRS_484B_350_1b` (unpublished), not usable for building; kept for the next iteration, no attempt counted
`NRS_484B_283_1d4_o1`: not coded, composes or calls `NRS_484B_287_1a` (unpublished), `NRS_484B_287_1b` (unpublished), `NRS_484B_287_1c` (unpublished), `NRS_484B_287_1d` (unpublished), `NRS_484B_287_1e` (unpublished), `NRS_484B_290_o1` (unpublished), `NRS_484B_290_o2` (unpublished), `NRS_484B_290_o3` (unpublished), `NRS_484B_350_1a` (unpublished), `NRS_484B_350_1b` (unpublished), not usable for building; kept for the next iteration, no attempt counted
`NRS_484B_283_1d4_o2`: not coded, composes or calls `NRS_484B_287_1a` (unpublished), `NRS_484B_287_1b` (unpublished), `NRS_484B_287_1c` (unpublished), `NRS_484B_287_1d` (unpublished), `NRS_484B_287_1e` (unpublished), `NRS_484B_290_o1` (unpublished), `NRS_484B_290_o2` (unpublished), `NRS_484B_290_o3` (unpublished), `NRS_484B_350_1a` (unpublished), `NRS_484B_350_1b` (unpublished), not usable for building; kept for the next iteration, no attempt counted
`NRS_484B_297_1`: not coded, composes or calls `NRS_484B_297_6_o1` (unpublished), `NRS_484B_297_6_o2` (unpublished), not usable for building; kept for the next iteration, no attempt counted
`NRS_484B_297_2`: not coded, composes or calls `NRS_484B_297_6_o1` (unpublished), `NRS_484B_297_6_o2` (unpublished), not usable for building; kept for the next iteration, no attempt counted
`NRS_484B_307_2b`: not coded, composes or calls `NRS_484B_283_1d1` (unpublished), `NRS_484B_283_1d2` (unpublished), `NRS_484B_283_1d3_o1` (unpublished), `NRS_484B_283_1d3_o2` (unpublished), `NRS_484B_283_1d4_o1` (unpublished), `NRS_484B_283_1d4_o2` (unpublished), not usable for building; kept for the next iteration, no attempt counted
`NRS_484B_307_4b`: not coded, composes or calls `NRS_484B_283_1d1` (unpublished), `NRS_484B_283_1d2` (unpublished), `NRS_484B_283_1d3_o1` (unpublished), `NRS_484B_283_1d3_o2` (unpublished), `NRS_484B_283_1d4_o1` (unpublished), `NRS_484B_283_1d4_o2` (unpublished), not usable for building; kept for the next iteration, no attempt counted
`NRS_484B_307_8a_o2`: not coded, composes or calls `NRS_484B_307_8c` (unpublished), `NRS_484B_307_8d` (unpublished), not usable for building; kept for the next iteration, no attempt counted
`NRS_484B_307_8b`: not coded, composes or calls `NRS_484B_283_1d1` (unpublished), `NRS_484B_283_1d2` (unpublished), `NRS_484B_283_1d3_o1` (unpublished), `NRS_484B_283_1d3_o2` (unpublished), `NRS_484B_283_1d4_o1` (unpublished), `NRS_484B_283_1d4_o2` (unpublished), not usable for building; kept for the next iteration, no attempt counted
`NRS_484B_307_9a_o1`: not coded, composes or calls `NRS_484B_307_9b` (unpublished), not usable for building; kept for the next iteration, no attempt counted
`NRS_484B_307_9c`: not coded, composes or calls `NRS_484B_283_1d1` (unpublished), `NRS_484B_283_1d2` (unpublished), `NRS_484B_283_1d3_o1` (unpublished), `NRS_484B_283_1d3_o2` (unpublished), `NRS_484B_283_1d4_o1` (unpublished), `NRS_484B_283_1d4_o2` (unpublished), not usable for building; kept for the next iteration, no attempt counted
`NRS_484B_300_1`: not coded, composes or calls `NRS_484B_307_12a` (unpublished), `NRS_484B_307_12b` (unpublished), `NRS_484B_307_2a` (unpublished), `NRS_484B_307_2b` (unpublished), `NRS_484B_307_3a` (unpublished), `NRS_484B_307_4a_o1` (unpublished), `NRS_484B_307_4a_o2` (unpublished), `NRS_484B_307_4b` (unpublished), `NRS_484B_307_5a_o1` (unpublished), `NRS_484B_307_5a_o2` (unpublished), `NRS_484B_307_6a` (unpublished), `NRS_484B_307_7a_o1` (unpublished), `NRS_484B_307_7a_o2` (unpublished), `NRS_484B_307_7a_o3` (unpublished), `NRS_484B_307_8a_o1` (unpublished), `NRS_484B_307_8a_o2` (unpublished), `NRS_484B_307_8b` (unpublished), `NRS_484B_307_8c` (unpublished), `NRS_484B_307_8d` (unpublished), `NRS_484B_307_8e` (unpublished), `NRS_484B_307_9a_o1` (unpublished), `NRS_484B_307_9a_o2` (unpublished), `NRS_484B_307_9b` (unpublished), `NRS_484B_307_9c` (unpublished), not usable for building; kept for the next iteration, no attempt counted
`NRS_484B_413_3`: held — uses ['drv.interaction.follows'], pending (under repair or waiting); no attempt counted
`NRS_484B_560_7b`: not coded, composes or calls `NRS_484B_300_1` (unpublished), not usable for building; kept for the next iteration, no attempt counted
`NRS_484B_627_1a`: held — uses ['drv.interaction.follows'], pending (under repair or waiting); no attempt counted
`NRS_484B_627_1b`: held — uses ['drv.interaction.follows'], pending (under repair or waiting); no attempt counted
`NRS_484D_100_1`: not coded, composes or calls `NRS_484D_165_3` (unpublished), not usable for building; kept for the next iteration, no attempt counted
`LVMC_11_16_030` proposed `p.crossing_signal_visibility_distance` = 150.0 m: distance from which an active grade-crossing device's indication must be visible to an approaching driver
`LVMC_11_16_090_A_o1` proposed `p.hard_acceleration` = 3.0 m/s^2: harsh-acceleration threshold of naturalistic driving and telematics studies (about 0.3 g): a longitudinal acceleration a
`LVMC_11_16_090_A_o1` proposed `p.exhibition_acceleration` = 4.5 m/s^2: full-throttle launch of a passenger car near its traction limit (about 0.45 g): an acceleration at or above it is a disp
`LVMC_11_20_040` proposed `p.stop_point_tolerance` = 5.0 m: stop-point tolerance: the farthest ground distance from the mark (a crosswalk, a stop line, or the edge of the region en
`LVMC_11_20_060_o2` proposed `p.pedestrian_yield_horizon` = 3.0 s: time-to-collision horizon of the traffic-conflict technique for vehicle-pedestrian conflicts: an approach to the clearan
`LVMC_11_20_060_o2` proposed `p.pedestrian_yield_clearance` = 1.5 m: distance between a vehicle and a pedestrian below which they are in conflict: about half a car width plus a pedestrian's
`LVMC_11_22_010` proposed `p.conflict_horizon` = 3.0 s: time-to-collision threshold of the traffic-conflict technique: an approach to the conflict clearance within it is a seri
`LVMC_11_22_010` proposed `p.conflict_clearance` = 2.5 m: centre distance at closest approach below which two vehicles' bodies would touch or nearly touch: about the half-length 
`LVMC_11_22_010` proposed `p.conflict_response_deceleration` = 1.5 m/s^2: deceleration showing a response to a conflict: above coasting and engine-braking levels
`LVMC_11_22_090_o1` proposed `p.door_opening_horizon` = 3.0 s: time ahead within which an approaching road user would reach an opening door: the time to swing a door open and begin to
`LVMC_11_22_090_o1` proposed `p.door_opening_clearance` = 3.0 m: centre distance at closest approach below which an approaching road user passes through the swept door zone: a car's hal
`LVMC_11_22_090_o2` proposed `p.door_open_passenger_time` = 60.0 s: time a passenger needs to board or alight through a vehicle door with belongings, about a minute
`LVMC_11_22_040_o2`: gate OK — 7 witnesses, 4 names, composes nothing
`LVMC_11_16_090_A_o1`: gate OK — 6 witnesses, 7 names, composes nothing
`LVMC_11_22_090_o2`: gate OK — 4 witnesses, 4 names, composes nothing
`LVMC_11_22_070`: gate OK — 7 witnesses, 4 names, composes nothing
`LVMC_11_22_010`: gate OK — 5 witnesses, 6 names, composes nothing
`LVMC_11_28_060_o4` proposed `p.siren_warning_horizon` = 8.0 s: time other road users need to perceive an emergency vehicle's siren and clear its path: a perception-reaction time plus 
`LVMC_11_28_060_o4` proposed `p.siren_warning_clearance` = 5.0 m: centre distance at closest approach within which another road user's path conflicts with the emergency vehicle's: about 
`LVMC_11_22_040_o1`: gate OK — 10 witnesses, 6 names, composes nothing
`LVMC_11_30_060_A` proposed `p.pedestrian_crossing_conflict_horizon` = 3.0 s: time-to-collision horizon of the traffic-conflict technique for a pedestrian crossing in front of a vehicle: an approach
`LVMC_11_30_060_A` proposed `p.pedestrian_crossing_conflict_clearance` = 3.0 m: centre distance at closest approach below which a vehicle's body and a pedestrian would touch or nearly touch: about a p
`LVMC_11_16_060`: gate OK — 8 witnesses, 11 names, composes nothing
`LVMC_11_22_020`: gate OK — 6 witnesses, 7 names, composes nothing
`LVMC_11_18_020`: gate OK — 6 witnesses, 11 names, composes nothing
`LVMC_11_30_040` proposed `p.pedestrian_passing_clearance` = 1.0 m: lateral room a walking pedestrian needs beside it: the pedestrian body ellipse width plus shy distance; a road user or o
`LVMC_11_22_090_o1`: gate OK — 6 witnesses, 6 names, composes nothing
`LVMC_11_30_050` proposed `p.pedestrian_along_way_tolerance` = 0.87 ratio: cosine of the largest angle between a pedestrian's motion and a lane's axis still counted as moving along the way: a ped
`LVMC_11_30_050` proposed `p.crossing_route_angle_tolerance` = 0.26 ratio: cosine of the angle between a crossing pedestrian's motion and the lane axis at or below which the motion counts as at r
`LVMC_11_22_050`: gate UNCLAIMED_ATOM — st_lane
`LVMC_11_22_050`: gate UNCLAIMED_ATOM — sent to a node repair session; no attempt counted
`LVMC_11_28_060_o2`: gate OK — 7 witnesses, 2 names, composes nothing
`LVMC_11_30_090` proposed `p.sidewalk_reach` = 12.0 m: ground distance from a pedestrian on the roadway within which a sidewalk of the same way counts as provided at its place
`LVMC_11_20_060_o2`: gate OK — 6 witnesses, 10 names, composes nothing
`LVMC_11_30_100` proposed `p.walkway_practicability_reach` = 15.0 m: ground distance from a pedestrian within which an impassable section on its left makes walking on the left side impracti
`LVMC_11_28_060_o3`: gate OK — 5 witnesses, 2 names, composes nothing
`LVMC_11_16_030`: gate OK — 8 witnesses, 17 names, composes nothing
`LVMC_11_22_100`: gate OK — 12 witnesses, 11 names, composes nothing
`LVMC_11_30_140_B_o1` proposed `p.immediate_stop_window` = 4.5 s: time within which a road user bound to stop at once comes to rest: a driver perception-reaction time plus the braking ti
`LVMC_11_28_060_o4`: gate OK — 8 witnesses, 4 names, composes nothing
`LVMC_11_20_060_o3`: gate OK — 8 witnesses, 11 names, composes nothing
`LVMC_11_20_060_o1`: gate OK — 7 witnesses, 9 names, composes nothing
`LVMC_11_27_010_A`: gate OK — 12 witnesses, 13 names, composes nothing
`LVMC_11_30_050`: gate OK — 6 witnesses, 8 names, composes nothing
`LVMC_11_30_030`: gate UNANCHORED_VARIABLE — in the applicability, the quantified variable `w` shares no atom with a binder, nor with a variable of that formula that does: the region, device or user it ranges over is any in the scene, not the subject's — tie it in that formula through `rel_occupies`, `st_region_geometry_distance`, `dev_governs` or a relation to a binder; a negated `same` ties nothing, and a relation in another formula of the rule does not anchor it (the record's claims are already checked); in the applicability, the quantified variable `c` shares no atom with a binder, nor with a variable of that formula that does: the region, device or user it ranges over is any in the scene, not the subject's — tie it in that formula through `rel_occupies`, `st_region_geometry_distance`, `dev_governs` or a relation to a binder; a negated `same` ties nothing, and a relation in another formula of the rule does not anchor it (the record's claims are already checked); in the applicability, the quantified variable `p` shares no atom with a binder, nor with a variable of that formula that does: the region, device or user it ranges over is any in the scene, not the subject's — tie it in that formula through `rel_occupies`, `st_region_geometry_distance`, `dev_governs` or a relation to a binder; a negated `same` ties nothing, and a relation in another formula of the rule does not anchor it (the record's claims are already checked)
`LVMC_11_30_030`: gate UNANCHORED_VARIABLE — sent to a node repair session; no attempt counted
`LVMC_11_30_070_B`: gate OK — 7 witnesses, 6 names, composes nothing
`LVMC_11_40_100_o1` proposed `p.bicycle_right_edge_offset` = 1.2 m: lateral distance from a cyclist's reference point to the right edge of the roadway within which the cyclist rides as nea
`LVMC_11_30_090`: gate OK — 9 witnesses, 9 names, composes nothing
`LVMC_11_40_100_o2` proposed `p.bicycle_passing_clearance` = 1.0 m: lateral gap between a passing cyclist's body and the vehicle it passes below which the cyclist rides within the door and
`LVMC_11_30_100`: gate OK — 6 witnesses, 12 names, composes nothing
`LVMC_11_40_110` proposed `p.abreast_lateral_gap` = 1.0 m: largest lateral gap between the bodies of two riders side by side still counted as one rank of riders travelling togethe
`LVMC_11_30_060_B`: gate OK — 9 witnesses, 10 names, composes nothing
`LVMC_11_40_120` proposed `p.bicycle_path_reach` = 10.0 m: ground distance from a rider on the roadway within which a bicycle path or lane on the same highway is at hand to use: a
`LVMC_11_30_040`: gate OK — 13 witnesses, 12 names, composes nothing
`LVMC_11_40_130` proposed `p.bicycle_perception_reaction_time` = 2.5 s: bicyclist perception-reaction time used in bicycle stopping sight distance: the time before braking begins, during which
`LVMC_11_40_130` proposed `p.bicycle_braking_deceleration_dry` = 4.9 m/s^2: deceleration a bicycle reaches under braking on a dry paved surface in stopping sight distance design
`LVMC_11_40_130` proposed `p.bicycle_braking_deceleration_wet` = 2.4 m/s^2: deceleration a bicycle reaches under braking on a wet paved surface in stopping sight distance design: half the dry valu
`LVMC_11_40_130` proposed `p.bicycle_braking_deceleration_ice` = 1.0 m/s^2: deceleration a bicycle reaches under braking on an icy or snow-covered surface, a fraction of the wet value in proportio
`LVMC_11_40_130` proposed `p.bicycle_lateral_acceleration_max` = 2.6 m/s^2: largest lateral acceleration of a bicycle in a bend at the design lean angle of bicycle path curves
`LVMC_11_30_060_A`: gate OK — 10 witnesses, 10 names, composes nothing
`LVMC_11_38_030`: gate OK — 8 witnesses, 5 names, composes nothing
`LVMC_11_30_130_o2`: gate OK — 5 witnesses, 8 names, composes nothing
`LVMC_11_30_130_o1`: gate OK — 8 witnesses, 8 names, composes nothing
`LVMC_11_38_120_B`: gate OK — 6 witnesses, 6 names, composes nothing
`LVMC_11_32_040`: gate OK — 10 witnesses, 10 names, composes nothing
`LVMC_11_30_140_B_o1`: gate OK — 8 witnesses, 7 names, composes nothing
`LVMC_11_40_100_o1`: gate OK — 9 witnesses, 7 names, composes nothing
`LVMC_11_38_050`: gate OK — 8 witnesses, 6 names, composes nothing
`LVMC_11_30_140_B_o2`: gate OK — 6 witnesses, 6 names, composes nothing
`LVMC_11_43_010_C1` proposed `p.turn_heading_min` = 45.0 deg: heading change through a junction at or beyond which the passage counts as a turn to that side rather than straight trav
`LVMC_11_40_100_o2`: gate OK — 10 witnesses, 8 names, composes nothing
`LVMC_11_40_180_A`: gate OK — 9 witnesses, 4 names, composes nothing
`LVMC_11_40_180_C_o1`: gate OK — 7 witnesses, 6 names, composes nothing
`LVMC_11_40_180_B`: gate OK — 15 witnesses, 11 names, composes nothing
`LVMC_11_40_110`: gate OK — 8 witnesses, 6 names, composes nothing
`LVMC_11_40_070`: gate OK — 11 witnesses, 11 names, composes nothing; reported, not judged: 7 witness(es) not decided with the run's library as the rule-set members
`LVMC_11_52_030_A` proposed `p.mail_drop_box_reach` = 3.0 m: ground distance between a halted vehicle's body and a curbside mail drop box within which the box is at the vehicle's lo
`LVMC_11_52_030_A` proposed `p.mail_deposit_stop_time` = 60.0 s: time a driver needs to deposit mail in a curbside drop box, from the window or by stepping out and returning: about a mi
`LVMC_11_40_140_o1`: gate CHECK_FAIL — applicability.and[1].body.and[1].body.or[1]: inline body of accepted `drv.position.leaves_region`; claim and call that concept with these arguments and parameters instead of copying its formula: {'s': {'var': 's'}, 'r': {'var': 'e'}}, {}; obligation.body.implies[0].and[1].body.or[1]: inline body of accepted `drv.position.leaves_region`; claim and call that concept with these arguments and parameters instead of copying its formula: {'s': {'var': 's'}, 'r': {'var': 'e'}}, {}
`LVMC_11_40_140_o1`: gate CHECK_FAIL — sent to a node repair session; no attempt counted
`LVMC_11_43_010_A`: gate OK — 5 witnesses, 4 names, composes nothing
`LVMC_11_52_070` proposed `p.angle_parking_lane_reach` = 1.5 m: ground distance from the body of a vehicle in an angle-parking stall within which a lane is the travel lane the stall op
`LVMC_11_20_040`: gate OK — 16 witnesses, 15 names, composes nothing
`LVMC_11_40_120`: gate OK — 12 witnesses, 15 names, composes nothing
`LVMC_11_40_130`: gate OK — 8 witnesses, 9 names, composes nothing; narrowings declared by the coder: 1
`LVMC_11_40_140_o2`: gate OK — 6 witnesses, 8 names, composes nothing
`LVMC_11_52_130_A10` proposed `p.curb_adjacency_reach` = 0.6 m: largest ground distance between a halted vehicle's body and the curb or roadway edge at which the vehicle stands at the 
`LVMC_11_52_130_A10` proposed `p.double_parking_lateral_gap` = 1.5 m: largest gap between the bodies of a halted vehicle and the curbside vehicle beside it at which the halted vehicle stands
`LVMC_11_43_010_B_o2`: gate OK — 6 witnesses, 5 names, composes nothing
`LVMC_11_43_010_B_o1`: gate OK — 7 witnesses, 6 names, composes nothing
`LVMC_11_48_050`: gate OK — 9 witnesses, 9 names, composes nothing
`LVMC_11_40_180_C_o2`: gate OK — 9 witnesses, 7 names, composes nothing
`LVMC_11_46_030_o2`: gate OK — 13 witnesses, 18 names, composes nothing
`LVMC_11_52_030_B`: gate WITNESS_FAIL — forbid: expected violated, got unknown for [aggregate_unresolved:DEF-LVMC-11-02-140::taxicab]; permit: expected compliant, got unknown for [aggregate_unresolved:DEF-LVMC-11-02-140::taxicab]; blind: unknown for [aggregate_unresolved:DEF-LVMC-11-02-140::taxicab], not for an atom the manifest masks; the manifest masks sig.door_open; purpose_standing_or_parking_halt: expected violated, got unknown for [aggregate_unresolved:DEF-LVMC-11-02-140::taxicab]
`LVMC_11_52_030_B`: gate WITNESS_FAIL — sent to a node repair session; no attempt counted
`LVMC_11_52_070`: gate OK — 7 witnesses, 13 names, composes nothing
`LVMC_11_46_030_o1`: gate OK — 14 witnesses, 18 names, composes nothing
`LVMC_11_52_130_A5` proposed `p.curbside_frontage_reach` = 3.5 m: largest ground distance between a halted vehicle's body and a feature at the side of the roadway, the vehicle abreast of
`LVMC_11_43_010_C2`: gate OK — 6 witnesses, 8 names, composes nothing
`LVMC_11_52_060`: gate OK — 8 witnesses, 11 names, composes nothing
`LVMC_11_52_050`: gate OK — 7 witnesses, 13 names, composes nothing
`LVMC_11_52_030_A`: gate OK — 17 witnesses, 25 names, composes nothing
`LVMC_11_43_010_C1`: gate OK — 6 witnesses, 7 names, composes nothing
`LVMC_11_48_060`: gate OK — 5 witnesses, 9 names, composes nothing
`LVMC_11_52_136`: gate OK — 7 witnesses, 6 names, composes nothing
`LVMC_11_52_130_A12`: gate OK — 16 witnesses, 26 names, composes nothing; reported, not judged: 6 witness(es) not decided with the run's library as the rule-set members
`LVMC_11_52_305_A` proposed `p.commercial_loading_dwell_time` = 1200 s: longest curbside dwell of a commercial vehicle delivering or collecting goods or passengers at one address, the upper en
`LVMC_11_52_130_A14`: gate OK — 16 witnesses, 27 names, composes nothing; reported, not judged: 6 witness(es) not decided with the run's library as the rule-set members
`LVMC_11_52_130_A3`: gate OK — 19 witnesses, 28 names, composes nothing; reported, not judged: 6 witness(es) not decided with the run's library as the rule-set members
`LVMC_11_52_130_A16`: gate OK — 16 witnesses, 26 names, composes nothing; reported, not judged: 7 witness(es) not decided with the run's library as the rule-set members
`LVMC_11_52_130_A11`: gate OK — 16 witnesses, 25 names, composes nothing; reported, not judged: 5 witness(es) not decided with the run's library as the rule-set members
`LVMC_11_52_130_A2`: gate OK — 16 witnesses, 28 names, composes nothing; reported, not judged: 7 witness(es) not decided with the run's library as the rule-set members
`LVMC_11_60_080` proposed `p.taxistand_approach_reach` = 12.0 m: largest gap between the bodies of a taxicab and a vehicle halted on a taxicab stand ahead of it at which the cab is wait
`LVMC_11_52_300`: gate OK — 6 witnesses, 6 names, composes nothing
`LVMC_11_52_130_A10`: gate OK — 16 witnesses, 29 names, composes nothing; reported, not judged: 5 witness(es) not decided with the run's library as the rule-set members
`LVMC_11_52_340`: gate OK — 9 witnesses, 7 names, composes nothing
`LVMC_11_52_130_A6`: gate OK — 14 witnesses, 27 names, composes nothing; reported, not judged: 5 witness(es) not decided with the run's library as the rule-set members
`LVMC_11_52_130_A5`: gate OK — 17 witnesses, 29 names, composes nothing; reported, not judged: 6 witness(es) not decided with the run's library as the rule-set members
`NRS_484B_113_2` proposed `p.yaw_rate_resolution` = 1.0 deg/s: yaw-rate resolution of a vehicle's inertial measurement: a magnitude at or below it reads as no turning
`LVMC_11_52_305_A`: gate OK — 12 witnesses, 16 names, composes nothing
`LVMC_11_52_130_A8`: gate OK — 15 witnesses, 28 names, composes nothing; reported, not judged: 7 witness(es) not decided with the run's library as the rule-set members
`LVMC_11_60_040`: gate WITNESS_FAIL — forbid: expected violated, got unknown for [aggregate_unresolved:DEF-LVMC-11-02-140::taxicab]; permit: expected compliant, got unknown for [aggregate_unresolved:DEF-LVMC-11-02-140::taxicab]; blind: unknown for [aggregate_unresolved:DEF-LVMC-11-02-140::taxicab], not for an atom the manifest masks; the manifest masks sig.door_open; branch_1: expected compliant, got unknown for [aggregate_unresolved:DEF-LVMC-11-02-140::taxicab]
`LVMC_11_60_040`: gate WITNESS_FAIL — sent to a node repair session; no attempt counted
`LVMC_11_60_020`: gate WITNESS_FAIL — branch_1: expected violated, got unknown for [aggregate_unresolved:DEF-LVMC-11-02-140::taxicab]
`LVMC_11_60_020`: gate WITNESS_FAIL — sent to a node repair session; no attempt counted
`NRS_484B_153_3` proposed `p.door_open_loading_time` = 120.0 s: time a person needs for the immediate loading or unloading of passengers or of hand-carried cargo through one open vehic
`LVMC_11_52_130_A4`: gate OK — 23 witnesses, 36 names, composes nothing; reported, not judged: 13 witness(es) not decided with the run's library as the rule-set members
`NRS_484B_203_1_o1` proposed `p.oncoming_heading_tolerance` = 0.9 ratio: cosine of the largest angle off exactly opposed between two vehicles' headings still counted as travelling in opposite d
`LVMC_11_60_030_A5`: gate OK — 10 witnesses, 11 names, composes nothing
`NRS_484B_203_1_o2` proposed `p.half_road_encroachment_tolerance` = 0.3 m: lateral reach of a vehicle's body past the centre of a two-lane road still counted as giving the other half as nearly as
`NRS_484B_110`: gate OK — 7 witnesses, 4 names, composes nothing
`NRS_484B_210_1` proposed `p.pavement_obstruction_reach` = 3.5 m: ground distance from a vehicle's body within which an obstruction lies on the pavement the vehicle travels: about one la
`LVMC_11_52_130_A9`: gate OK — 19 witnesses, 30 names, composes nothing; reported, not judged: 9 witness(es) not decided with the run's library as the rule-set members
`NRS_484B_153_3`: gate OK — 5 witnesses, 4 names, composes nothing
`LVMC_11_52_130_A7`: gate OK — 28 witnesses, 32 names, composes nothing; reported, not judged: 14 witness(es) not decided with the run's library as the rule-set members
`NRS_484B_213_1` proposed `p.passing_sight_time` = 11.0 s: minimum passing sight distance per unit of the vehicle's speed: the MUTCD minimum passing sight distance divided by its 
`NRS_484B_213_1` proposed `p.passing_completion_time` = 10.0 s: time a passing vehicle spends in the opposing lane to complete a pass on a two-lane highway: a road user that would come
`LVMC_11_52_130_A15`: gate OK — 20 witnesses, 32 names, composes nothing; reported, not judged: 9 witness(es) not decided with the run's library as the rule-set members
`NRS_484B_213_2a` proposed `p.curvature_resolution` = 0.001 1/m: curvature resolution of map geometry: a horizontal curvature whose magnitude is at or below it reads as straight road
`LVMC_11_60_080`: gate OK — 18 witnesses, 21 names, composes nothing
`NRS_484B_117_1`: gate OK — 9 witnesses, 7 names, composes nothing
`NRS_484B_153_2`: gate OK — 6 witnesses, 8 names, composes nothing
`NRS_484B_113_2`: gate OK — 6 witnesses, 7 names, composes nothing
`NRS_484B_113_3`: gate OK — 6 witnesses, 7 names, composes nothing
`NRS_484B_203_1_o1`: gate OK — 9 witnesses, 4 names, composes nothing
`NRS_484B_220_2`: gate OK — 4 witnesses, 4 names, composes nothing
`NRS_484B_220_1`: gate OK — 4 witnesses, 7 names, composes nothing
`NRS_484B_210_2`: gate OK — 10 witnesses, 6 names, composes nothing
`NRS_484B_213_2a`: gate OK — 6 witnesses, 13 names, composes nothing; narrowings declared by the coder: 1
`NRS_484B_213_2b`: gate OK — 7 witnesses, 12 names, composes nothing
`NRS_484B_213_2c`: gate OK — 7 witnesses, 12 names, composes nothing; narrowings declared by the coder: 1
`NRS_484B_203_1_o2`: gate UNUSED_CLAIM — prim_region_lateral_offset
`NRS_484B_203_1_o2`: gate UNUSED_CLAIM — sent to a node repair session; no attempt counted
`NRS_484B_210_3`: gate OK — 9 witnesses, 9 names, composes nothing
`NRS_484B_223_1b`: gate OK — 8 witnesses, 11 names, composes nothing
`NRS_484B_223_4a`: gate OK — 6 witnesses, 5 names, composes nothing
`NRS_484B_213_1`: gate OK — 14 witnesses, 16 names, composes nothing; narrowings declared by the coder: 1
`NRS_484B_227_1_o1`: gate OK — 7 witnesses, 10 names, composes nothing
`LVMC_11_60_090`: gate OK — 8 witnesses, 13 names, composes nothing
`NRS_484B_413_2`: gate OK — 8 witnesses, 10 names, composes nothing
`NRS_484B_267_1b_o1` proposed `p.pull_over_time` = 8.0 s: time a driver needs, on the immediate approach of an emergency vehicle, to perceive it and move to the right-hand edge o
`NRS_484B_267_1b_o1` proposed `p.pull_over_edge_offset` = 1.5 m: largest lateral distance from a vehicle's reference point to the right edge of the roadway at which it stands as close a
`NRS_484B_267_1b_o1` proposed `p.curb_parallel_heading_tolerance` = 0.98 ratio: cosine of the largest angle between a halted vehicle's heading and the axis of the lane along the curb still counted as 
`NRS_484B_223_3b`: gate OK — 5 witnesses, 8 names, composes nothing
`NRS_484B_223_3a`: gate OK — 5 witnesses, 5 names, composes nothing
`NRS_484B_600_1a` proposed `p.stopping_deceleration_dry` = 4.5 m/s^2: deceleration a driver applies when stopping for a hazard on a dry pavement: a firm but controlled braking level, above t
`NRS_484B_600_1a` proposed `p.stopping_deceleration_wet` = 3.4 m/s^2: deceleration of the stopping-sight-distance design model, chosen so that most drivers can stop on a wet pavement
`NRS_484B_600_1a` proposed `p.stopping_deceleration_ice` = 1.5 m/s^2: deceleration achievable on an icy or snow-covered surface, a tyre-road friction of about 0.15
`NRS_484B_600_1a` proposed `p.curve_lateral_acceleration` = 2.0 m/s^2: largest lateral acceleration a driver accepts in a horizontal curve: the side-friction factor of horizontal curve design
`NRS_484B_600_1a` proposed `p.lane_keeping_deviation_per_speed` = 0.02 s: lateral lane-keeping deviation per unit of speed: a vehicle's lateral position wanders by about this many metres for eac
`NRS_484B_600_1a` proposed `p.headlamp_sight_distance` = 75.0 m: distance a low-beam headlamp illuminates the road ahead at night: in darkness a driver sees no farther
`NRS_484B_267_1a`: gate OK — 6 witnesses, 13 names, composes nothing
`NRS_484B_227_1_o2`: gate OK — 11 witnesses, 12 names, composes nothing
`NRS_484B_223_3c`: gate OK — 6 witnesses, 7 names, composes nothing
`NRS_484B_263_o1`: gate OK — 6 witnesses, 9 names, composes nothing
`NRS_484A_450_2`: gate OK — 13 witnesses, 15 names, composes nothing
`NRS_484B_263_o2`: gate OK — 10 witnesses, 9 names, composes nothing
`NRS_484B_223_4b`: gate OK — 9 witnesses, 10 names, composes nothing
`NRS_484B_210_1`: gate OK — 21 witnesses, 34 names, composes nothing
`NRS_484B_270_2a_o1`: gate OK — 10 witnesses, 9 names, composes nothing
`NRS_484B_297_6_o1` proposed `p.obstruction_reach` = 3.0 m: ground distance between a pedestrian's body and an impassable section of the sidewalk within which the pedestrian has co
`NRS_484B_297_6_o1` proposed `p.detour_side_offset` = 1.0 m: largest ground distance between the body of a pedestrian walking on the highway around a sidewalk obstruction and the si
`NRS_484B_250_4_o2`: gate OK — 10 witnesses, 14 names, composes nothing
`NRS_484B_297_6_o2` proposed `p.sidewalk_return_time` = 5.0 s: time a pedestrian walking on the highway beside the sidewalk needs, once past an obstruction and with the sidewalk at ha
`NRS_484B_270_2b_o1`: gate OK — 7 witnesses, 9 names, composes nothing
`NRS_484B_270_3_o2` proposed `p.driveway_access_time` = 5.0 s: time a vehicle turning into or out of a driveway or alley takes to cross the bicycle lane beside the entrance at turning
`NRS_484B_270_3_o2` proposed `p.conflict_avoidance_time` = 5.0 s: time a vehicle that has moved out of its path to avoid a conflict with other traffic remains out of it: a lateral evasiv
`NRS_484B_270_1`: gate OK — 5 witnesses, 5 names, composes nothing; reported, not judged: 3 witness(es) not decided with the run's library as the rule-set members
`NRS_484B_267_1b_o2`: gate OK — 14 witnesses, 22 names, composes nothing
`NRS_484B_270_2b_o3`: gate OK — 5 witnesses, 12 names, composes nothing
`NRS_484B_267_2b`: gate OK — 9 witnesses, 16 names, composes nothing
`NRS_484B_270_2a_o2`: gate OK — 7 witnesses, 10 names, composes nothing
`NRS_484B_280_1c` proposed `p.pedestrian_vicinity_reach` = 5.0 m: ground distance between a pedestrian's body and a place within which the pedestrian is near it: about a lane width plus 
`NRS_484B_280_1c` proposed `p.boarding_reach` = 1.0 m: largest gap between a pedestrian's body and a public transport vehicle showing a door open at which the pedestrian is in
`NRS_484B_297_6_o2`: gate OK — 4 witnesses, 10 names, composes nothing
`NRS_484B_290_o1` proposed `p.pedestrian_encounter_reach` = 15.0 m: largest gap between a vehicle's body and a pedestrian's body at which the vehicle has come upon the pedestrian, and at w
`NRS_484B_267_2c`: gate OK — 10 witnesses, 19 names, composes nothing
`NRS_484B_267_2d`: gate VACUOUS — applicability leaf 7: atom rel_visible [TrafficSpec.Arg.var "s", TrafficSpec.Arg.var "e"]; applicability leaf 8: atom sig_hand_signal [TrafficSpec.Arg.var "e", TrafficSpec.Arg.lit "no_signal"]; applicability leaf 9: atom sig_turn_indicator [TrafficSpec.Arg.var "e", TrafficSpec.Arg.lit "left"] (one of 2 literal variants of this atom; none exercised); obligation leaf 7: atom rel_visible [TrafficSpec.Arg.var "s", TrafficSpec.Arg.var "e"]
`NRS_484B_267_2d`: gate VACUOUS — sent to a node repair session; no attempt counted
`NRS_484B_260`: gate OK — 9 witnesses, 12 names, composes nothing
`NRS_484B_297_6_o1`: gate OK — 8 witnesses, 11 names, composes nothing
`NRS_484A_450_3`: gate OK — 17 witnesses, 17 names, composes nothing
`NRS_484B_250_4_o1`: gate OK — 11 witnesses, 16 names, composes nothing
`NRS_484B_290_o1`: gate OK — 5 witnesses, 8 names, composes nothing
`NRS_484B_290_o2`: gate OK — 8 witnesses, 8 names, composes nothing
`NRS_484B_270_7b`: gate OK — 6 witnesses, 6 names, composes nothing
`NRS_484B_350_1a`: gate OK — 11 witnesses, 9 names, composes nothing
`NRS_484B_307_4a_o1` proposed `p.u_turn_heading_min` = 135.0 deg: heading change at or beyond which a turn counts as reversing the direction of travel: midway between a right-angle turn 
`NRS_484B_293`: gate OK — 10 witnesses, 12 names, composes nothing
`NRS_484B_280_1a`: gate UNANCHORED_VARIABLE — in the applicability, the quantified variable `p` shares no atom with a binder, nor with a variable of that formula that does: the region, device or user it ranges over is any in the scene, not the subject's — tie it in that formula through `rel_occupies`, `st_region_geometry_distance`, `dev_governs` or a relation to a binder; a negated `same` ties nothing, and a relation in another formula of the rule does not anchor it (the record's claims are already checked)
`NRS_484B_280_1a`: gate UNANCHORED_VARIABLE — sent to a node repair session; no attempt counted
`NRS_484B_270_7a`: gate UNANCHORED_VARIABLE — in the applicability, the quantified variable `v` shares no atom with a binder, nor with a variable of that formula that does: the region, device or user it ranges over is any in the scene, not the subject's — tie it in that formula through `rel_occupies`, `st_region_geometry_distance`, `dev_governs` or a relation to a binder; a negated `same` ties nothing, and a relation in another formula of the rule does not anchor it (the record's claims are already checked)
`NRS_484B_270_7a`: gate UNANCHORED_VARIABLE — sent to a node repair session; no attempt counted
`NRS_484B_280_1c`: gate OK — 11 witnesses, 18 names, composes nothing
`NRS_484B_270_3_o2`: gate OK — 16 witnesses, 19 names, composes nothing
`NRS_484B_270_5a`: gate UNANCHORED_VARIABLE — in the applicability, the quantified variable `u` shares no atom with a binder, nor with a variable of that formula that does: the region, device or user it ranges over is any in the scene, not the subject's — tie it in that formula through `rel_occupies`, `st_region_geometry_distance`, `dev_governs` or a relation to a binder; a negated `same` ties nothing, and a relation in another formula of the rule does not anchor it (the record's claims are already checked)
`NRS_484B_270_5a`: gate UNANCHORED_VARIABLE — sent to a node repair session; no attempt counted
`NRS_484B_267_1b_o1`: gate OK — 10 witnesses, 23 names, composes nothing
`NRS_484B_290_o3`: gate OK — 6 witnesses, 10 names, composes nothing
`NRS_484B_350_1b`: gate OK — 11 witnesses, 11 names, composes nothing
`NRS_484B_307_12a`: gate OK — 7 witnesses, 11 names, composes nothing
`NRS_484B_307_12b`: gate OK — 10 witnesses, 12 names, composes nothing
`NRS_484B_307_5a_o2`: gate OK — 9 witnesses, 14 names, composes nothing; reported, not judged: 3 witness(es) not decided with the run's library as the rule-set members
`NRS_484B_307_6a`: gate CHECK_FAIL — applicability.body.body.body.and[1].and[1].and[0].or[1]: inline body of accepted `drv.position.leaves_region`; claim and call that concept with these arguments and parameters instead of copying its formula: {'s': {'var': 's'}, 'r': {'var': 'c'}}, {}; obligation.body.body.body.implies[0].and[1].and[1].and[0].or[1]: inline body of accepted `drv.position.leaves_region`; claim and call that concept with these arguments and parameters instead of copying its formula: {'s': {'var': 's'}, 'r': {'var': 'c'}}, {}
`NRS_484B_307_6a`: gate CHECK_FAIL — sent to a node repair session; no attempt counted
`NRS_484B_307_3a`: gate OK — 11 witnesses, 14 names, composes nothing; reported, not judged: 5 witness(es) not decided with the run's library as the rule-set members
`NRS_484B_307_5a_o1`: gate OK — 8 witnesses, 11 names, composes nothing
`NRS_484B_307_7a_o1`: gate OK — 11 witnesses, 13 names, composes nothing
`NRS_484B_307_7a_o2`: gate OK — 11 witnesses, 14 names, composes nothing; reported, not judged: 4 witness(es) not decided with the run's library as the rule-set members
`NRS_484B_307_4a_o2`: gate OK — 11 witnesses, 14 names, composes nothing; reported, not judged: 5 witness(es) not decided with the run's library as the rule-set members
`NRS_484B_307_2a`: gate OK — 9 witnesses, 14 names, composes nothing; reported, not judged: 4 witness(es) not decided with the run's library as the rule-set members
`NRS_484B_363_3` proposed `p.u_turn_window` = 20.0 s: time within which a vehicle completes a turn to the opposite direction, in one continuous movement or in several with ha
`NRS_484B_360_1`: gate OK — 4 witnesses, 2 names, composes nothing
`NRS_484B_307_8d`: gate OK — 4 witnesses, 28 names, composes nothing
`NRS_484B_307_4a_o1`: gate OK — 10 witnesses, 11 names, composes nothing
`NRS_484B_600_1a`: gate OK — 17 witnesses, 16 names, composes nothing; narrowings declared by the coder: 1
`NRS_484B_363_1`: gate OK — 9 witnesses, 12 names, composes nothing
`NRS_484B_307_9a_o2`: gate OK — 9 witnesses, 14 names, composes nothing; reported, not judged: 3 witness(es) not decided with the run's library as the rule-set members
`NRS_484B_307_8e`: gate OK — 6 witnesses, 11 names, composes nothing
`NRS_484B_307_7a_o3`: gate OK — 9 witnesses, 12 names, composes nothing; reported, not judged: 3 witness(es) not decided with the run's library as the rule-set members
`NRS_484B_363_2`: gate OK — 15 witnesses, 12 names, composes nothing
`NRS_484B_330_1`: gate OK — 15 witnesses, 15 names, composes nothing
`NRS_484B_363_4`: gate OK — 8 witnesses, 12 names, composes nothing
`NRS_484B_407` proposed `p.crest_vicinity_reach` = 150.0 m: ground distance from a crest within which a vehicle is on the approach to or near it, the crest limiting the view along 
`NRS_484B_400_1_o1`: gate OK — 6 witnesses, 9 names, composes nothing
`NRS_484B_400_1_o2`: gate OK — 6 witnesses, 10 names, composes nothing
`NRS_484B_310_1`: gate OK — 9 witnesses, 16 names, composes nothing
`NRS_484B_440_1_o1` proposed `p.offroad_refuge_reach` = 3.5 m: ground distance from the body of a vehicle halted on the roadway within which a shoulder of the same highway lies at han
`NRS_484B_440_1_o1` proposed `p.disabled_vehicle_removal_time` = 3600.0 s: time within which a disabled vehicle left on the traveled way is removed by its driver or a summoned tow: the typical cl
`NRS_484B_363_3`: gate UNANCHORED_VARIABLE — in the applicability, the quantified variable `c` shares no atom with a binder, nor with a variable of that formula that does: the region, device or user it ranges over is any in the scene, not the subject's — tie it in that formula through `rel_occupies`, `st_region_geometry_distance`, `dev_governs` or a relation to a binder; a negated `same` ties nothing, and a relation in another formula of the rule does not anchor it (the record's claims are already checked)
`NRS_484B_363_3`: gate UNANCHORED_VARIABLE — sent to a node repair session; no attempt counted
`NRS_484B_440_1_o2` proposed `p.free_passage_width` = 3.0 m: clear width beside a standing vehicle that a passing vehicle needs to pass it freely: a design passenger vehicle's width
`NRS_484B_400_2a`: gate OK — 8 witnesses, 11 names, composes nothing; narrowings declared by the coder: 1
`NRS_484B_450_1c`: gate OK — 14 witnesses, 22 names, composes nothing; reported, not judged: 3 witness(es) not decided with the run's library as the rule-set members
`NRS_484B_400_2b`: gate OK — 10 witnesses, 12 names, composes nothing
`NRS_484B_450_1a`: gate OK — 15 witnesses, 23 names, composes nothing; reported, not judged: 4 witness(es) not decided with the run's library as the rule-set members
`NRS_484B_450_1b`: gate OK — 21 witnesses, 26 names, composes nothing; reported, not judged: 7 witness(es) not decided with the run's library as the rule-set members
`NRS_484B_403_2`: gate OK — 12 witnesses, 13 names, composes nothing
`NRS_484B_410_o1`: gate OK — 16 witnesses, 14 names, composes nothing
`NRS_484B_410_o2`: gate OK — 7 witnesses, 15 names, composes nothing
`NRS_484B_307_8a_o1`: gate OK — 12 witnesses, 16 names, composes nothing
`NRS_484B_403_3`: gate OK — 10 witnesses, 10 names, composes nothing
`NRS_484B_407`: gate UNCLAIMED_ATOM — st_roadway
`NRS_484B_407`: gate UNCLAIMED_ATOM — sent to a node repair session; no attempt counted
`NRS_484B_440_1_o3`: gate OK — 16 witnesses, 27 names, composes nothing
`NRS_484B_440_1_o1`: gate OK — 18 witnesses, 29 names, composes nothing
`NRS_484B_450_1f`: gate OK — 14 witnesses, 24 names, composes nothing; reported, not judged: 3 witness(es) not decided with the run's library as the rule-set members
`NRS_484B_450_1e`: gate OK — 14 witnesses, 23 names, composes nothing; reported, not judged: 3 witness(es) not decided with the run's library as the rule-set members
`NRS_484B_460` proposed `p.stall_axis_heading_tolerance` = 0.98 ratio: cosine of the largest angle between a parked vehicle's heading and its stall's long axis still counted as standing at th
`NRS_484B_460` proposed `p.parking_angle_tolerance` = 5.0 deg: largest difference between the angle a sign's legend states and a stall's marked angle still counted as the same angle o
`NRS_484B_450_1i`: gate OK — 16 witnesses, 25 names, composes nothing; reported, not judged: 3 witness(es) not decided with the run's library as the rule-set members
`NRS_484B_307_9b`: gate OK — 14 witnesses, 24 names, composes nothing
`NRS_484B_450_1j`: gate OK — 16 witnesses, 28 names, composes nothing; reported, not judged: 4 witness(es) not decided with the run's library as the rule-set members
`NRS_484B_450_1g`: gate OK — 17 witnesses, 28 names, composes nothing; reported, not judged: 4 witness(es) not decided with the run's library as the rule-set members
`NRS_484B_440_1_o2`: gate OK — 27 witnesses, 32 names, composes nothing
`NRS_484B_450_1m`: gate OK — 20 witnesses, 23 names, composes nothing; reported, not judged: 9 witness(es) not decided with the run's library as the rule-set members
`NRS_484B_473_2`: gate OK — 7 witnesses, 8 names, composes nothing; reported, not judged: 3 witness(es) not decided with the run's library as the rule-set members
`NRS_484B_450_1k`: gate OK — 18 witnesses, 29 names, composes nothing; reported, not judged: 5 witness(es) not decided with the run's library as the rule-set members
`NRS_484B_450_1d`: gate OK — 20 witnesses, 32 names, composes nothing; reported, not judged: 5 witness(es) not decided with the run's library as the rule-set members
`NRS_484B_450_1l`: gate OK — 15 witnesses, 27 names, composes nothing; reported, not judged: 4 witness(es) not decided with the run's library as the rule-set members
`NRS_484B_507_1` proposed `p.loading_zone_approach_reach` = 12.0 m: largest gap between the bodies of a vehicle halted in a curb loading zone and a vehicle behind it, with the halted vehic
`NRS_484B_450_1h`: gate OK — 27 witnesses, 27 names, composes nothing; reported, not judged: 13 witness(es) not decided with the run's library as the rule-set members
`NRS_484B_510` proposed `p.passenger_loading_stop_time` = 180.0 s: longest halt of a vehicle at the curb for loading or unloading passengers still counted as temporary: a few passengers b
`NRS_484B_450_1n`: gate OK — 17 witnesses, 27 names, composes nothing; reported, not judged: 4 witness(es) not decided with the run's library as the rule-set members
`NRS_484B_490`: gate OK — 13 witnesses, 18 names, composes nothing
`NRS_484B_477_1a`: gate OK — 16 witnesses, 25 names, composes nothing
`NRS_484B_533` proposed `p.grade_resolution` = 0.01 ratio: grade resolution of map elevation data: a longitudinal slope whose magnitude is at or below it reads as level
`NRS_484B_533` proposed `p.steer_angle_resolution` = 2.0 deg: steering resolution: a front-wheel angle whose magnitude is at or below it reads as wheels straight ahead
`NRS_484B_450_1o`: gate OK — 20 witnesses, 28 names, composes nothing; reported, not judged: 7 witness(es) not decided with the run's library as the rule-set members
`NRS_484B_457_1`: gate OK — 17 witnesses, 35 names, composes nothing
`NRS_484B_493`: gate OK — 11 witnesses, 19 names, composes nothing
`NRS_484B_560_3_o1` proposed `p.crossing_queue_reach` = 30.0 m: ground distance from a railroad crossing within which a vehicle on the approach is at the crossing: the stopping zone in
`NRS_484B_560_3_o1` proposed `p.adjacent_line_lateral_gap` = 3.0 m: largest gap between the bodies of two vehicles side by side at which they travel or stand in two adjacent lines of traff
`NRS_484B_460`: gate OK — 17 witnesses, 34 names, composes nothing
`NRS_484B_477_1b`: gate WITNESS_FAIL — permit: expected compliant, got not_applicable
`NRS_484B_477_1b`: gate WITNESS_FAIL — sent to a node repair session; no attempt counted
`NRS_484B_560_7a` proposed `p.throttle_resolution` = 0.05 ratio: accelerator input resolution: an input at or below it reads as no input
`NRS_484B_477_2`: gate OK — 16 witnesses, 26 names, composes nothing
`NRS_484B_500`: gate OK — 16 witnesses, 24 names, composes nothing
`NRS_484B_560_3_o1`: gate UNUSED_CLAIM — drv_interaction_abreast; kin_heading; rel_bearing; st_highway
`NRS_484B_560_3_o1`: gate UNUSED_CLAIM — sent to a node repair session; no attempt counted
`NRS_484B_560_3_o2`: gate DECLARATION_MISMATCH — rule-set operators [] ≠ the node's ['#requiredBy:halt']
`NRS_484B_560_3_o2`: gate DECLARATION_MISMATCH — sent to a node repair session; no attempt counted
`NRS_484B_510`: gate WITNESS_FAIL — permit: expected compliant, got unknown for [aggregate_unresolved:DEF-NRS-484A-160::passenger_vehicle]; case 0 (`passenger_loading_stop`, span t6): no witness exercises its `positive` control
`NRS_484B_510`: gate WITNESS_FAIL — sent to a node repair session; no attempt counted
`NRS_484B_533`: gate WITNESS_FAIL — purpose_standing_or_parking_move: expected not_applicable, got compliant
`NRS_484B_533`: gate WITNESS_FAIL — sent to a node repair session; no attempt counted
`NRS_484B_503`: gate OK — 16 witnesses, 29 names, composes nothing
`NRS_484B_600_1e`: gate OK — 4 witnesses, 3 names, composes nothing
`NRS_484B_497`: gate OK — 15 witnesses, 21 names, composes nothing
`NRS_484B_587_1`: gate UNANCHORED_VARIABLE — in the applicability, the quantified variable `r` shares no atom with a binder, nor with a variable of that formula that does: the region, device or user it ranges over is any in the scene, not the subject's — tie it in that formula through `rel_occupies`, `st_region_geometry_distance`, `dev_governs` or a relation to a binder; a negated `same` ties nothing, and a relation in another formula of the rule does not anchor it (the record's claims are already checked); in the applicability, the quantified variable `d` shares no atom with a binder, nor with a variable of that formula that does: the region, device or user it ranges over is any in the scene, not the subject's — tie it in that formula through `rel_occupies`, `st_region_geometry_distance`, `dev_governs` or a relation to a binder; a negated `same` ties nothing, and a relation in another formula of the rule does not anchor it (the record's claims are already checked)
`NRS_484B_587_1`: gate UNANCHORED_VARIABLE — sent to a node repair session; no attempt counted
`NRS_484B_557_o2`: gate OK — 8 witnesses, 14 names, composes nothing
`NRS_484B_600_1c`: gate OK — 8 witnesses, 11 names, composes nothing
`NRS_484B_777_1_o1` proposed `p.commensurate_speed_margin` = 2.2 m/s: largest amount by which a rider's speed may fall short of the speed of nearby traffic travelling its way and still be co
`NRS_484B_777_1_o1` proposed `p.nearby_traffic_reach` = 30.0 m: largest gap between the bodies of a rider and another road user travelling its way at which that road user is nearby tra
`NRS_484B_777_1_o1` proposed `p.right_side_access_reach` = 15.0 m: distance ahead of a rider along its heading within which an object or a road user lying to its right impedes its access 
`NRS_484B_777_1_o1` proposed `p.shared_lane_width` = 4.3 m: width of a lane below which a bicycle and a vehicle cannot travel side by side within it: a bicycle's operating width pl
`NRS_484B_513`: gate OK — 13 witnesses, 25 names, composes nothing; reported, not judged: 1 witness(es) not decided with the run's library as the rule-set members
`NRS_484B_517`: gate WITNESS_FAIL — permit: expected compliant, got unknown for [aggregate_unresolved:DEF-NRS-484A-160::passenger_vehicle]; case 0 (`passenger_loading_stop`, span v10): no witness exercises its `positive` control
`NRS_484B_517`: gate WITNESS_FAIL — sent to a node repair session; no attempt counted
`NRS_484B_507_1`: gate OK — 18 witnesses, 29 names, composes nothing
`NRS_484B_557_o1`: gate OK — 5 witnesses, 12 names, composes nothing
`NRS_484B_620_2`: gate OK — 10 witnesses, 13 names, composes nothing; narrowings declared by the coder: 1
`NRS_484B_560_7a`: gate OK — 13 witnesses, 21 names, composes nothing
`NRS_484B_785_1a`: gate OK — 9 witnesses, 11 names, composes nothing
`NRS_484B_587_2a`: gate OK — 15 witnesses, 18 names, composes nothing
`NRS_484B_769`: gate OK — 6 witnesses, 5 names, composes nothing
`NRS_486_341` proposed `p.lane_intrusion_tolerance` = 0.3 m: lateral reach of a vehicle's body into a lane beside it still counted as staying out of that lane: the width of a lane-l
`NRS_484B_587_2b`: gate OK — 12 witnesses, 18 names, composes nothing
`NRS_484B_633_2`: gate OK — 10 witnesses, 14 names, composes nothing; narrowings declared by the coder: 1
`NRS_486_351_2` proposed `p.in_lane_abreast_lateral_gap` = 3.7 m: largest lateral gap between the bodies of two road users side by side within one traffic lane: the width of a standard t
`NRS_484D_165_4`: gate OK — 5 witnesses, 4 names, composes nothing
`NRS_484D_165_3`: gate VACUOUS — applicability leaf 7: atom dev_regulatory_sign_code [TrafficSpec.Arg.var "d", TrafficSpec.Arg.lit "lamps_on"]; applicability leaf 8: derived prim_conditions_hold [TrafficSpec.Arg.var "d", TrafficSpec.Arg.var "s"]; applicability leaf 9: atom dev_governs [TrafficSpec.Arg.var "d", TrafficSpec.Arg.var "g"]; applicability leaf 10: atom rel_occupies [TrafficSpec.Arg.var "s", TrafficSpec.Arg.var "g"]
`NRS_484D_165_3`: gate VACUOUS — sent to a node repair session; no attempt counted
`NRS_484B_653_1a`: gate OK — 9 witnesses, 13 names, composes nothing
`NRS_484B_777_3`: gate OK — 11 witnesses, 6 names, composes nothing
`NRS_486_341`: gate OK — 6 witnesses, 7 names, composes nothing
`NRS_484D_400_5`: gate OK — 6 witnesses, 3 names, composes nothing
`NRS_484D_215_1_o2`: gate BARE_LITERAL — formula literals [('762/5', 'metre'), ('1524/5', 'metre')] ≠ the node's declared literals [('762/5', 'metre')]; a figure the law states is declared on its span, any other magnitude belongs in the reading
`NRS_484D_215_1_o2`: gate BARE_LITERAL — sent to a node repair session; no attempt counted
`NRS_484D_215_1_o1`: not coded, composes or calls `NRS_484D_215_1_o2` (unpublished), not usable for building; kept for the next iteration, no attempt counted
`NRS_484B_627_2`: gate OK — 15 witnesses, 24 names, composes nothing; reported, not judged: 3 witness(es) not decided with the run's library as the rule-set members
`NRS_484B_913`: gate OK — 9 witnesses, 7 names, composes nothing
`NRS_486_351_2`: gate OK — 12 witnesses, 7 names, composes nothing
`NRS_486_351_1`: gate OK — 10 witnesses, 7 names, composes nothing
`NRS_484B_777_1_o1`: gate OK — 18 witnesses, 21 names, composes nothing; narrowings declared by the coder: 1
`NRS_484B_777_1_o2`: gate OK — 17 witnesses, 23 names, composes nothing
`NRS_484B_603_1`: gate OK — 22 witnesses, 25 names, composes nothing; narrowings declared by the coder: 2
`NRS_484B_307_8c`: gate OK — 15 witnesses, 31 names, composes nothing
`LVMC_11_52_180_C`: gate GATE_TIMEOUT — TIMEOUT: lake env lean --run /scratch/fsw/portfolios/av/projects/av_alpamayo_reasoning/users/wcong/WorldModelSpec/.worktrees/full221-v4/WorldModelSpec/pipeline/traffic-spec-agent/results/full221-1206-2226/iter-001/code/LVMC_11_52_180_C/gate_harness.lean adequacy exceeded 1175s; the witness phase took 625 s of the 1800 s deadline; the adequacy phase had the 1175 s left; the evaluation was stopped in the adequacy check; 9 witness(es) passed and 0 did not; the 9 that finished took 322.8 s in all, the slowest `purpose_standing_or_parking_halt` 107.5 s
`LVMC_11_52_180_C`: gate GATE_TIMEOUT on the evaluation's cost — next iteration its saved candidate is gated again (coded again if its context changed) at the same deadline, no attempt counted; evidence in /scratch/fsw/portfolios/av/projects/av_alpamayo_reasoning/users/wcong/WorldModelSpec/.worktrees/full221-v4/WorldModelSpec/pipeline/traffic-spec-agent/results/full221-1206-2226/iter-001/code/LVMC_11_52_180_C (the candidate under final/, gate_harness.lean, reading.json, build.log, gate_harness.out, toolchain.jsonl)
dependency context changed and rechecked: `drv.position.enters_region`
dependency context changed and rechecked: `drv.position.leaves_region`
dependency context changed and rechecked: `drv.motion.at_rest`
dependency context changed and rechecked: `drv.motion.moves_along_carrier`
dependency context changed and rechecked: `drv.motion.moves_across_carrier`
dependency context changed and rechecked: `drv.interaction.passes_alongside`
dependency context changed and rechecked: `drv.motion.moves_against_carrier`
dependency context changed and rechecked: `drv.motion.reversing`
dependency context changed and rechecked: `drv.interaction.wholly_behind`
dependency context changed and rechecked: `drv.interaction.abreast`
dependency context changed and rechecked: `drv.interaction.in_path_ahead`
dependency context changed and rechecked: `drv.motion.circulates_clockwise_about`
dependency context changed and rechecked: `drv.motion.standing`
dependency context changed and rechecked: `drv.position.lateral_intrusion`
dependency context changed and rechecked: `drv.interaction.passes_oncoming`
dependency context changed and rechecked: `drv.road.yield_controlled_carrier`
dependency context changed and rechecked: `drv.interaction.passes_from_behind`
dependency context changed and rechecked: `drv.motion.turns_to_opposite_direction`
dependency context changed and rechecked: `drv.lane.enters_neighbour_lane`
dependency context changed and rechecked: `drv.motion.heading_change_since_entry`
dependency context changed and rechecked: `drv.motion.heading_change_since_entry_into_kind`
dependency context changed and rechecked: `drv.position.halted_short_of_entrance_mark`
`LVMC-11-38-120-B` span r2 borrows from `DEF-LVMC-11-38-120-A` the words “at least one lighted headlamp capable of showing a white light visible at least three hundred feet in the direction in which the same are proceeding, and one tail lamp mounted on the rear which, when lighted, shall emit a red light plainly visible from at least five hundred feet to the rear”
`LVMC-11-60-030-A5` span s7 borrows from `DEF-LVMC-11-60-010` the words “he may designate the length of time that a bus may stand or park at each”
`LVMC-11-60-080` span u6 borrows from `DEF-LVMC-11-60-050` the words “at stands designated therefor, as herein provided, and marked by appropriate signs and curb painting by the Traffic Engineer”
`NRS-484B-267-1a` span p4 borrows from `DEF-NRS-484A-480-3` the words “at least one flashing red warning lamp visible from the front”
`NRS-484B-267-1b` span p4 borrows from `DEF-NRS-484A-480-3` the words “at least one flashing red warning lamp visible from the front”
`NRS-484B-267-2b` span t6 borrows from `DEF-NRS-484A-480-3` the words “at least one flashing red warning lamp visible from the front”
`NRS-484B-267-2c` span t6 borrows from `DEF-NRS-484A-480-3` the words “at least one flashing red warning lamp visible from the front”
`NRS-484B-267-1b` span p4 borrows from `DEF-NRS-484A-480-3` the words “at least one flashing red warning lamp visible from the front”
`NRS-484B-400-1` span ref borrows from `NRS-484B-223-4a` the words “a single right lane to be used only for turning”
`NRS-484B-400-1` span ref borrows from `NRS-484B-223-4b` the words “a single right lane to be used only for turning”
`NRS-484B-400-1` span ref borrows from `NRS-484B-223-4a` the words “a single right lane to be used only for turning”
`NRS-484B-400-1` span ref borrows from `NRS-484B-223-4b` the words “a single right lane to be used only for turning”
`NRS-484B-785-1a` span p3 borrows from `DEF-LVMC-11-40-185-A` the words “Unless otherwise designated or posted, an electric bicycle or an electric scooter may be operated on a public roadway or sidewalk, or a lane, path, or route designated for bicycle, electric bicycle, or electric scooter use.”
`NRS-484B-587-2a` span s10 borrows from `NRS-484B-210-1` the words “(a) An authorized emergency vehicle described in NRS 484A.480; (b) A vehicle which has been issued a permit to operate as an authorized emergency vehicle pursuant to NRS 484A.490; (c) A traffic incident management vehicle; (d) A tow car; (e) A coroner vehicle; or (f) A public transit motor bus,”
`NRS-484B-769` span b4 borrows from `DEF-NRS-484B-420` the words “All signals given by hand and arm shall be given by hand and arm extended beyond the left side of the vehicle in the following manner, and shall indicate the turns that follow: 1. Left turn: Hand and arm extended horizontally. 2. Right turn: Hand and arm extended upward. 3. Stop or decrease speed: Hand and arm extended downward.”
`NRS-484B-587-2b` span s10 borrows from `NRS-484B-210-1` the words “(a) An authorized emergency vehicle described in NRS 484A.480; (b) A vehicle which has been issued a permit to operate as an authorized emergency vehicle pursuant to NRS 484A.490; (c) A traffic incident management vehicle; (d) A tow car; (e) A coroner vehicle; or (f) A public transit motor bus,”
`LVMC-11-16-020`: ['LVMC_11_16_020'] carry gap(s) ['G17', 'G18', 'G19'], filed; not coded, law blocked
`LVMC-11-16-090-A`: ['LVMC_11_16_090_A_o2'] carry gap(s) ['G20'], filed; not coded, law blocked
`LVMC-11-22-120-B`: ['LVMC_11_22_120_B'] carry gap(s) ['G21', 'G22'], filed; not coded, law blocked
`LVMC-11-28-060`: ['LVMC_11_28_060_o1'] carry gap(s) ['G23', 'G24', 'G25', 'G26'], filed; not coded, law blocked
`LVMC-11-30-130`: ['LVMC_11_30_130_o3'] carry gap(s) ['G27'], filed; not coded, law blocked
`LVMC-11-40-080`: ['LVMC_11_40_080_o1', 'LVMC_11_40_080_o2'] carry gap(s) ['G28'], filed; not coded, law blocked
`LVMC-11-52-110`: ['LVMC_11_52_110'] carry gap(s) ['G29'], filed; not coded, law blocked
`LVMC-11-52-130-A13`: ['LVMC_11_52_130_A13'] carry gap(s) ['G30'], filed; not coded, law blocked
`LVMC-11-60-030-A1`: ['LVMC_11_60_030_A1'] carry gap(s) ['G31'], filed; not coded, law blocked
`LVMC-11-60-030-A2`: ['LVMC_11_60_030_A2'] carry gap(s) ['G32'], filed; not coded, law blocked
`LVMC-11-60-030-A4`: ['LVMC_11_60_030_A4'] carry gap(s) ['G33'], filed; not coded, law blocked
`NRS-484B-267-2e`: ['NRS_484B_267_2e'] carry gap(s) ['G34'], filed; not coded, law blocked

## Laws by state

- blocked: 20
- planned: 244
- returned: 1

## Returned laws and why

- `NRS-484B-267-2f` (attempt 1): NRS_484B_267_2f_o2: composes `NRS_484B_607_1a`, which is neither accepted nor in this plan; NRS_484B_267_2f_o2: composes `NRS_484B_607_1b`, which is neither accepted nor in this plan; NRS_484B_267_2f_o2: composes `NRS_484B_607_1c`, which is neither accepted nor in this plan; NRS_484B_267_2f_o2: composes `NRS_484B_607_1d`, which is neither accepted nor in this plan

## Concepts by state

- accepted: 22
- returned: 3

## Returned concepts and why

- `drv.interaction.follows` (returned, attempt 1; used by LVMC_11_12_080_A, LVMC_11_12_080_B, NRS_484B_127_1, NRS_484B_127_2, NRS_484B_127_3, NRS_484B_208_1, NRS_484B_413_3, NRS_484B_627_1a, NRS_484B_627_1b): review: divergence 1 (fails_wrongly) at t=0 ms: Tracks a and b share a straight lane, with b ahead and their headings aligned. A third user c is outside that lane, but shares a different, diagonally directed … — contract: holds, body: fails; contract: "b is ahead of a in the same lane along the lane direction (rel.ahead_behind_in_lane), their headings are aligned …" — upheld: In the executed scene track 3 at [10, 10] occupies only structures 2 and 3, not structure 1, the lane that tracks 1 and 2 share. The contract excludes only a road user ahead of a and behind b "in that lane", so it holds. The body's quantifier accepts ahead relations in any lane, and that changes what the contract denotes, so it fails wrongly. — "no third road user of the scene, of whatever class, is ahead of a and behind b in that lane"
- `drv.road.priority_way_at` (returned, attempt 1; used by LVMC_11_12_070_A_o1, LVMC_11_12_070_A_o2, LVMC_11_12_070_B, LVMC_11_16_040, NRS_484B_257_1_o1, NRS_484B_257_1_o2, NRS_484B_257_2_o1, NRS_484B_257_2_o2): review: divergence 1 (holds_wrongly) at t=0 ms: The intersection lies on h, but h has no incoming approach at this intersection. The only incoming travel region belongs to another way and is stop-controlled … — contract: fails, body: holds; contract: "Not denoted: a designation of the way recorded anywhere but in its devices, an intersection where every approach or none …" — upheld: In the executed scene the only travel region entering intersection 1 is lane 4 (on way 3), which stop sign 5 governs. Every approach to x is therefore yield-controlled, and h has no uncontrolled approach. The contract expressly excludes such an intersection, so it fails there, while the body holds only because its universal condition over h's approaches is vacuously true. — "Not denoted: a designation of the way recorded anywhere but in its devices, an intersection where every approach or none is yield-controlled, or the alternating priority a steady signal gives."
- `drv.control.stop_go_signal_operating` (returned, attempt 1; used by LVMC_11_30_020_o1, LVMC_11_30_020_o2, LVMC_11_30_070_A, NRS_484B_257_1_o1, NRS_484B_257_1_o2, NRS_484B_257_2_o1, NRS_484B_257_2_o2, NRS_484B_283_1a, NRS_484B_287_1c): gate VACUOUS; drv.control.stop_go_signal_operating@w: obligation leaf 27: atom st_crosswalk [TrafficSpec.Arg.var "r"]; drv.control.stop_go_signal_operating@w: obligation leaf 28: atom st_stop_line [TrafficSpec.Arg.var "r"]; drv.control.stop_go_signal_operating@w: obligation leaf 31: atom st_entrance_of [TrafficSpec.Arg.var "r", TrafficSpec.Arg.var "c#0"]; drv.control.stop_go_signal_operating@w: obligation leaf 33: atom dev_pedestrian_signal_state [TrafficSpec.Arg.var "p#0", TrafficSpec.Arg.lit "walk"] (one of 3 literal variants of this atom; none exercised)

## Nodes held for a later iteration, and why (no attempt counted)

- `LVMC_11_12_070_A_o1` waits on `drv.road.priority_way_at`
- `LVMC_11_12_070_A_o2` waits on `drv.road.priority_way_at`
- `LVMC_11_12_070_B` waits on `LVMC_11_12_070_A_o2`, `drv.road.priority_way_at`
- `LVMC_11_12_080_A` waits on `drv.interaction.follows`
- `LVMC_11_12_080_B` waits on `drv.interaction.follows`
- `LVMC_11_16_040` waits on `drv.road.priority_way_at`
- `LVMC_11_30_020_o1` waits on `drv.control.stop_go_signal_operating`
- `LVMC_11_30_020_o2` waits on `drv.control.stop_go_signal_operating`
- `LVMC_11_30_070_A` waits on `drv.control.stop_go_signal_operating`
- `LVMC_11_52_040_A` held: composes or calls `LVMC_11_52_070` (unpublished), not usable for building
- `LVMC_11_52_040_B` held: composes or calls `LVMC_11_52_070` (unpublished), not usable for building
- `LVMC_11_52_130_A1` held: composes or calls `LVMC_11_52_130_A3` (unpublished), not usable for building
- `NRS_484B_127_1` waits on `drv.interaction.follows`
- `NRS_484B_127_2` waits on `drv.interaction.follows`
- `NRS_484B_127_3` waits on `drv.interaction.follows`
- `NRS_484B_208_1` waits on `drv.interaction.follows`
- `NRS_484B_217_2` held: composes or calls `NRS_484B_413_2` (unpublished), not usable for building
- `NRS_484B_253_o1` held: composes or calls `NRS_484B_413_2` (unpublished), not usable for building
- `NRS_484B_253_o2` held: composes or calls `NRS_484B_413_2` (unpublished), not usable for building
- `NRS_484B_257_1_o1` waits on `drv.control.stop_go_signal_operating`, `drv.road.priority_way_at`
- `NRS_484B_257_1_o2` waits on `drv.control.stop_go_signal_operating`, `drv.road.priority_way_at`
- `NRS_484B_250_1` held: composes or calls `NRS_484B_250_4_o1` (unpublished), `NRS_484B_250_4_o2` (unpublished), not usable for building
- `NRS_484B_250_2` held: composes or calls `NRS_484B_250_4_o1` (unpublished), `NRS_484B_250_4_o2` (unpublished), not usable for building
- `NRS_484B_257_2_o1` waits on `NRS_484B_257_1_o1`, `NRS_484B_257_1_o2`, `drv.control.stop_go_signal_operating`, `drv.road.priority_way_at`
- `NRS_484B_257_2_o2` waits on `drv.control.stop_go_signal_operating`, `drv.road.priority_way_at`
- `NRS_484B_267_2a` held: composes or calls `NRS_484B_600_1a` (unpublished), not usable for building
- `NRS_484B_267_1c` held: composes or calls `NRS_484B_267_1b_o1` (unpublished), not usable for building
- `NRS_484B_270_2b_o2` waits on `NRS_484B_217_2`
- `NRS_484B_270_3_o1` held: composes or calls `NRS_484B_297_6_o1` (unpublished), `NRS_484B_297_6_o2` (unpublished), not usable for building
- `NRS_484B_270_4` waits on `NRS_484B_270_3_o1`
- `NRS_484B_287_1a` held: composes or calls `NRS_484B_290_o1` (unpublished), `NRS_484B_290_o2` (unpublished), `NRS_484B_290_o3` (unpublished), not usable for building
- `NRS_484B_287_1b` held: composes or calls `NRS_484B_290_o1` (unpublished), `NRS_484B_290_o2` (unpublished), `NRS_484B_290_o3` (unpublished), not usable for building
- `NRS_484B_287_1c` waits on `drv.control.stop_go_signal_operating`
- `NRS_484B_287_1d` held: composes or calls `NRS_484B_290_o1` (unpublished), `NRS_484B_290_o2` (unpublished), `NRS_484B_290_o3` (unpublished), not usable for building
- `NRS_484B_287_1e` held: composes or calls `NRS_484B_290_o1` (unpublished), `NRS_484B_290_o2` (unpublished), `NRS_484B_290_o3` (unpublished), not usable for building
- `NRS_484B_283_1a` waits on `NRS_484B_287_1a`, `NRS_484B_287_1b`, `NRS_484B_287_1c`, `NRS_484B_287_1d`, `NRS_484B_287_1e`, `drv.control.stop_go_signal_operating`
- `NRS_484B_283_1b` waits on `NRS_484B_287_1a`, `NRS_484B_287_1b`, `NRS_484B_287_1c`, `NRS_484B_287_1d`, `NRS_484B_287_1e`
- `NRS_484B_283_1c` waits on `NRS_484B_287_1a`, `NRS_484B_287_1b`, `NRS_484B_287_1c`, `NRS_484B_287_1d`, `NRS_484B_287_1e`
- `NRS_484B_283_1d1` waits on `NRS_484B_287_1a`, `NRS_484B_287_1b`, `NRS_484B_287_1c`, `NRS_484B_287_1d`, `NRS_484B_287_1e`
- `NRS_484B_283_1d2` waits on `NRS_484B_287_1a`, `NRS_484B_287_1b`, `NRS_484B_287_1c`, `NRS_484B_287_1d`, `NRS_484B_287_1e`
- `NRS_484B_283_1d3_o1` waits on `NRS_484B_287_1a`, `NRS_484B_287_1b`, `NRS_484B_287_1c`, `NRS_484B_287_1d`, `NRS_484B_287_1e`
- `NRS_484B_283_1d3_o2` waits on `NRS_484B_287_1a`, `NRS_484B_287_1b`, `NRS_484B_287_1c`, `NRS_484B_287_1d`, `NRS_484B_287_1e`
- `NRS_484B_283_1d4_o1` waits on `NRS_484B_287_1a`, `NRS_484B_287_1b`, `NRS_484B_287_1c`, `NRS_484B_287_1d`, `NRS_484B_287_1e`
- `NRS_484B_283_1d4_o2` waits on `NRS_484B_287_1a`, `NRS_484B_287_1b`, `NRS_484B_287_1c`, `NRS_484B_287_1d`, `NRS_484B_287_1e`
- `NRS_484B_297_1` held: composes or calls `NRS_484B_297_6_o1` (unpublished), `NRS_484B_297_6_o2` (unpublished), not usable for building
- `NRS_484B_297_2` held: composes or calls `NRS_484B_297_6_o1` (unpublished), `NRS_484B_297_6_o2` (unpublished), not usable for building
- `NRS_484B_307_2b` waits on `NRS_484B_283_1d1`, `NRS_484B_283_1d2`, `NRS_484B_283_1d3_o1`, `NRS_484B_283_1d3_o2`, `NRS_484B_283_1d4_o1`, `NRS_484B_283_1d4_o2`
- `NRS_484B_307_4b` waits on `NRS_484B_283_1d1`, `NRS_484B_283_1d2`, `NRS_484B_283_1d3_o1`, `NRS_484B_283_1d3_o2`, `NRS_484B_283_1d4_o1`, `NRS_484B_283_1d4_o2`
- `NRS_484B_307_8a_o2` held: composes or calls `NRS_484B_307_8c` (unpublished), `NRS_484B_307_8d` (unpublished), not usable for building
- `NRS_484B_307_8b` waits on `NRS_484B_283_1d1`, `NRS_484B_283_1d2`, `NRS_484B_283_1d3_o1`, `NRS_484B_283_1d3_o2`, `NRS_484B_283_1d4_o1`, `NRS_484B_283_1d4_o2`
- `NRS_484B_307_9a_o1` held: composes or calls `NRS_484B_307_9b` (unpublished), not usable for building
- `NRS_484B_307_9c` waits on `NRS_484B_283_1d1`, `NRS_484B_283_1d2`, `NRS_484B_283_1d3_o1`, `NRS_484B_283_1d3_o2`, `NRS_484B_283_1d4_o1`, `NRS_484B_283_1d4_o2`
- `NRS_484B_300_1` waits on `NRS_484B_307_2b`, `NRS_484B_307_4b`, `NRS_484B_307_6a`, `NRS_484B_307_8a_o2`, `NRS_484B_307_8b`, `NRS_484B_307_9a_o1`, `NRS_484B_307_9c`
- `NRS_484B_413_3` waits on `drv.interaction.follows`
- `NRS_484B_560_7b` waits on `NRS_484B_300_1`
- `NRS_484B_627_1a` waits on `drv.interaction.follows`
- `NRS_484B_627_1b` waits on `drv.interaction.follows`
- `NRS_484D_100_1` waits on `NRS_484D_165_3`
- `NRS_484D_215_1_o1` waits on `NRS_484D_215_1_o2`
- `LVMC_11_52_180_C` held: its gate's evaluation ended on its cost; its saved candidate is gated again

## Readings the coding sessions narrowed (span, and what the formulas state more narrowly than its words)

- `LVMC_11_40_130` s3: the place's sight distance is read at every roadway the bicycle occupies (the stopping distance bounded by each); where it occupies no roadway no place's sight distance is read, the visibility and bend bounds still are
- `NRS_484B_213_2a` a5: the sight distance at the subject's place is read as the sight distance recorded for some lane the subject's footprint overlaps
- `NRS_484B_213_2c` c3: the sight distance at the subject's place is read as the sight distance recorded on a lane the subject's footprint overlaps (st.sight_distance is a region's; the record names no region kind), any such lane with a short sight distance sufficing
- `NRS_484B_213_1` d5: the sight distance at the subject's place is read as the sight distance of every lane the subject's footprint overlaps at the judged observation; each must reach the subject's speed times the passing sight time
- `NRS_484B_600_1a` r3: st.sight_distance is a region's attribute and the record names no region for it: it is read at every highway region s occupies (the applicability's highway selection), the stopping distance within each one's sight distance.
- `NRS_484B_400_2a` o1: The lane of ordinal 1 is written as the lane with no lane of its direction on its left (st_lane_adjacency c "left" c' false for every lane c'), which st.lane_adjacency's contract makes the leftmost lane (ordinal 1 is the leftmost lane; the left pair is false on the left of a lane of ordinal 1); the node declares no literal 1 to compare the ordinal measure with.
- `NRS_484B_620_2` f8: No atom relates a speed limit beacon to the sign it is mounted with; a beacon is taken to belong to the speed limit sign governing the same region, so the sign's limit is in effect unless a beacon governing that region is not flashing (no beacon: in effect).
- `NRS_484B_633_2` t5: The structure_maximum sign's limit is read as in effect at a travel region where every speed limit beacon governing that region is flashing, and in effect where no beacon governs it: no atom ties a beacon to one sign, so the beacon is the one governing the same region.
- `NRS_484B_777_1_o1` u9: "Abreast of or ahead of" a road user is read on rel.bearing's longitudinal component: the other road user's reference point is not behind the rider's (component at least zero).
- `NRS_484B_603_1` a12: 'st.sight_distance at its position' is read as the sight distance of every travel region the vehicle's footprint overlaps (lane, roadway, intersection): the distance must be within each of them.
- `NRS_484B_603_1` a12: 'each other highway the intersection lies on' is read as each highway the intersection lies on (st.on_way) that the vehicle's footprint does not overlap (rel.occupies): inside the intersection, where it overlaps every way meeting there, no sight along a way is read.

## Gaps filed this iteration

- G17 (atom) on `which is adjacent to the grounds of any school` — LVMC-11-16-020
- G18 (atom) on `that are not separated from the street or highway by a fence, gate or any other ` — LVMC-11-16-020
- G19 (atom) on `while such grounds are in use by children` — LVMC-11-16-020
- G20 (atom) on `shall aid or abet in any such` — LVMC-11-16-090-A
- G21 (atom) on `upon which shall be prohibited the use of the roadway by motor-driven cycles` — LVMC-11-22-120-B
- G22 (atom) on `bicycles or other nonmotorized traffic` — LVMC-11-22-120-B
- G23 (atom) on `shall be equipped with` — LVMC-11-28-060
- G24 (atom) on `any siren, whistle, or bell` — LVMC-11-28-060
- G25 (atom) on `It is permissible, but not required, that any commercial vehicle be equipped wit` — LVMC-11-28-060
- G26 (atom) on `may be equipped with a siren, whistle or bell capable of emitting sound audible ` — LVMC-11-28-060
- G27 (atom) on `or any confused or incapacitated person` — LVMC-11-30-130
- G28 (atom) on `except where such person dismounts from the bicycle, electric bicycle, or electr` — LVMC-11-40-080
- G29 (atom) on `locking the ignition, removing the key` — LVMC-11-52-110
- G30 (atom) on `located at the side of any roadway, highway, street or other public thoroughfare` — LVMC-11-52-130-A13
- G31 (atom) on `bus stand` — LVMC-11-60-030-A1
- G32 (atom) on `bus stand` — LVMC-11-60-030-A2
- G33 (atom) on `bus stand` — LVMC-11-60-030-A4
- G34 (atom) on `drive in a lane that is not adjacent to the lane in which` — NRS-484B-267-2e
