# Plan — batch 17 (iteration 001)

Eleven nodes for eight laws. I proposed no new concepts: every manoeuvre or state these nodes read is a concept that this iteration already proposed (`drv.motion.at_rest`, `drv.position.enters_region`, `drv.road.yield_controlled_carrier`, `drv.road.priority_way_at`, `drv.control.stop_go_signal_operating`, `drv.interaction.wholly_behind`, `drv.interaction.in_path_ahead`). No law-local aggregates (`aggregates.jsonl` is empty), no gaps.

## NRS_484B_257_2_o1: stop or yield before entering a signed intersection that is not part of a through highway
- **What it requires.** The duty is searched for in the past, under the ontology's approach convention. The event is the entry into intersection x through a carrier governed by a stop sign or a yield sign.
  - **Place:** the stop line marking that carrier, else its crosswalk, else its entrance end.
  - **Act:** a halt where a stop sign governs. Where only a yield sign governs, a halt is owed only if a vehicle not obligated to stop or yield is in conflict at the entry.
  - **Search bound:** the search ends at the approach start or at the previous entry.
- **"Although not a part of a through highway":** read as no highway at x being `drv.road.priority_way_at`.
- **"In compliance with the manner prescribed in subsection 1":**
  - The validator refused to treat it as a `definition` reference, so it is now a `compliance` composition with `NRS_484B_257_1_o1`.
  - `NRS_484B_257_1_o2` is marked `no_effect` (disjoint), because subsection 1 engages only at through highways and this node only where there is none.
  - That compliance is therefore vacuous on this node's own approaches. So the node carries the halt place itself, in subsection 1's order.
- **History boundary.** The scenario expects `violated`, which is what the recording alone decides. The validator admits `unknown` only for a masked atom.
- **Reversal signal:**
  - If the operator reads "although not a part of a through highway" as descriptive rather than limiting, drop condition g.
  - If the coder cannot write a compliance composition with a rule that is never engaged here, replace it with the `definition` reference this plan first used.

## NRS_484B_257_2_o2: proceed cautiously, yielding to non-obligated vehicles
- **Shape.** The single obligation span is "and shall proceed". "yielding to vehicles not so obligated" is a condition naming the road users the duty concerns.
- **"Not so obligated":** the vehicle's approach carrier is not a `drv.road.yield_controlled_carrier`. For a vehicle already within x, this is the carrier it held just before its latest entry.
- **"Immediate hazard":** a closest approach within `p.yield_critical_gap` and under `p.conflict_clearance`.
- **"Cautiously":** I operationalized it as no serious conflict (`p.conflict_horizon`) with any road user while moving within x. It is not marked surrogate: I read caution as a manner of motion, not a state of mind.
- **Reversal signal:** a reviewer classing "cautiously" as a state-of-mind standard. The node then becomes surrogate.

## NRS_484B_260: entering a highway from a private way
- **Trigger.** "About to enter or cross" is read through the movement itself (`observable_reading` intention): the entry onto a roadway of highway h, with the motion after it, coming from a driveway or alley entrance whose **private** attribute is true. The private attribute carries DEF-NRS-484A-190; the entrance's kind does not.
- **Yield.** It is not proceeding while a vehicle on h approaches within `p.yield_critical_gap` under `p.conflict_clearance`. This mirrors `LVMC_11_20_060_o3`.
- **Reversal signal:** labels that judge the yield only at the first overlap of the roadway.

## NRS_484B_263_o1 and NRS_484B_263_o2: entering or exiting a controlled-access highway
- **Two nodes.** There are two "shall" spans: "shall yield" and "shall continue to yield".
- **Entering or exiting:** the move between a ramp lane and a through lane of a road user that occupies an `st.controlled_access` region. "Exit" is therefore read as moving from the through lanes into the exit lane. A trigger narrowing that said so was refused by the validator, so the reading lives in the element.
- **o1** judges the entry observation against "immediate hazard" (`p.yield_critical_gap`).
- **o2** judges every observation while the subject straddles the two lanes and is moving. "Until the driver may proceed with reasonable safety" is operationalized with `p.conflict_horizon`. "That traffic" claims the traffic aggregate beside the vehicle aggregate.
- **Reversal signal:** a reading of "exit" as leaving at the ramp terminal. That needs a new place for the yield.

## NRS_484B_267_1a, 1b_o1, 1b_o2 and 1c: on the immediate approach of an emergency or regulatory vehicle
- **Shared lead-in:**
  - The approaching vehicle is the authorized-emergency-vehicle aggregate, or `ru.official_vehicle` of kind `regulatory_agency`.
  - Its lit lamp must be red, flashing and front-facing. This is borrowed from DEF-NRS-484A-480-3 by a `definition` reference.
  - The equipment standards are omitted under `equipment_specification_of_observed_use`.
  - "Immediate approach" is operationalized with `p.siren_warning_horizon` and `p.siren_warning_clearance`, reused from this iteration.
  - The law-enforcement officer is `dev.human_direction` with role `police_officer`. Each node reads "otherwise directed" as an indication other than its own act.
- **1a.** Yielding means not proceeding while in conflict with the emergency vehicle (`p.conflict_horizon`). **Reversal signal:** pull-over manoeuvres labelled compliant but judged violated by 1a.
- **1b_o1: the position.** This node carries no `no_effect` entry: the validator refused one, because "this paragraph" names no law. The position is required once the approach has lasted `p.pull_over_time` (new parameter). It is:
  - parallel, using `p.curb_parallel_heading_tolerance`;
  - at the right edge: on the shoulder beyond the right road edge, or on the roadway within `p.pull_over_edge_offset` (new parameter) of it;
  - clear of any intersection.

  "Except as otherwise provided in this paragraph" is a scope-none residue. The position is met at the roadway edge as well, so the second sentence never relieves this duty.
- **1b_o2: not on a signed paved shoulder.**
  - "Stop" is the prohibited stop of DEF-NRS-484A-260, so its exceptions are carried: conflict with other traffic, and directions of an officer or a device.
  - The signage is a `shoulder_use_permitted` regulatory sign.
  - The class list of NRS 484B.210(4) and its reference are residues: no atom reads which classes a sign's legend names.
- **1c.** It requires being at rest from the end of the pull-over time until the subject lies wholly behind the vehicle. "In such position" is a `compliance` composition with `NRS_484B_267_1b_o1`. It declares the `requires` halt case `emergency_vehicle_not_yet_passed` with its halt, drive and creep witnesses.
- **Reversal signal:** labels showing that drivers must stop before `p.pull_over_time`. Shorten that parameter rather than restructure.

## NRS_484B_600_1a: basic speed rule (surrogate)
- **Why surrogate.** The standard is the whole duty.
- **The bound** reads each named factor by degree:
  - stopping distance against sight, visibility and headlamp reach in darkness, with the deceleration chosen by ice, wet or dry;
  - stopping distance against the gap to any road user in the path ahead;
  - lateral acceleration in a bend;
  - lane-keeping margin against lane width.
- **Narrowings.** "Other highway conditions" is read only through curvature, sight distance and darkness; grade is not read. The traffic aggregate could not be named in an operationalization's concepts: the validator rejected both the qualified and the bare form. So "the traffic" is read as any road user in the path ahead, which the definition's breadth supports.
- **New parameters:** `p.stopping_deceleration_dry`, `p.stopping_deceleration_wet`, `p.stopping_deceleration_ice`, `p.curve_lateral_acceleration`, `p.lane_keeping_deviation_per_speed`, `p.headlamp_sight_distance`.

## NRS_484B_267_2a: slowing on approaching a moving or preparing emergency vehicle
- **Trigger.** The subject is approaching the vehicle, which is moving or "preparing to move". The latter uses the section's own definition: visible from the subject (`rel.visible`), and showing a movement, a hand signal, or a turn indicator (my reading of the open list).
- **Obligation.** Comply with `NRS_484B_600_1a` (`compliance` composition), or be decelerating beyond `p.deceleration_resolution`.
- **Residue.** "arriving at or leaving the scene" is a scope-none residue: it gives examples of moving.
- **Note.** This node composes a surrogate, so its verdicts carry the surrogate's evidential status.
- **Reversal signal:** the operator excluding surrogate rules from compliance composition. The "reasonable and proper" span would then need its own operationalization.

## For the operator
- **New parameters awaiting review:** `p.pull_over_time`, `p.pull_over_edge_offset`, and the six speed-rule parameters listed under 600(1)(a). The values are provisional, from the conventions stated.
- **History boundary in 257-2 o1.** The ontology's search convention gives `unknown` when the search reaches the recording start inside the stopping zone. The validator admits only decided verdicts for `history_boundary`, so the scenario expects `violated`. Please reconcile the two.
- **No way to name an aggregate in an operationalization.** An operationalization's concepts cannot name `ru.aggregate=…` in either form. A standard whose factor is an admitted aggregate, such as "the traffic" in 600(1)(a), cannot claim it.
- **No atom for a sign's class list.** A sign's legend class list (which vehicles a `shoulder_use_permitted` sign allows) has no atom independent of a road user meeting it. NRS 484B.267(1)(b)'s reference to NRS 484B.210(4) stays a residue.
