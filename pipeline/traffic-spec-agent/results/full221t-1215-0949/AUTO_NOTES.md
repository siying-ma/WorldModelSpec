# Feedback from iteration 1

selection asked in 4 batch(es) of at most 20 (definition, term) pairs, a definition never split
selection: 0 aggregate, 46 not an aggregate, 0 gap, of 46 defined term(s)
concept `drv.interaction.ahead_within_travel_time`: gate OK — 3 witnesses, 2 names, reads 2 atom(s)
`NRS_484B_267_2f_o2`: not coded, composes or calls `NRS_484B_607_1a` (unpublished), `NRS_484B_607_1b` (unpublished), `NRS_484B_607_1c` (unpublished), `NRS_484B_607_1d` (unpublished), not usable for building; kept for the next iteration, no attempt counted
`NRS_484B_607_1a` proposed `p.incident_approach_time` = 11 s: decision sight distance for an avoidance manoeuvre involving a speed, path or direction change: the time before reaching
`NRS_484B_607_1a` proposed `p.traffic_flow_speed_shortfall` = 2.2 m/s: amount by which a vehicle's speed falls below the median speed of the nearby traffic travelling its way at which it move
`NRS_484B_607_1a` proposed `p.traffic_flow_reach` = 60 m: largest gap between the bodies of a vehicle and another road user travelling its way at which that road user belongs to 
`NRS_484B_607_1b`: gate VACUOUS — applicability leaf 12: atom ru_official_vehicle [TrafficSpec.Arg.var "e"]; applicability leaf 13: atom ru_official_vehicle_kind [TrafficSpec.Arg.var "e", TrafficSpec.Arg.lit "utility"]
`NRS_484B_607_1b`: gate VACUOUS — sent to a node repair session; no attempt counted
`NRS_484B_607_1c`: gate VACUOUS — applicability leaf 12: atom ru_official_vehicle [TrafficSpec.Arg.var "e"]; applicability leaf 13: atom ru_official_vehicle_kind [TrafficSpec.Arg.var "e", TrafficSpec.Arg.lit "utility"]
`NRS_484B_607_1c`: gate VACUOUS — sent to a node repair session; no attempt counted
`NRS_484B_607_1a`: gate VACUOUS — applicability leaf 12: atom ru_official_vehicle [TrafficSpec.Arg.var "e"]; applicability leaf 13: atom ru_official_vehicle_kind [TrafficSpec.Arg.var "e", TrafficSpec.Arg.lit "utility"]; obligation leaf 12: atom ru_official_vehicle [TrafficSpec.Arg.var "e"] (one of 3 literal variants of this atom; none exercised); obligation leaf 13: atom ru_official_vehicle_kind [TrafficSpec.Arg.var "e", TrafficSpec.Arg.lit "utility"] (one of 3 literal variants of this atom; none exercised)
`NRS_484B_607_1a`: gate VACUOUS — sent to a node repair session; no attempt counted
`NRS_484B_267_2f_o1`: gate VACUOUS — applicability leaf 7: atom rel_visible [TrafficSpec.Arg.var "s", TrafficSpec.Arg.var "e"]; applicability leaf 8: atom sig_turn_indicator [TrafficSpec.Arg.var "e", TrafficSpec.Arg.lit "left"] (one of 2 literal variants of this atom; none exercised); applicability leaf 10: atom sig_hand_signal [TrafficSpec.Arg.var "e", TrafficSpec.Arg.lit "no_signal"]
`NRS_484B_267_2f_o1`: gate VACUOUS — sent to a node repair session; no attempt counted
`NRS_484B_607_1d`: gate OK — 16 witnesses, 26 names, composes nothing
dependency context changed and rechecked: `drv.interaction.ahead_within_travel_time`
`NRS-484B-607-1d` span s9 borrows from `DEF-NRS-484A-480-3` the words “at least one flashing red warning lamp visible from the front”

## Laws by state

- planned: 267

## Concepts by state

- accepted: 1

## Nodes held for a later iteration, and why (no attempt counted)

- `NRS_484B_267_2f_o2` waits on `NRS_484B_607_1a`, `NRS_484B_607_1b`, `NRS_484B_607_1c`
