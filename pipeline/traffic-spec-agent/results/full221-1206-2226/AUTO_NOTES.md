# Feedback from iteration 3

`LVMC_11_30_070_A`: revised by a repair session; validated beside this iteration's plan, and coded again if it passes
`NRS_484B_253_o1`: revised by a repair session; validated beside this iteration's plan, and coded again if it passes
`NRS_484B_257_2_o1`: not coded — `NRS_484B_257_2_o1` was planned on another version of `NRS_484B_257_1_o1`: the record of `NRS_484B_257_1_o1` it was planned on (version 583f31a8c4eb) was revised; its record now is version 68d980138cee; plan the law again with the record as it is now; no attempt counted
`NRS_484B_307_2b`: not coded, composes or calls `NRS_484B_283_1d1` (unpublished), `NRS_484B_283_1d2` (unpublished), `NRS_484B_283_1d3_o1` (unpublished), `NRS_484B_283_1d3_o2` (unpublished), `NRS_484B_283_1d4_o1` (unpublished), `NRS_484B_283_1d4_o2` (unpublished), not usable for building; kept for the next iteration, no attempt counted
`NRS_484B_307_4b`: not coded, composes or calls `NRS_484B_283_1d1` (unpublished), `NRS_484B_283_1d2` (unpublished), `NRS_484B_283_1d3_o1` (unpublished), `NRS_484B_283_1d3_o2` (unpublished), `NRS_484B_283_1d4_o1` (unpublished), `NRS_484B_283_1d4_o2` (unpublished), not usable for building; kept for the next iteration, no attempt counted
`NRS_484B_307_8b`: not coded, composes or calls `NRS_484B_283_1d1` (unpublished), `NRS_484B_283_1d2` (unpublished), `NRS_484B_283_1d3_o1` (unpublished), `NRS_484B_283_1d3_o2` (unpublished), `NRS_484B_283_1d4_o1` (unpublished), `NRS_484B_283_1d4_o2` (unpublished), not usable for building; kept for the next iteration, no attempt counted
`NRS_484B_307_9c`: not coded, composes or calls `NRS_484B_283_1d1` (unpublished), `NRS_484B_283_1d2` (unpublished), `NRS_484B_283_1d3_o1` (unpublished), `NRS_484B_283_1d3_o2` (unpublished), `NRS_484B_283_1d4_o1` (unpublished), `NRS_484B_283_1d4_o2` (unpublished), not usable for building; kept for the next iteration, no attempt counted
`NRS_484D_100_1`: not coded — `NRS_484D_100_1` was planned on another version of `NRS_484D_165_3`: the record of `NRS_484D_165_3` it was planned on (version 1b1a2f4ff387) was revised; its record now is version ac0eb6972d01; plan the law again with the record as it is now; no attempt counted
`NRS_484B_283_1d4_o2` proposed `p.pedestrian_crossing_pause_time` = 2.0 s: longest halt of a pedestrian on the roadway within a crossing still counted as proceeding without delay: a hesitation of
`NRS_484B_270_4`: gate OK — 10 witnesses, 6 names, composes NRS_484B_270_3_o2; no_effect 1 of `NRS_484B_270_3_o1` checked on no_effect_1_complied and no_effect_1_broken
`NRS_484B_283_1d3_o1`: gate UNANCHORED_VARIABLE — in the applicability, the quantified variable `h` shares no atom with a binder, nor with a variable of that formula that does: the region, device or user it ranges over is any in the scene, not the subject's — tie it in that formula through `rel_occupies`, `st_region_geometry_distance`, `dev_governs` or a relation to a binder; a negated `same` ties nothing, and a relation in another formula of the rule does not anchor it (the record's claims are already checked); in the applicability, the quantified variable `c` shares no atom with a binder, nor with a variable of that formula that does: the region, device or user it ranges over is any in the scene, not the subject's — tie it in that formula through `rel_occupies`, `st_region_geometry_distance`, `dev_governs` or a relation to a binder; a negated `same` ties nothing, and a relation in another formula of the rule does not anchor it (the record's claims are already checked)
`NRS_484B_283_1d3_o1`: gate UNANCHORED_VARIABLE — sent to a node repair session; no attempt counted
`LVMC_11_52_030_B`: gate OK — 9 witnesses, 10 names, composes nothing
`NRS_484B_283_1d4_o1`: gate UNANCHORED_VARIABLE — in the applicability, the quantified variable `h` shares no atom with a binder, nor with a variable of that formula that does: the region, device or user it ranges over is any in the scene, not the subject's — tie it in that formula through `rel_occupies`, `st_region_geometry_distance`, `dev_governs` or a relation to a binder; a negated `same` ties nothing, and a relation in another formula of the rule does not anchor it (the record's claims are already checked); in the applicability, the quantified variable `c` shares no atom with a binder, nor with a variable of that formula that does: the region, device or user it ranges over is any in the scene, not the subject's — tie it in that formula through `rel_occupies`, `st_region_geometry_distance`, `dev_governs` or a relation to a binder; a negated `same` ties nothing, and a relation in another formula of the rule does not anchor it (the record's claims are already checked)
`NRS_484B_283_1d4_o1`: gate UNANCHORED_VARIABLE — sent to a node repair session; no attempt counted
`NRS_484B_283_1d1`: gate OK — 28 witnesses, 9 names, composes NRS_484B_287_1b; no_effect 1 of `NRS_484B_287_1a` checked on no_effect_1_target and no_effect_1_node; no_effect 2 of `NRS_484B_287_1c` checked on no_effect_2_complied and no_effect_2_broken; no_effect 3 of `NRS_484B_287_1d` checked on no_effect_3_complied and no_effect_3_broken
`LVMC_11_30_070_A`: gate OK — 6 witnesses, 11 names, composes nothing
`LVMC_11_30_030`: gate OK — 6 witnesses, 8 names, composes nothing
`NRS_484B_267_2a`: gate OK — 8 witnesses, 17 names, composes NRS_484B_600_1a
`NRS_484B_267_2f`: gate VACUOUS — applicability leaf 5: atom rel_visible [TrafficSpec.Arg.var "s", TrafficSpec.Arg.var "e"]; applicability leaf 6: atom sig_hand_signal [TrafficSpec.Arg.var "e", TrafficSpec.Arg.lit "no_signal"]; applicability leaf 7: atom sig_turn_indicator [TrafficSpec.Arg.var "e", TrafficSpec.Arg.lit "left"] (one of 2 literal variants of this atom; none exercised)
`NRS_484B_267_2f`: gate VACUOUS — sent to a node repair session; no attempt counted
`NRS_484B_283_1c`: gate OK — 27 witnesses, 7 names, composes nothing; no_effect 1 of `NRS_484B_287_1a` checked on no_effect_1_complied and no_effect_1_broken; no_effect 2 of `NRS_484B_287_1b` checked on no_effect_2_complied and no_effect_2_broken; no_effect 3 of `NRS_484B_287_1c` checked on no_effect_3_complied and no_effect_3_broken
`LVMC_11_12_070_B`: gate OK — 6 witnesses, 10 names, composes LVMC_11_12_070_A_o2
`NRS_484B_283_1d3_o2`: gate OK — 28 witnesses, 10 names, composes nothing; no_effect 1 of `NRS_484B_287_1a` checked on no_effect_1_complied and no_effect_1_broken; no_effect 2 of `NRS_484B_287_1b` checked on no_effect_2_complied and no_effect_2_broken; no_effect 3 of `NRS_484B_287_1c` checked on no_effect_3_complied and no_effect_3_broken
`NRS_484B_283_1b`: gate OK — 27 witnesses, 12 names, composes nothing; no_effect 1 of `NRS_484B_287_1a` checked on no_effect_1_complied and no_effect_1_broken; no_effect 2 of `NRS_484B_287_1b` checked on no_effect_2_complied and no_effect_2_broken; no_effect 3 of `NRS_484B_287_1c` checked on no_effect_3_complied and no_effect_3_broken
`NRS_484B_270_2b_o2`: gate OK — 12 witnesses, 17 names, composes NRS_484B_213_1,NRS_484B_213_2a,NRS_484B_213_2b,NRS_484B_213_2c,NRS_484B_217_2
`NRS_484B_283_1a`: gate OK — 29 witnesses, 14 names, composes NRS_484B_287_1b; no_effect 1 of `NRS_484B_287_1a` checked on no_effect_1_target and no_effect_1_node; no_effect 2 of `NRS_484B_287_1c` checked on no_effect_2_complied and no_effect_2_broken; no_effect 3 of `NRS_484B_287_1d` checked on no_effect_3_complied and no_effect_3_broken
`NRS_484B_283_1d2`: gate WITNESS_FAIL — no_effect 10: in no_effect_10_complied `NRS_484B_350_1b` does not apply to the road users the entry maps and some other road user as `s` of `NRS_484B_350_1b`, or is not complied with for every other road user as `s` of `NRS_484B_350_1b` (or is unknown) at some observation; no_effect 10: in no_effect_10_broken `NRS_484B_350_1b` is violated for some other road user as `s` of `NRS_484B_350_1b` at no observation at which it applies to the road users the entry maps
`NRS_484B_283_1d2`: gate WITNESS_FAIL — sent to a node repair session; no attempt counted
`NRS_484B_283_1d4_o2`: gate OK — 31 witnesses, 12 names, composes nothing; no_effect 1 of `NRS_484B_287_1a` checked on no_effect_1_complied and no_effect_1_broken; no_effect 2 of `NRS_484B_287_1b` checked on no_effect_2_complied and no_effect_2_broken; no_effect 3 of `NRS_484B_287_1c` checked on no_effect_3_complied and no_effect_3_broken
`NRS_484B_253_o1`: gate OK — 10 witnesses, 14 names, composes NRS_484B_413_2
`NRS-484B-270-4` span c2 composes accepted `NRS_484B_270_3_o2` (as: exception)
`NRS-484B-270-4` span c2 composes accepted `NRS_484B_270_3_o2` (as: exception)
`NRS-484B-270-4` span c2 composes accepted `NRS_484B_270_3_o2` (as: exception)
`NRS-484B-270-4` span c2 composes accepted `NRS_484B_270_3_o2` (as: exception)
`NRS-484B-270-4` span c2 composes accepted `NRS_484B_270_3_o2` (as: exception)
`NRS-484B-270-4` span c2 composes accepted `NRS_484B_270_3_o2` (as: exception)
`NRS-484B-270-4` span c2 marks accepted `NRS_484B_270_3_o1` no_effect (cumulative)
`NRS-484B-283-1d1` span s2 composes accepted `NRS_484B_287_1b` (as: exception)
`NRS-484B-283-1d1` span s2 marks accepted `NRS_484B_287_1a` no_effect (disjoint)
`NRS-484B-283-1d1` span s2 marks accepted `NRS_484B_287_1c` no_effect (cumulative)
`NRS-484B-283-1d1` span s2 marks accepted `NRS_484B_287_1d` no_effect (cumulative)
`NRS-484B-283-1d1` span s2 marks accepted `NRS_484B_287_1e` no_effect (cumulative)
`NRS-484B-283-1d1` span s2 marks accepted `NRS_484B_290_o1` no_effect (cumulative)
`NRS-484B-283-1d1` span s2 marks accepted `NRS_484B_290_o2` no_effect (cumulative)
`NRS-484B-283-1d1` span s2 marks accepted `NRS_484B_290_o3` no_effect (cumulative)
`NRS-484B-283-1d1` span s2 marks accepted `NRS_484B_350_1a` no_effect (cumulative)
`NRS-484B-283-1d1` span s2 marks accepted `NRS_484B_350_1b` no_effect (cumulative)
`NRS-484B-267-2a` span q10 composes accepted `NRS_484B_600_1a` (as: compliance)
`NRS-484B-267-2a` span q6 borrows from `DEF-NRS-484A-480-3` the words “at least one flashing red warning lamp visible from the front”
`NRS-484B-283-1c` span s2 marks accepted `NRS_484B_287_1a` no_effect (cumulative)
`NRS-484B-283-1c` span s2 marks accepted `NRS_484B_287_1b` no_effect (cumulative)
`NRS-484B-283-1c` span s2 marks accepted `NRS_484B_287_1c` no_effect (cumulative)
`NRS-484B-283-1c` span s2 marks accepted `NRS_484B_287_1d` no_effect (cumulative)
`NRS-484B-283-1c` span s2 marks accepted `NRS_484B_287_1e` no_effect (cumulative)
`NRS-484B-283-1c` span s2 marks accepted `NRS_484B_290_o1` no_effect (cumulative)
`NRS-484B-283-1c` span s2 marks accepted `NRS_484B_290_o2` no_effect (cumulative)
`NRS-484B-283-1c` span s2 marks accepted `NRS_484B_290_o3` no_effect (cumulative)
`NRS-484B-283-1c` span s2 marks accepted `NRS_484B_350_1a` no_effect (cumulative)
`NRS-484B-283-1c` span s2 marks accepted `NRS_484B_350_1b` no_effect (cumulative)
`LVMC-11-12-070-B` span s1 composes accepted `LVMC_11_12_070_A_o2` (as: compliance)
`NRS-484B-283-1d3` span s2 marks accepted `NRS_484B_287_1a` no_effect (cumulative)
`NRS-484B-283-1d3` span s2 marks accepted `NRS_484B_287_1b` no_effect (cumulative)
`NRS-484B-283-1d3` span s2 marks accepted `NRS_484B_287_1c` no_effect (cumulative)
`NRS-484B-283-1d3` span s2 marks accepted `NRS_484B_287_1d` no_effect (cumulative)
`NRS-484B-283-1d3` span s2 marks accepted `NRS_484B_287_1e` no_effect (cumulative)
`NRS-484B-283-1d3` span s2 marks accepted `NRS_484B_290_o1` no_effect (cumulative)
`NRS-484B-283-1d3` span s2 marks accepted `NRS_484B_290_o2` no_effect (cumulative)
`NRS-484B-283-1d3` span s2 marks accepted `NRS_484B_290_o3` no_effect (cumulative)
`NRS-484B-283-1d3` span s2 marks accepted `NRS_484B_350_1a` no_effect (cumulative)
`NRS-484B-283-1d3` span s2 marks accepted `NRS_484B_350_1b` no_effect (cumulative)
`NRS-484B-283-1d3` span s11 borrows from `NRS-484B-283-1d1` the words “While the “Walk” indication or walking person symbol is illuminated, pedestrians facing the signal may proceed across the highway in the direction of the signal”
`NRS-484B-283-1b` span s2 marks accepted `NRS_484B_287_1a` no_effect (cumulative)
`NRS-484B-283-1b` span s2 marks accepted `NRS_484B_287_1b` no_effect (cumulative)
`NRS-484B-283-1b` span s2 marks accepted `NRS_484B_287_1c` no_effect (cumulative)
`NRS-484B-283-1b` span s2 marks accepted `NRS_484B_287_1d` no_effect (cumulative)
`NRS-484B-283-1b` span s2 marks accepted `NRS_484B_287_1e` no_effect (cumulative)
`NRS-484B-283-1b` span s2 marks accepted `NRS_484B_290_o1` no_effect (cumulative)
`NRS-484B-283-1b` span s2 marks accepted `NRS_484B_290_o2` no_effect (cumulative)
`NRS-484B-283-1b` span s2 marks accepted `NRS_484B_290_o3` no_effect (cumulative)
`NRS-484B-283-1b` span s2 marks accepted `NRS_484B_350_1a` no_effect (cumulative)
`NRS-484B-283-1b` span s2 marks accepted `NRS_484B_350_1b` no_effect (cumulative)
`NRS-484B-270-2b` span B12 composes accepted `NRS_484B_213_1` (as: compliance)
`NRS-484B-270-2b` span B12 composes accepted `NRS_484B_213_2a` (as: compliance)
`NRS-484B-270-2b` span B12 composes accepted `NRS_484B_213_2b` (as: compliance)
`NRS-484B-270-2b` span B12 composes accepted `NRS_484B_213_2c` (as: compliance)
`NRS-484B-270-2b` span B12 composes accepted `NRS_484B_217_2` (as: compliance)
`NRS-484B-283-1a` span s2 composes accepted `NRS_484B_287_1b` (as: exception)
`NRS-484B-283-1a` span s2 marks accepted `NRS_484B_287_1a` no_effect (disjoint)
`NRS-484B-283-1a` span s2 marks accepted `NRS_484B_287_1c` no_effect (cumulative)
`NRS-484B-283-1a` span s2 marks accepted `NRS_484B_287_1d` no_effect (cumulative)
`NRS-484B-283-1a` span s2 marks accepted `NRS_484B_287_1e` no_effect (disjoint)
`NRS-484B-283-1a` span s2 marks accepted `NRS_484B_290_o1` no_effect (cumulative)
`NRS-484B-283-1a` span s2 marks accepted `NRS_484B_290_o2` no_effect (cumulative)
`NRS-484B-283-1a` span s2 marks accepted `NRS_484B_290_o3` no_effect (cumulative)
`NRS-484B-283-1a` span s2 marks accepted `NRS_484B_350_1a` no_effect (cumulative)
`NRS-484B-283-1a` span s2 marks accepted `NRS_484B_350_1b` no_effect (cumulative)
`NRS-484B-283-1d4` span s2 marks accepted `NRS_484B_287_1a` no_effect (cumulative)
`NRS-484B-283-1d4` span s2 marks accepted `NRS_484B_287_1b` no_effect (cumulative)
`NRS-484B-283-1d4` span s2 marks accepted `NRS_484B_287_1c` no_effect (cumulative)
`NRS-484B-283-1d4` span s2 marks accepted `NRS_484B_287_1d` no_effect (cumulative)
`NRS-484B-283-1d4` span s2 marks accepted `NRS_484B_287_1e` no_effect (cumulative)
`NRS-484B-283-1d4` span s2 marks accepted `NRS_484B_290_o1` no_effect (cumulative)
`NRS-484B-283-1d4` span s2 marks accepted `NRS_484B_290_o2` no_effect (cumulative)
`NRS-484B-283-1d4` span s2 marks accepted `NRS_484B_290_o3` no_effect (cumulative)
`NRS-484B-283-1d4` span s2 marks accepted `NRS_484B_350_1a` no_effect (cumulative)
`NRS-484B-283-1d4` span s2 marks accepted `NRS_484B_350_1b` no_effect (cumulative)
`NRS-484B-283-1d4` span s11 borrows from `NRS-484B-283-1d1` the words “While the “Walk” indication or walking person symbol is illuminated, pedestrians facing the signal may proceed across the highway in the direction of the signal”
`NRS-484B-283-1d4` span s11 borrows from `NRS-484B-283-1d2` the words “While the “Don’t Walk” or “Wait” indication or an upraised hand symbol is illuminated, is flashing and is accompanied by a countdown timer, a pedestrian may proceed across the highway in the direction of the signal”
`NRS-484B-253` span ref composes accepted `NRS_484B_413_2` (as: compliance)

## Laws by state

- blocked: 23
- planned: 240
- returned: 2

## Returned laws and why

- `NRS-484B-257-2` (attempt 0): `NRS_484B_257_2_o1` was planned on another version of `NRS_484B_257_1_o1`: the record of `NRS_484B_257_1_o1` it was planned on (version 583f31a8c4eb) was revised; its record now is version 68d980138cee; plan the law again with the record as it is now; no attempt counted — accepted already and not to be re-planned: NRS_484B_257_2_o2
- `NRS-484D-100-1` (attempt 0): `NRS_484D_100_1` was planned on another version of `NRS_484D_165_3`: the record of `NRS_484D_165_3` it was planned on (version 1b1a2f4ff387) was revised; its record now is version ac0eb6972d01; plan the law again with the record as it is now; no attempt counted

## Concepts by state

- accepted: 25

## Nodes held for a later iteration, and why (no attempt counted)

- `NRS_484B_307_2b` waits on `NRS_484B_283_1d2`, `NRS_484B_283_1d3_o1`, `NRS_484B_283_1d4_o1`
- `NRS_484B_307_4b` waits on `NRS_484B_283_1d2`, `NRS_484B_283_1d3_o1`, `NRS_484B_283_1d4_o1`
- `NRS_484B_307_8b` waits on `NRS_484B_283_1d2`, `NRS_484B_283_1d3_o1`, `NRS_484B_283_1d4_o1`
- `NRS_484B_307_9c` waits on `NRS_484B_283_1d2`, `NRS_484B_283_1d3_o1`, `NRS_484B_283_1d4_o1`
