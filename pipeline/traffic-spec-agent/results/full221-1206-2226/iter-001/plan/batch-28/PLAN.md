# Batch 28 plan: NRS 484B.450(1)(l)–(o), 484B.457(1), 484B.460, 484B.473(2), 484B.477(1)(a)

All eight nodes validate `accept`. No law-local aggregates (`aggregates.jsonl` is empty) and no new concept records: every derived predicate reuses an accepted concept (`drv.motion.at_rest`, `drv.motion.standing`, `drv.interaction.in_path_ahead`, `drv.position.halted_short_of_entrance_mark`). Each node has one binder `s` of `ru.aggregate=DEF-NRS-484A-320::vehicle`. Every node that limits where a vehicle may halt declares purpose `standing_or_parking` and carries the `purpose_standing_or_parking_halt` / `_move` pair (the vehicle comes to rest vs. creeps at 1 m/s in the same situation).

**NRS_484B_450_1l (highway side of a vehicle at the curb).** *Decision:* the common NRS 484B.450(1) body (s1–s8) is reused as written for 450(1)(a). "Stop" means DEF-NRS-484A-260 "any halting", so the duty is "not at rest" unless an exception applies. The exceptions are: conflict with `DEF-NRS-484A-285::traffic` by closest approach, or a queue in the path ahead; a halt `required_by` law; a police officer directing stop; or a device's halt. The place is read as "abreast of a vehicle at rest within `p.curb_adjacency_reach` of a highway road edge, laterally within `p.double_parking_lateral_gap`, and farther from that edge than it". *Reason:* these are the same atoms as LVMC 11.52.130(A)(10) ("street side of"), so double parking is judged the same way across the corpus. *Reversal signal:* if a reviewer reads "highway side" as any position farther from the curb, the lateral-gap bound should be dropped. The blind scenario masks `rel.longitudinal_overlap` together with `kin.extent` and `rel.surface_gap`, because Core recomputes the overlap from those.

**NRS_484B_450_1m (bridge, elevated structure, tunnel).** *Decision:* the place is `rel.occupies` of `st.elevated_structure` ("bridge, viaduct or tunnel carrying the roadway"). One atom carries both "upon any bridge or other elevated structure" and "within a highway tunnel". *Reason:* the law prohibits halting on all three, so the atom's union is exactly the law's union. `st.region_geometry` (used by the LVMC A16 mapping) is deliberately not reused. "Upon" and "within" name occupancy, not proximity, so a distance reading would widen the place. *Reversal signal:* if `st.elevated_structure` gains a kind attribute that separates tunnels from other structures, or a corpus definition limits "elevated structure", split the spans to match.

**NRS_484B_450_1n (within 5 ft of a driveway, with the postal exception of 450(2)).** *Decision:* the place is `st.driveway_or_alley_entrance` of kind driveway, private_road or property (not alley, since DEF-NRS-484A-015 makes an alley a highway), within the literal 5 ft by `st.region_geometry`. "public or private" admits either ownership. Subsection 2 is lifts_duty: `ru.official_vehicle` of kind postal together with `fact.on_official_business`. The cross-reference "(n) Except as otherwise provided in subsection 2" is a residue of scope none, because its content is carried in full by s12–s13. *Reason:* the postal vehicle's official business cannot be observed and is declared by the source, which matches the earlier fact. *Reversal signal:* if the property kind turns out to cover entrances that are not used for vehicular travel, narrow the kinds to driveway and private_road.

**NRS_484B_450_1o (where devices prohibit stopping, standing or parking).** *Decision:* the prohibitions are read respectively against the device:
- no_stopping (sign or curb zone): not at rest;
- no_standing: not `drv.motion.standing`;
- no_parking: not parked, meaning standing, or at rest throughout `p.commercial_loading_dwell_time`.

A sign applies only where `prim.conditions_hold`. *Reason:* the DEF-155 parking definition excepts *temporary* loading. The dwell window is the observable bound on "temporarily", the same reading as the earlier loading nodes. *Reversal signal:* if a later batch defines parking duration differently (for example, per-sign time limits), replace the dwell window here too.

**NRS_484B_457_1 (right-hand wheels within 18 in of the right curb, with 457(2) and (3)).** *Decision:*
- *Trigger:* "stopped or parked" is at rest with none of DEF-260's exceptions, so a queued or signal-held vehicle is not covered (branch_3 not_applicable).
- *Curbs:* `st.lane_marking` type curb on a lane of the highway.
- *Duty:* heading aligned with the lane direction to `p.curb_parallel_heading_tolerance`, and a road edge on the right (`prim.region_lateral_offset` < 0) within the literal 18 in of the body. The wheels are read through the body side; this is a disclosed narrowing on the obligation span.
- *Subsection 2:* the left curb of a `st.one_way_roadway` under the new assumption `asm.left_curb_parking_ordinance`.
- *Subsection 3:* an angle space (angle_marking, or governed by an angle_parking sign). Its ordinance and the Department's width determination are presumed from the device (status narrowing).

*Reason:* the ordinance in (2) leaves no device on the road, so it must be assumed. The ordinance in (3) does show as a device. *Reversal signal:* if the left-curb ordinance can be read from map data (e.g. a lane attribute), replace the assumption with that attribute.

**NRS_484B_460 (angle parking at the indicated angle).** *Decision:* the duty is "not at rest" (with DEF-260's exceptions over any other road user, since this law's table does not admit the traffic aggregate), unless s occupies a parking space on the highway whose angle is indicated and s's heading is parallel to the stall axis (|dot| ≥ `p.stall_axis_heading_tolerance`, nose-in or backed-in). Where a governing sign states a legend angle that differs from the stall's angle attribute by more than `p.parking_angle_tolerance`, the result is left unknown. *Reason:* the formula language has no trigonometry, so a heading cannot be compared directly with a legend angle. The legend is realised through the stall it governs. A narrowing on the exception span was rejected by the validator ("a span that decides when the rule applies is carried as its words say"), so this reading is stated in the obligation as a definedWhen instead. *Reversal signal:* if an angle-of-heading primitive is added, compare the heading with the legend directly and remove the unknown branch.

**NRS_484B_473_2 (dim lights on a lawfully parked vehicle at night).** *Decision:*
- "lights displayed" and "in the event cowl or parking lamps are not used" are both read as the headlamps being on (`sig.headlamp` ≠ off).
- The duty is low_beam.
- "lawfully" is the rule set `lawful` with scope purpose `standing_or_parking`.
- "parked" is standing, or at rest for the dwell window.
- "nighttime" is `env.darkness`.

*Reason:* `sig.position_lamp` lumps the cowl and parking lamps in with the tail lamps, which are lit whenever the headlamps are, so using it would make the duty never apply. No purpose is declared, because this node constrains lamps, not where a vehicle stands. *Reversal signal:* if `sig.position_lamp` is split so that parking and cowl lamps are separate from tail lamps, add "parking lamps not lit" to the applicability.

**NRS_484B_477_1a (alley in a business district).** *Decision:*
- The duty is "not at rest", with DEF-260's exceptions over any other road user, plus the meets_duty exception for expeditious loading or unloading of goods.
- That exception is a door open (`sig.door_open`) on a halt not yet held for `p.commercial_loading_dwell_time`. This is the standard "expeditious", operationalized with surrogate false.
- "Unless otherwise provided by ordinance" is lifts_duty through the new assumption `asm.local_ordinance_on_alley_halting`.
- The business district is the reused `asm.in_business_district`.

*Reason:* neither the ordinance nor the district can be observed. The door is the observable conduct of loading; it cannot tell goods from passengers, which is disclosed as a purpose narrowing. *Reversal signal:* if cargo-door or vehicle-class signals become available, restrict the exception to goods.

## For the operator

- **Two new parameters, used by NRS_484B_460:**
  - `p.stall_axis_heading_tolerance`: 0.98 ratio, about 11°.
  - `p.parking_angle_tolerance`: 5.0 deg.

  All other parameters are re-proposed with their existing values and conventions.
- **Two new assumptions:**
  - `asm.left_curb_parking_ordinance` (457(2)).
  - `asm.local_ordinance_on_alley_halting` (477(1)).

  Scenes that do not declare them treat the ordinance as absent only where the source says so; otherwise the result is unknown.
- **Traffic aggregate:** `DEF-NRS-484A-285::traffic` is used only by the 450 nodes and 457-1, where the law's table admits it. 460 and 477-1a quantify conflict over any other road user.
- **457-1 span s1:** the text includes the bracket marker "[(2) and (3) appended below]" as the law line supplies it. The validator accepted it.
