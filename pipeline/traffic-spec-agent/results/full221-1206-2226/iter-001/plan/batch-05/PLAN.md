# Plan — batch 05 (iteration 001)

Eight laws, eleven nodes, two new concept records, no law-local aggregates (`aggregates.jsonl` is empty).
Two gaps were filed. `LVMC_11_30_130_o3` and both `LVMC_11_40_080` nodes carry them and will not be coded until the gaps are decided.

## LVMC-11-30-130 — Due care of drivers

The line has three obligation spans in text order: "to avoid colliding with", "and shall give warning by sounding the horn" and "and shall exercise". That gives three nodes.

"Notwithstanding the foregoing provisions of this Chapter" is a residue of scope `none` in every node. It only says that no other provision relieves the duty, so each rule's verdict is the same either way. It is not a rule-set operator: it neither excepts nor allows conduct.

- **`LVMC_11_30_130_o1`** (surrogate). Due care is a state of mind, so it has only a surrogate. Colliding is `rel.contact` while the vehicle is not at rest. Care is bounded the way the traffic-conflict technique does it: during a time-to-collision conflict with a pedestrian on a roadway, the vehicle must be at rest or braking at the response deceleration. All parameters are the ones LVMC_11_30_060_A and LVMC_11_22_010 proposed, re-proposed with the same values.
  - *Reversal signal:* the operator prefers a speed-based care bound.
- **`LVMC_11_30_130_o2`**. Sounding the horn is a concrete duty, so the node is not a surrogate. "when necessary" is a catch-all, read only through a conflict with a pedestrian on a roadway (disclosed as a narrowing). The sentence gives the warning to the pedestrian it names, so "any pedestrian" and "upon any roadway" are conditions of this node, not siblings. A horn sounded within the conflict horizon behind the observation counts as the warning.
  - *Reversal signal:* labels that expect horn warnings for other hazards.
- **`LVMC_11_30_130_o3`** (surrogate, gap). "upon observing" is read through `rel.visible` (`observable_reading` of category perception). "any child" is `ru.child`. "or any confused or incapacitated person" has no atom: it is filed as gap `ru.confused_or_incapacitated_person`, with nearest atoms `ru.pedestrian` (reading it would cover every pedestrian) and `ru.pedestrian_with_white_cane_or_guide_animal` (blind only). Leaving the disjunct out would silently change who the precaution protects, so the node stays blocked.
  - *Reversal signal:* an ontology class for such persons, or an operator reading that limits the duty to children.

## LVMC-11-30-140(B) — Blind persons

There are two obligation spans, "come to a full stop" and "and take such precautions before proceeding", so two nodes: `LVMC_11_30_140_B_o1` and `_o2`.

The subject is disjunctive: a pedestrian who is not of the blind class, or a vehicle. Both admitted aggregates are claimed, and the applicability states the "or".

The marks (white cane, white tipped in red, "being assisted by a person") are all read together through `ru.pedestrian_with_white_cane_or_guide_animal`, as the ontology's reading of the marks of a blind pedestrian requires. "with wisdom" is a residue of scope `none`: under that reading a quality of the assistant restricts nothing.

"approaches" is treated as a standard. Read literally (any closing of the centres), it would oblige every vehicle to stop for a blind pedestrian anywhere ahead. It is bounded by a closest approach below the conflict clearance within the conflict horizon.

- **`LVMC_11_30_140_B_o1`**. "a full stop" is the stop "when required" (`DEF-NRS-484A-255`), so it is `drv.motion.at_rest`. "immediately" is a standard: rest must come within the new parameter `p.immediate_stop_window`, after the approach or contact first arises.
- **`LVMC_11_30_140_B_o2`** (surrogate). "such precautions … as may be necessary" is the whole duty. It is judged at the moment the subject leaves rest: no contact with the blind person, and no conflict with them.
  - *Reversal signal:* labels that judge the precaution over the whole halt rather than at moving off.

## LVMC-11-32-040 — Lane direction control

One node, `LVMC_11_32_040`. "may travel in any lane over which a green signal is shown" is a permission without "only". It is carried by an element and a `permits` case (`travel_green_lane`), never as a prohibition of travel anywhere else.

The duty covers:
- **Entering** a lane whose `dev.lane_control_signal` shows `red_x`: read through `drv.position.enters_region`.
- **Travelling in** such a lane: read as overlapping it while not at rest. A vehicle standing still in the lane does not travel in it (disclosed narrowing).

"street or highway" is read as `st.highway`, because a street is a highway inside a city. The node declares the purpose `device_instruction`.

**Why `DEF-NRS-484A-320::vehicle` is claimed for "vehicular traffic":**
- The table lists only "traffic" (`DEF-NRS-484A-285::traffic`) for this law.
- That definition's members are pedestrians, animals, vehicles and other conveyances. The adjective "vehicular" selects its vehicle members, which is the defined term "vehicle".
- Without the vehicle aggregate, the duty would bind pedestrians, ridden animals and bicycles.
- *Reversal signal:* the selection role declines the aggregate. In that case the node keeps the traffic aggregate only, and PLAN discloses the wider subject.

## LVMC-11-38-030 — Sidewalk riding

One node, `LVMC_11_38_030`.
- "No motorcycle" is the admitted motorcycle aggregate.
- "motor scooter" has no applicable definition. A motor-driven scooter is a moped under NRS 484A.125, so it is read as `ru.moped`; a larger scooter is already a motorcycle. The stand-up electric scooter is a term the code defines separately (LVMC 11.02.083) and regulates in 11.40, so it is not read in.
  - *Reversal signal:* the operator reads "motor scooter" to include `ru.electric_scooter`. That would add the class to this node and to `LVMC_11_38_050`.
- "ridden" is the machine's controlled motion (agency reading), so the duty requires the machine to be at rest wherever it overlaps a sidewalk. That gives the `requires` case `ridden_on_sidewalk` (conduct `halt`) with the halt, drive and creep witnesses.
- "of the City" reuses `asm.within_city_limits`.

## LVMC-11-38-050 — Passing between lanes

One node, `LVMC_11_38_050`. Passing is the new concept `drv.interaction.passes_alongside`: the subject is abreast of the other vehicle, the headings are aligned, and the subject is faster by more than the speed resolution. It is a state that is the same whatever law calls it, and it allows the vehicle passed to be stopped in a queue. It does not reuse `drv.interaction.passes_from_behind`, because that concept is an event at the moment of drawing wholly ahead, when the motorcycle may already have left the lane line.

"in between lanes of traffic traveling in the same direction" is read as the subject's footprint straddling two `st.lane_adjacency` neighbours, with the vehicle passed in one of them. A pass made wholly inside one lane is not read (disclosed narrowing). "authorized emergency vehicles excepted" is the admitted class aggregate on the subject, with kind `lifts_duty`.
- *Reversal signal:* labels that flag a lane change made abreast of a car as lane splitting, which would call for a persistence window on the straddle.

## LVMC-11-38-120(B) — Lights

One node, `LVMC_11_38_120_B`. `[DEF-LVMC-11-38-120-A]` is a `definition` reference. It borrows "at least one lighted headlamp … and one tail lamp …", which the obligation element carries as `sig.headlamp` (low_beam or high_beam) and `sig.position_lamp`, with the span in `source_spans`. The lamps' specification (colour, range, mounting) is omitted under the approved abstraction `equipment_specification_of_observed_use`, so the node is partial coverage.

The conditions:
- The period from one-half hour after sunset to one-half hour before sunrise is `env.darkness`, whose sunset/sunrise boundary is a reading parameter. The reading must set it at the half hour the words state.
- The discernibility clause is `env.visibility` below the literal five hundred feet.

"such vehicles" is read as `DEF-NRS-484A-320::vehicle`. The posted (A) text limits it to "vehicles covered under this Section, as provided in Section 11.38.080", and 11.38.080 is not in the corpus, so the rule may bind more vehicles than the section does.
- *Reversal signal:* 11.38.080 is posted. The subject would then be narrowed to the classes it names (probably motorcycles and motor scooters).

## LVMC-11-40-070 — Traffic-control devices

One node, `LVMC_11_40_070`. The subject is a bicycle, an electric bicycle or an electric scooter, each an admitted aggregate. The obligation span names the devices: the device atoms anchored by `dev.governs` and `rel.occupies`, with "official" read as a status. "applicable to vehicles" carries `lawful(as_class_purpose DEF-NRS-484A-320::vehicle device_instruction, s)`. The device rules for vehicles are read as binding the rider, because these three classes are outside the vehicle definition and would engage none of those rules on their own.

"unless otherwise directed by a Police Officer" is `dev.human_direction` (role police_officer) governing the rider's travel region, with kind `lifts_duty`. The node declares the purpose `device_instruction`. There is no self-loop, because its scope takes only rules whose subject is a vehicle.
- *Reversal signal:* the library holds no vehicle rule declaring `device_instruction`, in which case the scope is empty and the verdict unknown.

## LVMC-11-40-080 — Restricted turns (both nodes carry a gap)

- **`LVMC_11_40_080_o1`**: do not make the turn a no_right_turn, no_left_turn or no_u_turn sign prohibits.
  - The turn is recognised when the subject leaves the intersection its governed approach enters (or, for a no-U-turn sign, the governed travel region). It is decided by the new quantity concept `drv.motion.heading_change_since_entry`, compared with the new parameters `p.turn_heading_min` and `p.u_turn_heading_min`.
  - A halt does not end the concept, so a U-turn "whether accomplished by one continuous movement or not" (`DEF-NRS-484B-077`) is read.
  - It declares `device_instruction`.
- **`LVMC_11_40_080_o2`**: "such person shall then obey the regulations applicable to pedestrians" is carried by `lawful(as_class DEF-NRS-484A-165::pedestrian, s)`.

"dismounts" has no atom. `ru.rider_posture` cannot tell a rider standing on the pedals from a person on foot, and `ru.pedestrian` records no change of a tracked rider. So gap `ru.dismounted` is filed on the span. The span is the exception of o1 and the trigger of o2, so both nodes stay blocked.
- *Reversal signal:* an ontology atom for dismounting, or an operator reading through a source re-classing the track as `ru.pedestrian`.

## Concepts proposed

- `drv.interaction.passes_alongside` (formula; a, b tracks; heading_tolerance, speed_tolerance), used by `LVMC_11_38_050`.
- `drv.motion.heading_change_since_entry` (quantity; u track, r region; step in ms, which the caller fills with `p.heading_since_step_carla_scene_graph`), used by both `LVMC_11_40_080` nodes.

## For the operator

- **Gaps filed:**
  - `ru.confused_or_incapacitated_person` (LVMC-11-30-130, o3).
  - `ru.dismounted` (LVMC-11-40-080, o1 and o2).
- **New parameters proposed:** `p.immediate_stop_window` (s), `p.turn_heading_min` (deg) and `p.u_turn_heading_min` (deg).
- **Re-proposed with unchanged values:** `p.halt_speed_tolerance`, `p.pedestrian_crossing_conflict_horizon`, `p.pedestrian_crossing_conflict_clearance`, `p.conflict_response_deceleration` and `p.following_heading_tolerance`.
- **Aggregate dispute:** `LVMC_11_32_040` claims `DEF-NRS-484A-320::vehicle` for "vehicular traffic", which the definitions table does not list for that law.
- **Corpus gap:** LVMC 11.38.080, which fixes the vehicles that LVMC 11.38.120 covers, is not in the corpus. `LVMC_11_38_120_B` therefore reads every vehicle.
- **Reading to confirm:** the `env.darkness` boundary must be set at one-half hour after sunset and before sunrise for `LVMC_11_38_120_B` to match its words.
- **Reading to confirm:** "motor scooter" is read as moped (plus the motorcycle aggregate), not as the stand-up electric scooter. This affects `LVMC_11_38_030` and `LVMC_11_38_050`.
