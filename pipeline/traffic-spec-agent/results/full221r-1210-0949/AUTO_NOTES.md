# Feedback from iteration 2

`LVMC_11_52_130_A13`: the repair session withdrew it — the vocabulary lacks atom `A measured relation between a road user and a control device: the ground distance from the road user's body outline (its position, heading and extent) to the device's position (dev.position), in metres. It is unknown where either is not observed. It is the device counterpart of st_region_geometry_distance for structure regions. With it, 'within thirty feet of any official traffic control signal or device' reads as that distance being at most the literal thirty feet. The device is then tied to the subject by an atom that takes both, which the gate requires of a quantified device. Today the only measurement is a comparison over dev.position and the subject's kinematics, and the gate does not accept that as an anchor.` for span s9; gap G19 filed, law blocked
`NRS_484B_557_o2`: revised by a repair session; validated beside this iteration's plan, and coded again if it passes
`NRS_484B_560_3_o2`: revised by a repair session; validated beside this iteration's plan, and coded again if it passes
`NRS_484B_460`: revised by a repair session; validated beside this iteration's plan, and coded again if it passes
`LVMC_11_52_305_A`: revised by a repair session; validated beside this iteration's plan, and coded again if it passes
`NRS_484B_517`: revised by a repair session; validated beside this iteration's plan, and coded again if it passes
`NRS_484B_510`: revised by a repair session; validated beside this iteration's plan, and coded again if it passes
`NRS_484B_450_1g`: revised by a repair session; validated beside this iteration's plan, and coded again if it passes
`NRS_484B_507_1`: revised by a repair session; validated beside this iteration's plan, and coded again if it passes
`NRS_484B_257_2_o1`: not coded — `NRS_484B_257_2_o1` was planned on another version of `NRS_484B_257_1_o1`: the record of `NRS_484B_257_1_o1` it was planned on (version 9cd1695146bb) was revised; its record now is version d2f6586a29f2; plan the law again with the record as it is now; no attempt counted
`NRS_484B_307_8a_o2`: not coded, composes or calls `NRS_484B_307_8c` (unpublished), `NRS_484B_307_8d` (unpublished), not usable for building; kept for the next iteration, no attempt counted
`NRS_484B_300_1`: not coded, composes or calls `NRS_484B_307_8a_o2` (unpublished), `NRS_484B_307_8c` (unpublished), `NRS_484B_307_8d` (unpublished), `NRS_484B_307_9a_o1` (unpublished), not usable for building; kept for the next iteration, no attempt counted
`NRS_484B_267_1c`: gate WITNESS_FAIL — purpose device_instruction: the two witnesses differ in more than their devices; purpose device_instruction: the first witness holds no device
`NRS_484B_267_1c`: gate WITNESS_FAIL — sent to a node repair session; no attempt counted
`NRS_484B_557_o2`: gate OK — 7 witnesses, 17 names, composes nothing
`LVMC_11_12_070_B`: gate OK — 7 witnesses, 10 names, composes LVMC_11_12_070_A_o2
`LVMC_11_52_305_A`: gate OK — 14 witnesses, 16 names, composes nothing
`NRS_484B_517`: gate OK — 13 witnesses, 23 names, composes nothing
`NRS_484B_560_3_o2`: gate OK — 6 witnesses, 10 names, composes nothing; reported, not judged: 4 witness(es) not decided with the run's library as the rule-set members
`NRS_484B_510`: gate OK — 18 witnesses, 26 names, composes nothing
`NRS_484B_307_9a_o1`: gate OK — 11 witnesses, 12 names, composes NRS_484B_307_9b
`NRS_484B_460`: gate OK — 16 witnesses, 32 names, composes nothing
`NRS_484B_507_1`: gate OK — 18 witnesses, 22 names, composes nothing
`NRS_484B_250_1`: gate OK — 19 witnesses, 20 names, composes nothing; no_effect 1 of `NRS_484B_250_4_o1` checked on no_effect_1_target and no_effect_1_node; no_effect 2 of `NRS_484B_250_4_o2` checked on no_effect_2_target and no_effect_2_node
`NRS_484B_250_2`: gate OK — 22 witnesses, 22 names, composes nothing; no_effect 1 of `NRS_484B_250_4_o1` checked on no_effect_1_target and no_effect_1_node; no_effect 2 of `NRS_484B_250_4_o2` checked on no_effect_2_target and no_effect_2_node
`NRS_484B_450_1g`: gate OK — 23 witnesses, 30 names, composes nothing; reported, not judged: 1 witness(es) not decided with the run's library as the rule-set members
`NRS_484B_307_8c`: gate OK — 13 witnesses, 25 names, composes NRS_484B_307_8a_o1
`NRS_484B_307_8d`: gate OK — 17 witnesses, 24 names, composes NRS_484B_307_8a_o1
`LVMC-11-12-070-B` span b1 composes accepted `LVMC_11_12_070_A_o2` (as: compliance)
`NRS-484B-307-9a` span i2 composes accepted `NRS_484B_307_9b` (as: exception)
`NRS-484B-250-1` span s5 marks accepted `NRS_484B_250_4_o1` no_effect (disjoint)
`NRS-484B-250-1` span s5 marks accepted `NRS_484B_250_4_o2` no_effect (disjoint)
`NRS-484B-250-2` span s6 marks accepted `NRS_484B_250_4_o1` no_effect (disjoint)
`NRS-484B-250-2` span s6 marks accepted `NRS_484B_250_4_o2` no_effect (disjoint)
`NRS-484B-307-8c` span f2 composes accepted `NRS_484B_307_8a_o1` (as: compliance)
`NRS-484B-307-8d` span g2 composes accepted `NRS_484B_307_8a_o1` (as: compliance)

## Laws by state

- blocked: 3
- planned: 256
- returned: 1

## Returned laws and why

- `NRS-484B-257-2` (attempt 0): `NRS_484B_257_2_o1` was planned on another version of `NRS_484B_257_1_o1`: the record of `NRS_484B_257_1_o1` it was planned on (version 9cd1695146bb) was revised; its record now is version d2f6586a29f2; plan the law again with the record as it is now; no attempt counted — accepted already and not to be re-planned: NRS_484B_257_2_o2

## Nodes held for a later iteration, and why (no attempt counted)

- `NRS_484B_307_8a_o2` held: composes or calls `NRS_484B_307_8c` (unpublished), `NRS_484B_307_8d` (unpublished), not usable for building
- `NRS_484B_300_1` waits on `NRS_484B_307_8a_o2`

## Gaps filed this iteration

- G19 (atom) on `(13) Within thirty feet of any official traffic control signal or device` — LVMC-11-52-130-A13
