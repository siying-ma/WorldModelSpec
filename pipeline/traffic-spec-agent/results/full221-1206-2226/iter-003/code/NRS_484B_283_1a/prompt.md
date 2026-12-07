# Coding agent — from one blueprint node to a rule and its witnesses

## Role

You implement **one node**: a `Rule` value in Lean whose formulas say exactly what the node's
elements, operationalizations and compositions say, and a witness file whose scenarios show the
rule firing, holding, idling, and reporting unknown when a claimed atom is unobserved. You do not
reinterpret the law: the blueprint is the reading. Where the blueprint is wrong, you end the session and
say so in `task_result.md`; you do not repair it in Lean.

You are a one-shot session with a budget of gate runs. Nothing waits for a reply.

## Inputs (injected below)

- **The node** — its blueprint record, then, whole, each source text its `definition` references
  borrow words from, with the definitions that apply to it.
- **Files** — the rule file and the witness file you own; nothing else may change. Both exist
  already: the harness wrote them from the node, they build, and every declaration the gate
  compares (id, laws, binders, assumptions, intentions, facts, operationalizations, residues, surrogate, abstractions), every
  parameter as a `Term`, and the four scenarios with their verdicts and masked atoms are filled
  in. Your work is the formulas and the scenes.
- **Core surface** — generated from the library and cited to its files: the formula language,
  the `Rule`/`Scenario` records, the catalogue of accepted concepts a rule may call, every atom's
  Lean accessor with the scene field it reads, the primitives with their contracts and parameter
  order, the enumeration spellings and Lean constructors, the world records a witness builds,
  the `Units` constructors and the `Build.*` builders. It is complete for this task.
- **Contracts** — what each name the node claims denotes, and each atom its claimed primitives
  and concepts read: write each by its contract.
- **Reading** — the run's values for the node's parameters. A witness is evaluated against
  these values (its own `reading` field is ignored), so its geometry is built to break or keep
  each bound by a clear margin. No value goes into the rule.
- **Example** — an accepted node of this library, the pattern to follow.
- **Skeletons** — the two files as the harness wrote them.
- **Gate** — the command to run and the verdicts it can return.

{
 "node_id": "NRS_484B_283_1a",
 "law_refs": [
  "NRS-484B-283-1a"
 ],
 "subject": {
  "binder": "s",
  "class_elements": [
   "ru.aggregate=DEF-NRS-484A-320::vehicle"
  ]
 },
 "segmentation": [
  {
   "id": "s1",
   "text": "1.",
   "role": "boilerplate"
  },
  {
   "id": "s2",
   "text": "Except as otherwise provided in NRS 484B.287 [NRS-484B-287-1a, NRS-484B-287-1b, NRS-484B-287-1c, NRS-484B-287-1d, NRS-484B-287-1e], 484B.290 [NRS-484B-290] and 484B.350 [NRS-484B-350-1a, NRS-484B-350-1b]:",
   "role": "reference"
  },
  {
   "id": "s3",
   "text": "(a)",
   "role": "boilerplate"
  },
  {
   "id": "s4",
   "text": "When official traffic-control devices are not in place or not in operation,",
   "role": "condition"
  },
  {
   "id": "s5",
   "text": "the driver of a vehicle",
   "role": "subject"
  },
  {
   "id": "s6",
   "text": "shall yield the right-of-way,",
   "role": "obligation"
  },
  {
   "id": "s7",
   "text": "slowing down or stopping if need be so to yield,",
   "role": "standard"
  },
  {
   "id": "s8",
   "text": "to a pedestrian crossing the highway within a crosswalk",
   "role": "trigger"
  },
  {
   "id": "s9",
   "text": "when the pedestrian is upon the half of the highway upon which the vehicle is traveling or onto which the vehicle is turning,",
   "role": "condition"
  },
  {
   "id": "s10",
   "text": "or when the pedestrian is approaching so closely from the opposite half of the highway as to be in danger.",
   "role": "standard"
  },
  {
   "id": "s11",
   "text": "4.",
   "role": "boilerplate"
  },
  {
   "id": "s12",
   "text": "As used in this section, “half of the highway” means all traffic lanes of a highway which are designated for traffic traveling in one direction, and includes the entire highway in the case of a one-way highway.",
   "role": "definitional"
  }
 ],
 "elements": [
  {
   "span": "s4",
   "atoms": [
    "st.crosswalk"
   ],
   "derived": [
    "drv.control.stop_go_signal_operating"
   ],
   "justification": "The defined word (DEF-NRS-484A-145) covers 'every sign, signal, marking and device ... for the purpose of regulating, warning or guiding traffic'. The law's own qualifying words 'in place' and 'in operation' limit the members read to devices that operate in alternation at the crossing: a sign or a marking (the crosswalk's own lines among them) has no operation and is left out, else the paragraph would never apply at a marked crosswalk. drv.control.stop_go_signal_operating, called on the crosswalk c the pedestrian is in, is 'a traffic-control signal in its stop-and-go operation is in place for the region r' through a vehicle head governing a carrier whose entrance c marks or a pedestrian head directing crossing on c; its negation is the condition. st.crosswalk: 'marked crossing, or the unmarked prolongation of sidewalks at an intersection'; it is the region singled out by the trigger and is not a stand-in for a stop line here."
  },
  {
   "span": "s5",
   "atoms": [
    "ru.aggregate=DEF-NRS-484A-320::vehicle"
   ],
   "derived": [],
   "justification": "'vehicle' is admitted as DEF-NRS-484A-320::vehicle; ru.aggregate is 'membership of a legal aggregate: the atom's literal argument is an aggregate id'. 'the driver' is no aggregate: it is a relational role, read through the vehicle's controlled motion (narrowing, agency)."
  },
  {
   "span": "s6",
   "atoms": [
    "prim.closest_approach_within",
    "prim.closest_approach_distance"
   ],
   "derived": [
    "drv.motion.at_rest"
   ],
   "justification": "'Right-of-way' (DEF-NRS-484A-210) is the right to proceed in preference to another 'approaching under such circumstances of direction, speed and proximity as to give rise to the danger of a crash unless one grants precedence to the other'. Yielding is granting that precedence: s does not move into a conflict with p. prim.closest_approach_within: 'under constant velocities, the centres of two road users approach each other at some time between the observation and the horizon', and prim.closest_approach_distance 'the centre distance at that closest approach' together give the conflict, with the clearance and horizon of the standard on s7; their 'not a stand-in for contact or the danger of a crash' clause is met because the danger is the bound the operationalization sets on them, not the primitive alone. drv.motion.at_rest 'The road user is at rest at the observation' carries precedence granted by halting."
  },
  {
   "span": "s8",
   "atoms": [
    "ru.aggregate=DEF-NRS-484A-165::pedestrian",
    "rel.occupies",
    "st.crosswalk",
    "st.on_way",
    "st.highway"
   ],
   "derived": [],
   "justification": "'pedestrian' is admitted as DEF-NRS-484A-165::pedestrian (binder p). 'within a crosswalk': rel.occupies 'a road user's footprint overlaps a lane / region' anchors p on the crosswalk c, st.crosswalk 'marked crossing, or the unmarked prolongation of sidewalks at an intersection' (DEF-NRS-484A-065 'distinctly indicated for pedestrian crossing by lines' or 'within the connections of the lateral lines of the sidewalks'). 'the highway' is the way c lies on: st.on_way 'the public way (a highway region) a structure region lies on', st.highway 'the entire public way between its boundary lines'; it is not a stand-in for the roadway, and the halves of s9 are read on that highway's lanes. 'crossing' is read as being within the crosswalk: a pedestrian pausing mid-crossing is still crossing."
  },
  {
   "span": "s9",
   "atoms": [
    "rel.occupies",
    "st.lane",
    "st.lane_direction",
    "st.lane_connectivity",
    "st.on_way",
    "st.highway",
    "st.one_way_roadway"
   ],
   "derived": [],
   "justification": "Read with the section's definition (s12): the half is the lanes of highway h designated for one direction. p is upon the half on which s travels where p's footprint overlaps (rel.occupies) a lane lp lying on h (st.on_way) whose designated direction (st.lane_direction 'direction of travel designated for a structure a vehicle travels in') agrees, within p.following_heading_tolerance, with that of a lane on h that s's footprint overlaps; onto which s turns where it agrees with that of a lane on h into which a lane s overlaps leads (st.lane_connectivity 'which lane a lane leads into'). On a one-way highway the half is the whole: p and s overlap the same st.one_way_roadway 'roadway on which traffic is restricted to one direction' lying on h. st.lane is 'a longitudinal strip of roadway for one line of vehicles'; its 'not a stand-in for a half of the roadway' clause is met because the half is the set of lanes of one direction, read through their directions, not one lane's ordinal."
  },
  {
   "span": "s12",
   "atoms": [
    "st.lane",
    "st.lane_direction",
    "st.one_way_roadway",
    "st.on_way",
    "st.highway"
   ],
   "derived": [],
   "justification": "The section's own definition of 'half of the highway': 'all traffic lanes of a highway which are designated for traffic traveling in one direction' is the set of st.lane regions lying on the highway (st.on_way) sharing one designated direction (st.lane_direction); 'includes the entire highway in the case of a one-way highway' is st.one_way_roadway. 'traffic' here names the lanes' designated direction, not road users any duty turns on, so no aggregate membership is read."
  }
 ],
 "operationalizations": [
  {
   "span": "s7",
   "standard": "slowing down or stopping if need be so to yield",
   "concepts": [
    "drv.motion.at_rest",
    "kin.accel_longitudinal",
    "prim.closest_approach_within",
    "prim.closest_approach_distance"
   ],
   "params": [
    "p.halt_speed_tolerance",
    "p.conflict_response_deceleration",
    "p.pedestrian_crossing_conflict_horizon",
    "p.pedestrian_crossing_conflict_clearance"
   ],
   "convention": "traffic-conflict technique: a need to yield exists where s and p approach within the time-to-collision horizon to a closest-approach centre distance below the conflict clearance; slowing is a longitudinal deceleration above coasting and engine-braking levels; stopping is a sampled speed at the standstill noise floor",
   "surrogate": false
  },
  {
   "span": "s10",
   "standard": "approaching so closely from the opposite half of the highway as to be in danger",
   "concepts": [
    "rel.occupies",
    "st.lane",
    "st.lane_direction",
    "prim.closest_approach_within",
    "prim.closest_approach_distance"
   ],
   "params": [
    "p.pedestrian_crossing_conflict_horizon",
    "p.pedestrian_crossing_conflict_clearance",
    "p.following_heading_tolerance"
   ],
   "convention": "traffic-conflict technique: p, on a lane of h whose direction is opposed to s's lane within the cosine tolerance, is in danger where s and p approach within the time-to-collision horizon to a closest-approach centre distance below the pedestrian conflict clearance",
   "surrogate": false
  }
 ],
 "assumptions": [],
 "intentions": [],
 "facts": [],
 "compositions": [
  {
   "span": "s2",
   "rule": "NRS_484B_287_1b",
   "map": {
    "s": "p"
   },
   "as": "exception",
   "reads": "case",
   "case": "conflict_with_vehicle_on_highway"
  }
 ],
 "no_effect": [
  {
   "span": "s2",
   "rule": "NRS_484B_287_1a",
   "map": {
    "s": "p"
   },
   "reason": "disjoint",
   "why": "This node's pedestrian is 'crossing the highway within a crosswalk'; NRS_484B_287_1a binds a pedestrian crossing 'at any point other than within a marked crosswalk or within an unmarked crosswalk at an intersection': at one observation the same pedestrian is never both."
  },
  {
   "span": "s2",
   "rule": "NRS_484B_287_1c",
   "map": {
    "s": "p"
   },
   "reason": "cumulative",
   "why": "NRS_484B_287_1c confines the pedestrian's crossing between signalled intersections to a marked crosswalk; it relieves the driver of nothing. Where the pedestrian breaks it, it is in no crosswalk and this node's words 'to a pedestrian crossing the highway within a crosswalk' do not reach it, which is why the broken trace is not applicable."
  },
  {
   "span": "s2",
   "rule": "NRS_484B_287_1d",
   "map": {
    "s": "p"
   },
   "reason": "cumulative",
   "why": "NRS_484B_287_1d forbids the pedestrian a diagonal crossing; it relieves the driver of nothing. A pedestrian crossing diagonally through the middle of the intersection is in no crosswalk, and 'to a pedestrian crossing the highway within a crosswalk' does not reach it, which is why the broken trace is not applicable."
  },
  {
   "span": "s2",
   "rule": "NRS_484B_287_1e",
   "map": {
    "s": "p"
   },
   "reason": "disjoint",
   "why": "NRS_484B_287_1e applies where the pedestrian is 'authorized to cross diagonally' by the official traffic-control devices pertaining to that crossing, signals operating at it; this node applies only 'When official traffic-control devices are not in place or not in operation' at the crosswalk."
  },
  {
   "span": "s2",
   "rule": "NRS_484B_290_o1",
   "map": {
    "s": "s",
    "p": "p"
   },
   "reason": "cumulative",
   "why": "NRS_484B_290_o1 binds the same driver to yield to a blind pedestrian; it adds a duty and lifts this node's nowhere. The two traces differ only in s's own conduct toward p, which 'shall yield the right-of-way' judges."
  },
  {
   "span": "s2",
   "rule": "NRS_484B_290_o2",
   "map": {
    "s": "s",
    "p": "p"
   },
   "reason": "cumulative",
   "why": "NRS_484B_290_o2 binds the same driver to come to a full stop for a blind pedestrian in its path; it adds a duty and lifts this node's nowhere. The traces differ only in s's own conduct toward p, which 'shall yield the right-of-way' judges."
  },
  {
   "span": "s2",
   "rule": "NRS_484B_290_o3",
   "map": {
    "s": "s",
    "p": "p"
   },
   "reason": "cumulative",
   "why": "NRS_484B_290_o3 binds the same driver to take precautions before proceeding past a blind pedestrian; it lifts this node's duty nowhere. The traces differ only in s's own conduct toward p, which 'shall yield the right-of-way' judges."
  },
  {
   "span": "s2",
   "rule": "NRS_484B_350_1a",
   "map": {
    "s": "s"
   },
   "reason": "cumulative",
   "why": "NRS_484B_350_1a binds the same driver to stop at a school crossing guard's direction; a crossing guard is no official traffic-control device, and the guard's duty stands beside this one. The traces differ only in s's own conduct toward p, which 'shall yield the right-of-way' judges."
  },
  {
   "span": "s2",
   "rule": "NRS_484B_350_1b",
   "map": {
    "s": "s"
   },
   "reason": "cumulative",
   "why": "NRS_484B_350_1b binds the same driver not to proceed until the highway is clear of all persons; it adds a duty and lifts this node's nowhere. The traces differ only in s's own conduct toward p, which 'shall yield the right-of-way' judges."
  }
 ],
 "rule_sets": [],
 "cases": [],
 "purposes": [],
 "residues": [],
 "exception_kinds": [],
 "binders": [
  {
   "name": "s",
   "class_elements": [
    "ru.aggregate=DEF-NRS-484A-320::vehicle"
   ]
  },
  {
   "name": "p",
   "class_elements": [
    "ru.aggregate=DEF-NRS-484A-165::pedestrian"
   ]
  }
 ],
 "applicability": "s is a vehicle and p a pedestrian whose footprint overlaps a crosswalk c lying on highway h (rel.occupies, st.on_way); no traffic-control signal in its stop-and-go operation is in place for c (not drv.control.stop_go_signal_operating(c)); and either (i) p is upon the half of h on which s travels or onto which it turns: p overlaps a lane lp lying on h whose designated direction agrees (dot product of the normalised st.lane_direction vectors at least p.following_heading_tolerance) with that of a lane lying on h which s overlaps, or with that of a lane lying on h into which a lane s overlaps leads (st.lane_connectivity); or p and s overlap one and the same one-way roadway lying on h (st.one_way_roadway), the whole of which is then the half; or (ii) p is approaching from the opposite half so closely as to be in danger: p overlaps a lane lying on h whose direction is opposed (dot product at most the negative of p.following_heading_tolerance) to that of a lane s overlaps or leads into, and s and p approach within p.pedestrian_crossing_conflict_horizon (prim.closest_approach_within) to a closest-approach centre distance below p.pedestrian_crossing_conflict_clearance (prim.closest_approach_distance). The duty does not apply where the case conflict_with_vehicle_on_highway of NRS_484B_287_1b holds with its subject mapped to p.",
 "obligation": "s yields the right-of-way to p at the observation: s is at rest (drv.motion.at_rest, p.halt_speed_tolerance); or s is slowing, its longitudinal acceleration (kin.accel_longitudinal) at most the negative of p.conflict_response_deceleration; or s and p are not in conflict: they do not approach within p.pedestrian_crossing_conflict_horizon (prim.closest_approach_within) or their closest-approach centre distance is at least p.pedestrian_crossing_conflict_clearance (prim.closest_approach_distance). Violated where s moves on, not slowing so, toward a closest approach to p below the clearance within the horizon.",
 "params": [
  "p.halt_speed_tolerance",
  "p.conflict_response_deceleration",
  "p.pedestrian_crossing_conflict_horizon",
  "p.pedestrian_crossing_conflict_clearance",
  "p.following_heading_tolerance"
 ],
 "narrowings": [
  {
   "span": "s5",
   "why": "'the driver' is read through the vehicle's controlled motion: the duty binds the vehicle's conduct whoever or whatever controls it.",
   "kind": "observable_reading",
   "category": "agency"
  },
  {
   "span": "s7",
   "why": "'if need be' is read as a predicted conflict (closest approach within the horizon below the clearance); slowing counts as a deceleration of at least the response deceleration while the conflict lasts.",
   "kind": "reading"
  }
 ],
 "scenarios": [
  {
   "name": "forbid",
   "expected": "violated",
   "narrative": "Unsignalled marked crosswalk c across two-lane highway h; p walks within c on the lane of s's direction; s approaches in that lane at 12 m/s with constant speed, closest approach to p within the horizon at a centre distance below the clearance."
  },
  {
   "name": "permit",
   "expected": "compliant",
   "narrative": "As forbid, but s decelerates and halts short of c until p has left s's half."
  },
  {
   "name": "idle",
   "expected": "not_applicable",
   "narrative": "As forbid, but a pedestrian head directing crossing on c is uncovered, operative and shows walk, so a stop-and-go signal is in operation for c."
  },
  {
   "name": "blind",
   "expected": "unknown",
   "narrative": "As forbid, but whether p's footprint overlaps c or a lane is not recorded.",
   "masked": [
    "rel.occupies"
   ]
  },
  {
   "name": "branch_1",
   "expected": "violated",
   "narrative": "s turns right at an unsignalled intersection from a lane that leads into lane l2 of the cross highway h; p is within the crosswalk across h on the lane of l2's direction; s keeps its turning speed toward a closest approach below the clearance within the horizon."
  },
  {
   "name": "branch_2",
   "expected": "not_applicable",
   "narrative": "As forbid, but a pedestrian overpass is provided at the crossing point, p is on the roadway at that point and s approaches it in conflict: the case conflict_with_vehicle_on_highway of NRS_484B_287_1b holds for p."
  },
  {
   "name": "branch_3",
   "expected": "not_applicable",
   "narrative": "p stands within c on the far half (lanes opposed to s's direction) and s, travelling at 12 m/s, does not approach p within the horizon below the clearance."
  },
  {
   "name": "no_effect_1_target",
   "expected": "not_applicable",
   "narrative": "p crosses h mid-block outside every crosswalk in front of s on a road with no signal: NRS_484B_287_1a applies to p, this node does not (p is in no crosswalk)."
  },
  {
   "name": "no_effect_1_node",
   "expected": "compliant",
   "narrative": "p crosses within an unsignalled crosswalk on s's half while s approaches and halts before it: this node applies; NRS_484B_287_1a does not (p is within a crosswalk)."
  },
  {
   "name": "no_effect_2_complied",
   "expected": "compliant",
   "narrative": "Between two adjacent intersections whose signals operate, p crosses within a marked mid-block crosswalk with no signal of its own, on s's half; s halts before it."
  },
  {
   "name": "no_effect_2_broken",
   "expected": "not_applicable",
   "narrative": "Between the same intersections p crosses outside the marked crosswalk in front of s, which brakes."
  },
  {
   "name": "no_effect_3_complied",
   "expected": "compliant",
   "narrative": "At an unsignalled intersection p crosses along its crosswalk on s's half; s halts before it."
  },
  {
   "name": "no_effect_3_broken",
   "expected": "not_applicable",
   "narrative": "At the same intersection p crosses diagonally through its middle, overlapping no crosswalk, while s approaches and brakes."
  },
  {
   "name": "no_effect_4_target",
   "expected": "not_applicable",
   "narrative": "At an intersection whose operating pedestrian heads authorize diagonal crossing, p crosses diagonally under walk while s waits: NRS_484B_287_1e applies to p, this node does not (signals in operation)."
  },
  {
   "name": "no_effect_4_node",
   "expected": "compliant",
   "narrative": "p crosses within an unsignalled crosswalk on s's half where no device authorizes a diagonal crossing; s halts: this node applies, NRS_484B_287_1e does not."
  },
  {
   "name": "no_effect_5_complied",
   "expected": "compliant",
   "narrative": "p, carrying a white cane (ru.pedestrian_with_white_cane_or_guide_animal), crosses within an unsignalled crosswalk on s's half; s halts before the crosswalk."
  },
  {
   "name": "no_effect_5_broken",
   "expected": "violated",
   "narrative": "As complied, but s drives on at constant speed toward a closest approach to p below the clearance within the horizon."
  },
  {
   "name": "no_effect_6_complied",
   "expected": "compliant",
   "narrative": "p, carrying a white cane, is within an unsignalled crosswalk in s's path ahead on s's half; s comes to a full stop."
  },
  {
   "name": "no_effect_6_broken",
   "expected": "violated",
   "narrative": "As complied, but s does not stop and keeps its speed toward a closest approach below the clearance within the horizon."
  },
  {
   "name": "no_effect_7_complied",
   "expected": "compliant",
   "narrative": "p, carrying a white cane, crosses within an unsignalled crosswalk on s's half; s halts and waits until p is clear."
  },
  {
   "name": "no_effect_7_broken",
   "expected": "violated",
   "narrative": "As complied, but after halting s proceeds at speed while p is still in front of it, toward a closest approach below the clearance within the horizon."
  },
  {
   "name": "no_effect_8_complied",
   "expected": "compliant",
   "narrative": "A school crossing guard governing s's lane directs stop while p crosses within the unsignalled crosswalk on s's half; s halts."
  },
  {
   "name": "no_effect_8_broken",
   "expected": "violated",
   "narrative": "As complied, but s drives on without slowing toward a closest approach to p below the clearance within the horizon."
  },
  {
   "name": "no_effect_9_complied",
   "expected": "compliant",
   "narrative": "After halting at the guard's stop, s stays at rest while p crosses within the unsignalled crosswalk on s's half."
  },
  {
   "name": "no_effect_9_broken",
   "expected": "violated",
   "narrative": "After halting at the guard's stop, s moves off at speed toward p, still on s's half, closest approach below the clearance within the horizon."
  }
 ],
 "literals": [],
 "param_proposals": [
  {
   "name": "p.halt_speed_tolerance",
   "unit": "m/s",
   "value": 0.1,
   "convention": "standstill detection: the largest sampled speed of a standing vehicle, the noise floor of the speed measurement",
   "source": "speed-measurement noise floors of tracked road users"
  },
  {
   "name": "p.conflict_response_deceleration",
   "unit": "m/s^2",
   "value": 1.5,
   "convention": "deceleration showing a response to a conflict: above coasting and engine-braking levels",
   "source": "naturalistic driving studies of braking responses"
  },
  {
   "name": "p.pedestrian_crossing_conflict_horizon",
   "unit": "s",
   "value": 3.0,
   "convention": "time-to-collision horizon of the traffic-conflict technique for a pedestrian crossing in front of a vehicle: an approach to the conflict clearance within it is a danger of a crash",
   "source": "traffic-conflict technique time-to-collision thresholds"
  },
  {
   "name": "p.pedestrian_crossing_conflict_clearance",
   "unit": "m",
   "value": 3.0,
   "convention": "centre distance at closest approach below which a vehicle's body and a pedestrian would touch or nearly touch: about a passenger car's half-length plus a pedestrian's personal space",
   "source": "passenger-car design dimensions and pedestrian personal space"
  },
  {
   "name": "p.following_heading_tolerance",
   "unit": "ratio",
   "value": 0.9,
   "convention": "cosine of the largest heading difference still counted as travelling the same way in one lane",
   "source": "lane-keeping heading deviation in naturalistic driving"
  }
 ],
 "gaps": [],
 "gap_resolutions": [],
 "planned_on": {
  "NRS_484B_287_1a": "da3e4c672694fe4cf39ce1db5072eff3af1fce551c66b8746a6bb85139b6b76c",
  "NRS_484B_287_1b": "9cdc2f342bacd9371987c005717346f609999a38b882562ff164e64d01d6650c",
  "NRS_484B_287_1c": "24ed5d9fcd521941c335f239d449f4a3ce37e2044d35fff1f0e319c4e37278a6",
  "NRS_484B_287_1d": "2376ce05767044d1864f473d1adaa97b6e7769868a79c7b462d2bb7b90b405a4",
  "NRS_484B_287_1e": "84d1eb7897c3b49189427ff49da25b02f47c13fbce424bf4c713d17b8c4d6e38",
  "NRS_484B_290_o1": "35d0c080d16c36a8d251bd176186a714de9aae27603e721778b0d7e967e59ac4",
  "NRS_484B_290_o2": "1e9a970cf2a3ef0376afbebefcd52ac28fd8769c14f8bfbc28e74f321c53f26d",
  "NRS_484B_290_o3": "66248d407ce3bd9a5ea8fa367e89d9397eede3f19b8d33e9776aebc70ce836da",
  "NRS_484B_350_1a": "ea5c6ae44999ada62e395bc701cb8c9793fdd19ffe299075753520667ec395f5",
  "NRS_484B_350_1b": "ff25b7cb5518233cd9e91119447aa19a43b5a42a99fb0831e32a7d96d259d6b7"
 },
 "planned_on_concepts": {
  "drv.control.stop_go_signal_operating": {
   "kind": "formula",
   "args": [
    [
     "r",
     "region",
     []
    ]
   ],
   "params": [],
   "act": null
  },
  "drv.motion.at_rest": {
   "kind": "formula",
   "args": [
    [
     "s",
     "track",
     []
    ]
   ],
   "params": [
    [
     "speed_tolerance",
     "m/s"
    ]
   ],
   "act": null
  }
 }
}


- rule: `/scratch/fsw/portfolios/av/projects/av_alpamayo_reasoning/users/wcong/WorldModelSpec/.worktrees/full221-v4/WorldModelSpec/pipeline/traffic-spec-agent/library/TrafficSpec/Rules/NRS_484B/NRS_484B_283_1a.lean` — `namespace TrafficSpec.Rules.NRS_484B_283_1a`, `def rule : Rule`
- witness: `/scratch/fsw/portfolios/av/projects/av_alpamayo_reasoning/users/wcong/WorldModelSpec/.worktrees/full221-v4/WorldModelSpec/pipeline/traffic-spec-agent/library/TrafficSpecWitness/NRS_484B/NRS_484B_283_1a.lean` — `namespace TrafficSpecWitness.NRS_484B_283_1a`, `def scenarios : List Scenario`
- imports: the rule file imports `TrafficSpec.Core.Language.Rule` only; the witness file imports `TrafficSpec.Rules.NRS_484B.NRS_484B_283_1a` and `TrafficSpec.Core.Evidence.Builders`
- both files exist already, written by the harness from the node (below); they build, and every declaration the gate compares is filled in — your work is the formulas and the scenes

### Formula language (`library/TrafficSpec/Core/Language/Formula.lean`; `Measure` from `Foundations/Time.lean`)
```lean
inductive Arg
  | var (name : String)      -- a bound variable
  | lit (value : String)     -- an enumeration value, spelled as in the ontology
  | nat (n : Nat)

inductive CmpOp
  | lt | le | eq | ge | gt

inductive Measure
  | time | path

inductive Conduct
  /-- The road user at rest. -/
  | halt

inductive Purpose
  /-- The rule states an instruction a traffic-control device governing the road user gives it. -/
  | deviceInstruction
  /-- The rule constrains where, when or how long a road user may stand or be parked. -/
  | standingOrParking

inductive RuleScope
  /-- Every rule. -/
  | every
  /-- The rules whose subject binder's class names the aggregate id. -/
  | subjectClass (aggregate : String)
  /-- The rules whose subject binder's class names the aggregate id, each read with that class not
      required of the road user: their duties bind a road user of another class. -/
  | asClass (aggregate : String)
  /-- The rules that declare the purpose. -/
  | purpose (p : Purpose)
  /-- The rules whose subject binder's class names the aggregate id and that declare the purpose,
      each read with that class not required of the road user. -/
  | asClassPurpose (aggregate : String) (p : Purpose)

mutual
  /-- A quantity. -/
  inductive Term
    | lit (q : Q) (unit : PUnit')                            -- written through a Units constructor
    | param (name : ParamName)                               -- a reading parameter
    | measure (atom : String) (args : List Arg)              -- a measured atom (Option Q or Option Nat)
    | quantity (concept : String) (args : List Arg) (params : List Term)   -- a Q-valued derived concept
    | distanceWhile (subject : String) (φ : Formula)         -- path length over which φ has held continuously
    | sinceRise (φ : Formula)                                -- time elapsed since φ last became true (since the first observation where φ holds from it)
    | headingSince (subject : String) (maxStep : Term) (ψ : Formula)   -- the heading change of subject since ψ last became true
    | aggregate (op : AggOp) (var : String) (φ : Formula) (t : Term)   -- op of t over the road users var of the scene satisfying φ
    | add (a b : Term)
    | sub (a b : Term)
    | mul (a b : Term)
    | div (a b : Term)
    | neg (a : Term)
    | abs (a : Term)
    | cond (φ : Formula) (a b : Term)                        -- a where φ holds, b where it does not
  /-- A three-valued statement about the trace at an instant. -/
  inductive Formula
    | tt
    | ff
    | atom (name : String) (args : List Arg) (params : List Term)   -- a Boolean atom; params for tolerances
    | cmp (lhs : Term) (op : CmpOp) (rhs : Term)
    | asm (id : AsmId)
    | intent (id : IntId) (who target : Arg)                 -- the declaration current here: road user `who` intends `id` at region `target`
    | fact (id : FactId) (subjects : List Arg)               -- the source's declaration here of `id` for its subjects: road users in order, a region
    | same (a b : Arg)                                        -- the two variables denote the same entity
    | not (φ : Formula)
    | and (φ ψ : Formula)
    | or (φ ψ : Formula)
    | implies (φ ψ : Formula)
    | always (φ : Formula)                                    -- from now to the end of the trace
    | eventually (φ : Formula)                                -- φ here or at some later observation, to the end of the trace
    | until (φ ψ : Formula)                                   -- strong until, future
    | since (φ ψ : Formula)                                   -- past mirror of until
    | holdsFor (m : Measure) (d : Term) (subject : String) (φ : Formula)   -- φ at every observation in the window behind
    | within (m : Measure) (d : Term) (subject : String) (φ : Formula)     -- φ at some observation in the window ahead
    | onceWithin (m : Measure) (d : Term) (subject : String) (φ : Formula) -- φ at some observation in the window behind
    | untilWithin (m : Measure) (d : Term) (subject : String) (φ ψ : Formula)   -- ψ at some observation in the window ahead, φ at every one before it
    | atLast (m : Measure) (d : Term) (subject : String) (ψ φ : Formula)   -- φ at the last observation in the window behind at which ψ held
    | count (edge : Formula) (sinceφ : Formula) (op : CmpOp) (n : Nat)   -- rising edges of `edge` since `sinceφ` became true (start of its latest run, the first observation where that run reaches it); `n` is a literal in unit count
    | durationWithin (w : Term) (step : Term) (φ : Formula) (op : CmpOp) (bound : Term)
    | rises (φ : Formula)                                     -- φ here and not at the previous observation
    | definedWhen (pre φ : Formula)                           -- φ where `pre` holds; unknown (undefined) where it does not
    | derived (concept : String) (args : List Arg) (params : List Term)   -- a Boolean derived concept
    | rule (id : String) (map : List (String × String))       -- another rule complied with (not engaged counts as complied)
    | ruleApplies (id : String) (map : List (String × String)) -- another rule engaged (its binders' classes and applicability hold)
    | requiredBy (conduct : Conduct) (who : String)
    | lawful (scope : RuleScope) (who : String)
    | ruleCase (id : String) (name : String) (map : List (String × String))
    | existsUser (var : String) (φ : Formula)                 -- some road user present in the scene
    | forallUser (var : String) (φ : Formula)
    | existsRegion (kind : Arg) (var : String) (φ : Formula)
    | forallRegion (kind : Arg) (var : String) (φ : Formula)
    | existsDevice (kind : Arg) (var : String) (φ : Formula)
    | forallDevice (kind : Arg) (var : String) (φ : Formula)
end
```
Notes. `Arg.var` names a binder or a quantifier variable; `Arg.lit` an enumeration spelling or an
attribute selector (`"x"`, `"y"`, `"width"`, `"length"`, `"lateral"`, `"longitudinal"`, a side);
`Arg.nat` a count. Quantifiers `existsRegion k v φ`/`forallRegion` range over the scene's structures of
kind `k` (an `Arg.lit` spelling, or a concept's literal formal) or of a kind that refines `k`, and the
structures that may be of it where the source cannot tell; `existsDevice`/`forallDevice` over its
devices of a kind, `existsUser`/`forallUser` over its road users, the bound ones included (`same a b`
excludes the subject); the variable is an `Arg.var` inside `φ`. `rises φ` is φ here and not at the
previous observation; `definedWhen pre φ` is undefined (unknown) where `pre` fails; `Term.sinceRise φ`
the seconds since φ last became true; `Term.headingSince x step ψ` the heading change of `x` since ψ last
became true (zero at the onset, unaffected by ψ turning false; `step` is a time parameter bounding the
integration interval, not a window and not a look-back length); `Term.aggregate op v φ t` the min/max/median/count of `t` over the
road users `v` satisfying φ. `Term.cond φ a b` is `a` where φ holds and `b` where it does not; a
comparison over it is decided wherever both selections decide it alike, so a condition that selects
among bounds is written with it. `holdsFor m d s φ`: φ held at every observation in
the window of length `d` (a `Term`, usually `.param`) behind, measured in time or path of subject `s`:
`m = .time` is the last `d` seconds, `m = .path` the last `d` of distance the subject travelled, so a
window the words state as a distance travelled is a `.path` window;
`within` looks ahead; `atLast m d s ψ φ`: φ at the last observation in the window behind at which ψ held
(false where ψ held at no observation of the window). Every window is restricted to the recording: `holdsFor` is false
until its length has elapsed since the first observation (for `m = .path`, until the subject has travelled `d`);
`onceWithin m d s φ`: φ at some observation of the window behind, the window cut at the first observation (false
where φ was not observed there). A witness of a rule that looks back names `window`.
`rule id map` / `ruleApplies id map`: `map` pairs
the composed rule's binder names with this rule's variables. `requiredBy k who` and `lawful scope who` name no
rule: they read the rules of the library (the cases they declare, their verdicts) for the road user `who`.
`ruleCase id name map` reads the case `name` rule `id` declares, mapped like `ruleApplies`: a composition.

### What a formula may not say (`Language/RuleEval.lean`, `Language/Formula.lean`, `Language/Concept.lean`)
The static checks a rule and a concept are held to before any trace, and what Core states a formula may not do with the constructors it restricts:
- `Rule.check`: Every defect a rule has before any trace; empty for a rule the evaluator will never report `malformed` or `unboundVariable` on: an empty id; no binder, or one unnamed or named twice; an assumption, intention or fact read but not declared, or an intention or fact id ill-formed; a fact whose subjects are not one or two distinct bound road users or regions, at most one a region; an operationalization bounded by nothing, or by a name that is no atom, primitive or concept; a name no table knows; an atom, measure, primitive or concept given the wrong number of arguments; an unbound variable, or one of the wrong sort where a track, region or device is read (such a position takes a variable, never a spelling or a number; a literal position takes no variable); a spelling no enumeration decodes; a quantifier kind that is not a spelling; a parameter of an atom or a call, or a window's length, that is not a constant term (a literal, a reading parameter, or arithmetic over them); a heading change's or a sampled duration's step bound that is not a literal or a reading parameter, or a literal one not strictly positive; a sampled duration compared by anything but `gt`, or whose bound is not a constant term; a declared intention read ahead of the judged observation; a declared intention read of a road user other than the subject (the first binder, where no quantifier hides it), in an `intent` leaf, through a composed rule that reads one with its subject mapped elsewhere, or by a rule-set operator naming another road user over a library a rule of which reads one; the distance travelled since the trace began read inside a search into the past; a composed rule not in the set, or a map that names a variable not bound to a track, misses one of its binders or names one it does not have; an id beginning with `#`; a rule-set operator whose road user is not a bound track; a case that reads a rule-set operator or a case, is unnamed, ill-named or named twice; a case requiring a conduct declared by a rule that uses a rule-set operator (it would be in no set); a permission whose obligation is not `tt`, that permits nothing or requires something; a class that reads a rule-set operator or a case; a case read of a rule that declares no such case; a purpose declared twice. `regions` names variables the caller binds to regions: the region formals of a concept's instance, which alone may then have no binder.
- `Concept.check`: Every defect a concept has before any trace: an empty id; a formal or a parameter named twice; a parameter named as a reading's, or a body parameter that is no formal parameter; a literal formal that admits no value; a composed rule, a rule-set operator, a declared intention or a declared fact in the body (a concept reads none of them); a referenced concept unknown, or a reference cycle; and, on every admissible instantiation of its literal formals with its calls expanded, every defect `Rule.check` finds in a formula and a call whose arguments do not fit the callee's formals.
- `Term.headingSince`: The signed heading change (degrees, left positive) of `subject`, integrated from its yaw rate, since ψ last became true: from the latest observation at which ψ rose definitely (false at the observation before, true there), or from the first observation where ψ has been true from it (no onset asserted there), counted from zero at that observation. ψ turning false does not end it, nor does a stop; only the next definite rise of ψ starts it again. Unknown where an unknown value of ψ could hide the start, where ψ has held at no observation so far (`undefined`), where an interval between consecutive observations from the one before the start onwards is longer than `maxStep`, or where a yaw rate since the start is missing. `maxStep` is a literal or a reading parameter, a time, strictly positive: the sampling standard of the integration, not a window and not a bound on how far back the onset may lie.
- `Term.div`: `a / b`, unknown wherever `b` is zero. Its divisor reads no measured atom: a measurement can be zero (a straight way's curvature, a halted road user's speed), so a bound on a ratio is written as a bound on a product (a ratio below a bound is the dividend below the bound times the divisor).
- `Formula.durationWithin`: The time φ held in the window of length `w` behind the judged observation, as the trace's samples show it, compared by `op` with `bound`. Observation `k` stands for the interval since the observation before it (the first observation for nothing): that interval counts as held where φ is true at `k` and the interval is at most `step`, as not held where φ is false at `k` and the interval is at most `step`, and as either where φ is unknown at `k` or the interval is longer than `step`; the part of the window before the first observation counts as not held. True where every such reading satisfies the comparison, false where none does, unknown otherwise (`samplingGap`, φ's reasons). `w`, `step` and `bound` are times; `step` is a literal or a reading parameter, strictly positive: the longest interval taken as one sample, not evidence that no observation is missing. Every verdict that reads it, directly or through another rule, is marked `sampled_duration`.
- `Formula.requiredBy`: Some rule of the library requires `conduct` of road user `who` here: a case of that rule requiring that conduct holds (its binders' classes, its applicability and the case's situation), with `who` its subject and its other binders any other road users of the scene, pairwise distinct. The library is the run's rules that are no surrogate and use no `requiredBy` or `lawful`, themselves or through a rule they compose. False where no such case holds; unknown where the library declares no case requiring `conduct`, where the run declares the set incomplete, or where a case that could hold is unknown.
- `Formula.lawful`: Road user `who` complies here with every rule of `scope` engaged for it: each rule's verdict here, with `who` its subject and its other binders any other road users of the scene, pairwise distinct, is compliant or not applicable. The scope is drawn from the run's rules that are no surrogate and no permission, those that read `lawful` themselves included: their verdicts are the least fixed point, so a verdict that depends on itself stays unknown. Never true where that is not known: unknown where the scope holds no rule, where the run declares the scope incomplete, or where such a verdict is unknown.
- `Formula.ruleCase`: The case `name` that rule `id` declares holds (its binders' classes, its applicability and the case's situation), its binders mapped as for `ruleApplies`: the specific situation a rule provides for, read where another rule's words except it.
- `ArgSort.literal`: A literal formal is read only where a spelling is expected: the kind of a quantifier, or a literal argument of an atom or a primitive. No operator compares it with a spelling (`same` compares two bound variables), so a body decides alike for every value except through such a reading; notions that differ only by the value are separate concepts.

### The `Rule`, `Binder`, `Operationalization` and `Scenario` values (`Language/Rule.lean`, `Vocab/Params.lean`, `Evidence/Builders.lean`)
```lean
structure Binder where
  name : String
  cls : Formula

inductive CaseKind
  | requires (conduct : Conduct)
  | permits

structure RuleCase where
  name : String
  kind : CaseKind
  shown : Formula
  when : Formula := .tt

structure Rule where
  id : String                                   -- the node id, derived from the law id
  laws : List String                            -- the corpus ids this rule formalizes
  binders : List Binder
  applicability : Formula
  obligation : Formula
  cases : List RuleCase := []                       -- the situations it provides for, under its applicability
  permission : Bool := false                    -- it only permits: its obligation is `tt`
  purposes : List Purpose := []                 -- what it is for, the members of a `lawful` scope by purpose
  assumptions : List AsmId := []
  intentions : List IntId := []                 -- the declared intentions its formulas read
  facts : List FactId := []                     -- the declared facts its formulas read
  operationalizations : List Operationalization := []
  residues : List String := []                  -- what the text says and the rule does not capture
  narrowings : List Narrowing := []             -- readings the coder chose on carried spans
  surrogate : Bool := false
  abstractions : List String := []              -- the approved abstractions it uses: partial coverage

structure Operationalization where
  standard : String            -- the clause's words for the standard
  concepts : List String       -- the `drv.*` and atom ids that bound it (one standard may pair several)
  params : List ParamName      -- the parameters the bound uses
  convention : String          -- where the values come from
  surrogate : Bool := false    -- true when the standard is the whole duty

inductive Verdict
  | violated
  | compliant
  | notApplicable
  | unknown (why : List UnknownReason)

structure Scenario where
  name : String
  rule : String
  trace : Trace
  reading : Reading
  manifest : Manifest
  grounding : List (String × TrackId)
  regions : List (String × RegionId) := []   -- an instance's region formals, each a region of the trace
  expected : Verdict
  window : Option (Timestamp × Timestamp) := none
  boundary : String := ""
  setMembers : List Rule := []                -- the rules the rule-set operators range over here
```
`AsmId` and `ParamName` are `String`. A witness's `expected` is `.violated`, `.compliant`, `.notApplicable`
or `.unknown []` (compared by tag). `grounding` maps binder names to track ids; `window` is a closed range
of timestamps (milliseconds). `boundary` is set only on a scenario the plan declares a history boundary for:
it names the history or continuation of an event its trace lacks, and the witness is held to its expected
verdict like any other.
`setMembers` holds the rules a `requiredBy` or `lawful` of the rule ranges over in that witness, written in
the witness file as small rules of their own (binders, applicability, obligation, cases): the library is
never read by a witness, so its verdict does not change as the library grows.

### Concepts (`Language/Concept.lean`): the `Concept` a concept file declares, the `Instance` its witnesses build
```lean
inductive ArgSort
  | track
  | region
  | literal (values : List String)
  | nat

structure ConceptParam where
  name : ParamName
  unit : PUnit'

inductive ConceptBody
  | formula (φ : Formula)
  | quantity (t : Term)

structure Concept where
  id : String                          -- drv.<family>.<name>
  contract : String
  definition : Option String := none   -- the corpus definition the contract quotes, when it has one
  args : List (String × ArgSort)
  params : List ConceptParam
  body : ConceptBody
  residues : List String := []
  narrowings : List Narrowing := []
  supersedes : Option String := none

structure Instance where
  name : String
  concept : String                          -- the concept id
  literals : List (String × String) := []   -- literal formal ↦ spelling
  nats : List (String × Nat) := []
  params : List (String × Term) := []       -- formal parameter ↦ a constant term
  bounds : Option (Term × Term) := none     -- a quantity: the value lies in [lo, hi]
```
A rule calls a concept by its Lean name (the id with `.` → `_`): `.derived "drv_<family>_<name>" args params`
for a formula concept, `Term.quantity "drv_<family>_<name>" args params` for a quantity; `args` fill the
formals in order (a track formal takes a variable bound to a road user, a region formal a variable bound
to a region — the one the caller singles out, bound by its own region quantifier — a literal formal a
spelling among its values, a nat a count; each variable's innermost binding decides its sort, and the
gate checks every call against these sorts), `params` fill the formal parameters in order with constant
terms (`.param "p.…"` of the reading,
or a declared literal). Inside a concept's body every `.var` is a formal or bound in the body and every
`.param` is a formal parameter: a body never names a reading parameter. The call is expanded before
evaluation, so its atoms count as the caller's.

A caller states a condition on what a concept denotes only through what the concept exposes: the
road users and regions it passes as formals, and the parameters it fills. It cannot restrict a road
user, a region or a device that the body binds itself. Where the contract leaves a condition on such
a bound object to the caller (the class of the road users counted, the kind of a region the body
finds, the motion of the others), the concept exposes the object as a formal, or the quantifier or
count moves to the caller and the concept states the relation for one bound object. A concept whose
contract itself states the full range of its quantifier (every road user of the scene, whatever its
class; every region of a kind the body names) keeps its quantifier and any class condition the
contract states. A quantifier moved to the caller keeps its scope and its order relative to the
other quantifiers, the logical operators and the time operators the contract states: the concept
states the relation at one observation; what the contract puts around the quantifier ("at every
observation of the window, some road user") stays around the caller's quantifier, and what it puts
inside ("one road user, at every observation of the window") stays inside; the caller's bound
variable takes a name no other binder of the formula uses. A literal formal admits only the
spellings of Core's enumerations, never an aggregate id. When a member's class is left to the
calling law, that law states the class of an exposed track with its own admitted aggregate.

### Concept catalogue (accepted concepts; call by Lean name = id with `.` → `_`)
| id | kind | contract | definition | args | params | reads | calls |
|---|---|---|---|---|---|---|---|
| `drv.control.stop_go_signal_operating` | formula | At the observation, a traffic-control signal in its stop-and-go operation is in place for the region r: a signal head "by which traffic is alternately directed to stop or proceed" is associated with r and is showing that cycle. It holds where some traffic signal head (dev.traffic_signal) that is uncovered, is not inoperative (dev.inoperative) and displays an indication of the stop-and-go cycle (circular_green, circular_yellow, circular_red, or a green_arrow, yellow_arrow, red_arrow or flashing_yellow_arrow of any direction) governs r (dev.governs), governs a carrier that enters r (st.lane_enters), or governs a carrier whose entrance r marks (st.entrance_of); or where such a traffic signal head, or a pedestrian signal head (dev.pedestrian_signal) displaying walk, dont_walk_flashing or dont_walk_steady, directs crossing on r (dev.governs_crossing). It fails where every head so associated with r shows only flashing_red, flashing_yellow or dark, or is covered or inoperative, and where no head is so associated with r, provided what each head of the scene governs and directs, each carrier's entry and each entrance mark are observed. It is unknown where such an association, or the state of an associated head, is unobserved and could change the answer. Not denoted: which indication a given road user faces or whether it complies; a stop sign, a yield sign, a lane control signal, a railway signal or gate, or a speed limit beacon; a head associated only with another region of the scene; and who installed or operates the head. | DEF-NRS-484A-290 | r:region |  | dev.governs, dev.governs_crossing, dev.inoperative, dev.pedestrian_signal, dev.traffic_signal, st.entrance_of, st.intersection, st.lane_enters, st.travel_region | no concept |
| `drv.motion.at_rest` | formula | The road user is at rest at the observation: "complete cessation from movement", observed on the sampled speed. It holds where the road user's speed (kin.speed, m/s) is at most the tolerance speed_tolerance, a magnitude that stands only for the source's speed resolution, so that measurement noise on a standing body still reads as at rest; it fails where the speed exceeds that tolerance, and it is unknown where the speed is not observed. It states the observation only: not how long the road user has been at rest, not where it is, not why it halted, and not whether its engine runs, its parking brake is set or its brake lamps are lit. | DEF-NRS-484A-255 | s:track | speed_tolerance (m/s) | kin.speed | no concept |

### Atom ids (`Vocab/Ontology/Ids.lean`; a manifest, a claim and `Build.manifest` use the id, a formula uses the Lean name = id with `.` → `_`)
`ru.motor_vehicle`, `ru.motorcycle`, `ru.trimobile`, `ru.moped`, `ru.bus`, `ru.transit_bus`, `ru.school_bus`, `ru.taxicab`, `ru.tour_or_shuttle_bus`, `ru.limousine`, `ru.truck`, `ru.commercial_motor_vehicle`, `ru.trailer`, `ru.vehicle_combination`, `ru.bicycle`, `ru.electric_bicycle`, `ru.electric_scooter`, `ru.pedestrian`, `ru.pedestrian_with_white_cane_or_guide_animal`, `ru.child`, `ru.emergency_vehicle`, `ru.fire_apparatus`, `ru.official_vehicle`, `ru.tow_car`, `ru.rail_vehicle`, `ru.occupant_count`, `ru.unladen_mass`, `ru.disabled`, `ru.rider_posture`, `ru.subject`, `ru.aggregate`, `kin.time`, `kin.position`, `kin.heading`, `kin.velocity`, `kin.speed`, `kin.accel_longitudinal`, `kin.yaw_rate`, `kin.extent`, `kin.steer_angle`, `kin.path_length`, `kin.engine_running`, `kin.parking_brake`, `kin.gear`, `kin.throttle`, `kin.service_brake`, `st.highway`, `st.travel_region`, `st.roadway`, `st.lane`, `st.lane_direction`, `st.lane_adjacency`, `st.lane_connectivity`, `st.lane_enters`, `st.on_way`, `st.entrance_of`, `st.lane_marking`, `st.centre_line`, `st.road_edge`, `st.shoulder`, `st.sidewalk`, `st.median_or_divider`, `st.one_way_roadway`, `st.intersection`, `st.crosswalk`, `st.stop_line`, `st.driveway_or_alley_entrance`, `st.alley`, `st.curvature`, `st.grade`, `st.crest`, `st.sight_distance`, `st.sight_along_way`, `st.railway_crossing`, `st.railway_track`, `st.controlled_access`, `st.elevated_structure`, `st.bicycle_lane_or_path`, `st.reserved_lane`, `st.centre_turn_lane`, `st.turn_lane`, `st.ramp_lane`, `st.parking_space`, `st.curb_zone`, `st.transit_stop`, `st.safety_zone`, `st.pedestrian_grade_separation`, `st.fire_hydrant`, `st.fire_station_entrance`, `st.roundabout`, `st.lane_width`, `st.region_geometry`, `st.obstruction`, `st.impassable_section`, `rel.occupies`, `dev.traffic_signal`, `dev.pedestrian_signal`, `dev.lane_control_signal`, `dev.speed_limit_beacon`, `dev.crossing_warning_signal`, `dev.stop_sign`, `dev.yield_sign`, `dev.speed_limit_sign`, `dev.regulatory_sign`, `dev.zone_sign`, `dev.railway_signal_or_gate`, `dev.temporary_traffic_control`, `dev.human_direction`, `dev.governs`, `dev.governs_sidewalk`, `dev.governs_parking_space`, `dev.governs_crossing`, `dev.position`, `dev.inoperative`, `sig.turn_indicator`, `sig.brake_lamp`, `sig.hazard`, `sig.headlamp`, `sig.position_lamp`, `sig.compression_brake`, `sig.warning_lamp`, `sig.siren`, `sig.horn`, `sig.hand_signal`, `sig.door_open`, `env.darkness`, `env.precipitation`, `env.wet_road`, `env.ice_or_snow`, `env.visibility`, `env.civil_time`, `rel.centre_distance`, `rel.surface_gap`, `rel.ahead_behind_in_lane`, `rel.longitudinal_overlap`, `rel.oncoming`, `rel.same_direction`, `rel.bearing`, `rel.contact`, `rel.visible`

Names a formula may use in `Formula.atom` (`Semantics.boolAtomNames`):
```
"ru_subject", "ru_aggregate", "ru_rider_posture", "ru_rider_posture_on_seat", "ru_rider_posture_standing_on_deck",
    "ru_rider_posture_holding_another_vehicle", "ru_rider_posture_stunt", "ru_emergency_vehicle_kind",
    "ru_official_vehicle_kind", "ru_disabled", "kin_engine_running", "kin_parking_brake",
    "st_road_edge_paved", "st_shoulder_paved", "st_median_or_divider_opening",
    "st_crosswalk_marked", "st_reserved_lane_class", "st_turn_lane_side", "st_parking_space_designation", "st_parking_space_angle_marking",
    "st_curb_zone_kind", "st_curb_zone_colour", "st_obstruction_kind", "st_obstruction_protected", "st_driveway_or_alley_entrance_kind",
    "st_driveway_or_alley_entrance_private", "st_railway_track_kind", "st_railway_crossing_kind", "st_stop_line_marked_by",
    "st_lane_adjacency", "st_lane_adjacency_left", "st_lane_adjacency_right", "st_lane_connectivity", "st_lane_enters", "st_on_way",
    "st_entrance_of", "st_lane_marking", "st_lane_marking_left", "st_lane_marking_right",
    "rel_occupies", "dev_traffic_signal_shows", "dev_traffic_signal_uncovered", "dev_traffic_signal_mounting", "dev_pedestrian_signal_state",
    "dev_pedestrian_signal_countdown", "dev_lane_control_signal_state", "dev_speed_limit_beacon_flashing",
    "dev_crossing_warning_signal_active", "dev_speed_limit_sign_kind", "dev_regulatory_sign_code", "dev_regulatory_sign_legend_angle_stated",
    "dev_zone_sign_kind", "dev_zone_sign_end", "dev_railway_signal_or_gate_lights",
    "dev_railway_signal_or_gate_gate", "dev_railway_signal_or_gate_bell", "dev_human_direction_role",
    "dev_human_direction_indication", "dev_governs", "dev_governs_sidewalk",
    "dev_governs_parking_space", "dev_governs_crossing", "dev_inoperative",
    "sig_turn_indicator", "sig_brake_lamp", "sig_hazard", "sig_headlamp", "sig_position_lamp",
    "sig_warning_lamp", "sig_siren", "sig_horn", "sig_hand_signal",
    "sig_door_open", "sig_compression_brake", "env_darkness", "env_precipitation", "env_wet_road",
    "env_ice_or_snow", "rel_ahead_behind_in_lane", "rel_ahead_in_lane", "rel_behind_in_lane", "rel_oncoming",
    "rel_same_direction", "rel_bearing", "rel_contact", "rel_contact_structure", "rel_visible"
```
Names a formula may use in `Term.measure` (`Semantics.measureNames`):
```
"kin_time", "kin_position", "kin_heading", "kin_velocity", "kin_speed", "kin_accel_longitudinal",
    "kin_yaw_rate", "kin_extent", "kin_steer_angle", "kin_path_length", "kin_gear", "kin_throttle", "kin_service_brake", "ru_occupant_count", "ru_unladen_mass",
    "ru_rider_posture_hands_on_controls", "ru_electric_bicycle_class", "st_lane_direction", "st_lane_adjacency",
    "st_lane_adjacency_ordinal", "st_lane_adjacency_count", "st_lane_width", "st_curvature", "st_grade",
    "st_sight_distance", "st_sight_along_way", "st_parking_space_angle", "st_parking_space_axis", "st_region_geometry",
    "st_region_geometry_distance", "dev_position", "dev_speed_limit_sign_value", "dev_regulatory_sign_legend_angle",
    "dev_zone_sign_duration_limit", "env_visibility", "env_civil_time",
    "rel_centre_distance", "rel_surface_gap", "rel_longitudinal_overlap", "rel_bearing"
```
Argument kinds per position (`Semantics.atomArgSorts`; `none` marks a literal position such as a side or a selector):
```lean
def atomArgSorts (name : String) : Option (List (Option EntityKind)) :=
  let t := some EntityKind.track; let r := some EntityKind.region; let d := some EntityKind.device
  match name with
  | "rel_occupies" => some [t, r]
  | "ru_aggregate" => some [t, none]
  | "dev_governs" | "dev_governs_sidewalk" | "dev_governs_parking_space" | "dev_governs_crossing" => some [d, r]
  | "st_region_geometry_distance" | "st_sight_along_way" => some [t, r]
  | "st_curvature" | "st_grade" => some [t]
  | "st_lane_adjacency" => some [r, none, r]
  | "st_lane_adjacency_left" | "st_lane_adjacency_right" | "st_lane_connectivity" | "st_lane_enters" | "st_on_way"
  | "st_entrance_of" => some [r, r]
  | "st_lane_marking" => some [r, none, none, none]
  | "sig_warning_lamp" => some [t, none, none, none]
  | "rel_oncoming" | "rel_same_direction" | "rel_ahead_behind_in_lane" | "rel_ahead_in_lane"
  | "rel_behind_in_lane" | "rel_contact" | "rel_visible" | "rel_centre_distance" | "rel_longitudinal_overlap" => some [t, t]
  | "rel_surface_gap" | "rel_bearing" => some [t, t, none]
  | "rel_contact_structure" => some [t, r]
  | n =>
    if !knowsAtom n then none
    else if n.startsWith "env_" || n == "kin_time" then some []
    else if n.startsWith "ru_" || n.startsWith "kin_" || n.startsWith "sig_" then some [t, none, none]
    else if n.startsWith "st_" then some [r, none, none]
    else if n.startsWith "dev_" then some [d, none, none]
    else none

```

### Atom accessors (`Vocab/Atoms.lean`): the name a formula uses, its arguments, and the scene field it reads
```lean
def ru_aggregate (s : Scene) (x : TrackId) (members : List RoadUserClass) : Option Bool :=  -- (body continues in Vocab/Atoms.lean)
def kin_position (s : Scene) (x : TrackId) : Option Vec := (s.user x).bind (·.kin.position)
def kin_velocity (s : Scene) (x : TrackId) : Option Vec := (s.user x).bind (·.kin.velocity)
def kin_speed (s : Scene) (x : TrackId) : Option Q := (s.user x).bind (·.kin.speed)
def kin_accel_longitudinal (s : Scene) (x : TrackId) : Option Q := (s.user x).bind (·.kin.accelLongitudinal)
def isKind (s : Scene) (r : RegionId) (k : StructureKind) : Option Bool :=  -- (body continues in Vocab/Atoms.lean)
def st_highway (s : Scene) (r : RegionId) : Option Bool := isKind s r .highway
def st_travel_region (s : Scene) (r : RegionId) : Option Bool := isKind s r .travelRegion
def st_lane (s : Scene) (r : RegionId) : Option Bool := isKind s r .lane
def st_lane_direction (s : Scene) (r : RegionId) : Option Vec := (s.structure? r).bind (·.lane) |>.bind (·.direction)
def st_lane_connectivity (s : Scene) (r : RegionId) : Option (List RegionId) := (st_lane_adjacency s r).bind (·.leadsTo)
def st_lane_not_beside (s : Scene) (r r' : RegionId) : Bool :=  -- (body continues in Vocab/Atoms.lean)
def st_lane_left_of (s : Scene) (r r' : RegionId) : Option Bool :=  -- (body continues in Vocab/Atoms.lean)
def st_lane_right_of (s : Scene) (r r' : RegionId) : Option Bool :=  -- (body continues in Vocab/Atoms.lean)
def st_lane_enters (s : Scene) (r : RegionId) : Option (Option RegionId) := (st_lane_adjacency s r).bind (·.entrance)
def st_on_way (s : Scene) (r : RegionId) : Option (List RegionId) := (s.structure? r).bind (·.ways)
def st_entrance_of (s : Scene) (l a : RegionId) : Option Bool :=  -- (body continues in Vocab/Atoms.lean)
def st_one_way_roadway (s : Scene) (r : RegionId) : Option Bool := isKind s r .oneWayRoadway
def st_intersection (s : Scene) (r : RegionId) : Option Bool := isKind s r .intersection
def st_crosswalk (s : Scene) (r : RegionId) : Option Bool := isKind s r .crosswalk
def st_crosswalk_marked (s : Scene) (r : RegionId) : Option Bool := (s.structure? r).bind (·.marked)
def footprint (s : Scene) (x : TrackId) : Option (List Vec) := do
def regionsOfKind (s : Scene) (k : StructureKind) : List RegionId :=  -- (body continues in Vocab/Atoms.lean)
def regionCandidates (s : Scene) (k : StructureKind) : List RegionId :=  -- (body continues in Vocab/Atoms.lean)
def rel_occupies (s : Scene) (x : TrackId) (r : RegionId) : Option Bool :=  -- (body continues in Vocab/Atoms.lean)
def rel_occupies_regions (s : Scene) (x : TrackId) : Option (List RegionId) :=  -- (body continues in Vocab/Atoms.lean)
def devKind (s : Scene) (d : DeviceId) (k : DeviceKind) : Option Bool :=  -- (body continues in Vocab/Atoms.lean)
def dev_traffic_signal (s : Scene) (d : DeviceId) : Option Bool := devKind s d .trafficSignal
def dev_traffic_signal_indications (s : Scene) (d : DeviceId) : Option (List SignalIndication) := (s.device d).bind (·.indications)
def dev_traffic_signal_shows (s : Scene) (d : DeviceId) (i : SignalIndication) : Option Bool :=  -- (body continues in Vocab/Atoms.lean)
def dev_traffic_signal_uncovered (s : Scene) (d : DeviceId) : Option Bool := (s.device d).bind (·.uncovered)
def dev_traffic_signal_mounting (s : Scene) (d : DeviceId) : Option SignalMounting := (s.device d).bind (·.mounting)
def dev_pedestrian_signal (s : Scene) (d : DeviceId) : Option Bool := devKind s d .pedestrianSignal
def dev_pedestrian_signal_state (s : Scene) (d : DeviceId) : Option PedSignalState := (s.device d).bind (·.pedState)
def dev_pedestrian_signal_countdown (s : Scene) (d : DeviceId) : Option Bool := (s.device d).bind (·.countdown)
def dev_governs (s : Scene) (d : DeviceId) (r : RegionId) : Option Bool :=  -- (body continues in Vocab/Atoms.lean)
def dev_governs_regions (s : Scene) (d : DeviceId) : Option (List RegionId) :=  -- (body continues in Vocab/Atoms.lean)
def dev_governs_crossing (s : Scene) (d : DeviceId) (r : RegionId) : Option Bool :=  -- (body continues in Vocab/Atoms.lean)
def dev_inoperative (s : Scene) (d : DeviceId) : Option Bool := (s.device d).bind (·.inoperative)
def devicesOfKind (s : Scene) (k : DeviceKind) : List DeviceId :=  -- (body continues in Vocab/Atoms.lean)
def deviceCandidates (s : Scene) (k : DeviceKind) : List DeviceId :=  -- (body continues in Vocab/Atoms.lean)
```

(The accessor and primitive tables are cut to what the record claims and what its concepts read; every other name is off limits for this task, and the whole tables are in the files named.)

### Primitives (`Vocab/Primitives.lean`): Lean signature (the parameters after the tracks are the formula's `params`, in order), contract, formula arity
```lean
def prim_closest_approach_within (c : Ctx) (a b : TrackId) (horizon : Q) : Array R
    -- The centres approach each other within the horizon.
    -- formula form: args [a, b] params [h]
def prim_closest_approach_distance (c : Ctx) (a b : TrackId) (horizon : Q) : Array QR
    -- The centre distance at closest approach; undefined when the centres do not approach within the horizon.
    -- formula form: args [a, b] params [h]
```
Argument kinds (`Primitives.argSorts`):
```lean
def argSorts (name : String) : Option (List (Option EntityKind)) :=
  let t := some EntityKind.track
  match name with
  | "prim_heading_change" => some [t]
  | "prim_closest_approach_within" | "prim_closest_approach_time" | "prim_closest_approach_distance" => some [t, t]
  | "prim_conditions_hold" => some [some EntityKind.device, t]
  | "prim_region_lateral_offset" => some [t, some EntityKind.region]
  | "prim_region_offset_along" => some [t, some EntityKind.region, some EntityKind.region]
  | "prim_region_gap_along" => some [t, some EntityKind.region, some EntityKind.region]
  | _ => none

```
A Boolean primitive is `.derived "prim_x" args params`; a `QR`-valued one is `Term.quantity "prim_x" args params`.

### Enumeration spellings (`Vocab/Ontology/*.lean`): `Arg.lit` spelling → Lean constructor (the spelling for `existsRegion (.lit "kind")` and literal arguments, the constructor for `Build.*` and class lists)
- `DeviceKind`: `traffic_signal`→`.trafficSignal`, `pedestrian_signal`→`.pedestrianSignal`, `lane_control_signal`→`.laneControlSignal`, `speed_limit_beacon`→`.speedLimitBeacon`, `crossing_warning_signal`→`.crossingWarningSignal`, `stop_sign`→`.stopSign`, `yield_sign`→`.yieldSign`, `speed_limit_sign`→`.speedLimitSign`, `regulatory_sign`→`.regulatorySign`, `zone_sign`→`.zoneSign`, `railway_signal_or_gate`→`.railwaySignalOrGate`, `temporary_traffic_control`→`.temporaryTrafficControl`, `human_direction`→`.humanDirection`
- `ArrowDir`: `left`→`.left`, `right`→`.right`, `straight`→`.straight`, `u_turn`→`.uTurn`
- `SignalIndication`: `circular_green`→`.circularGreen`, `circular_yellow`→`.circularYellow`, `circular_red`→`.circularRed`, `flashing_red`→`.flashingRed`, `flashing_yellow`→`.flashingYellow`, `dark`→`.dark`, `unknown`→`.unknown`, `green_arrow(<ArrowDir>)`→`.greenArrow`, `yellow_arrow(<ArrowDir>)`→`.yellowArrow`, `red_arrow(<ArrowDir>)`→`.redArrow`, `flashing_yellow_arrow(<ArrowDir>)`→`.flashingYellowArrow`
- `SignalMounting`: `roadside`→`.roadside`, `overhead`→`.overhead`
- `PedSignalState`: `walk`→`.walk`, `dont_walk_flashing`→`.dontWalkFlashing`, `dont_walk_steady`→`.dontWalkSteady`, `dark`→`.dark`
- `LaneControlState`: `green_down_arrow`→`.greenDownArrow`, `red_x`→`.redX`, `yellow_x`→`.yellowX`, `dark`→`.dark`, `yellow_arrow(<ArrowDir>)`→`.yellowArrow`
- `SpeedSignKind`: `maximum`→`.maximum`, `minimum`→`.minimum`, `structure_maximum`→`.structureMaximum`, `zone`→`.zone`
- `SignCode`: `no_left_turn`→`.noLeftTurn`, `no_right_turn`→`.noRightTurn`, `no_u_turn`→`.noUTurn`, `no_straight`→`.noStraight`, `one_way`→`.oneWay`, `keep_right`→`.keepRight`, `do_not_enter`→`.doNotEnter`, `wrong_way`→`.wrongWay`, `no_stopping`→`.noStopping`, `no_standing`→`.noStanding`, `no_parking`→`.noParking`, `angle_parking`→`.angleParking`, `right_turn_only`→`.rightTurnOnly`, `entrance`→`.entrance`, `exit`→`.exit`, `closed_to_traffic`→`.closedToTraffic`, `exempt_crossing`→`.exemptCrossing`, `abandoned_crossing`→`.abandonedCrossing`, `shoulder_use_permitted`→`.shoulderUsePermitted`, `bicycles_prohibited`→`.bicyclesProhibited`, `bicycle_ebike_escooter_prohibited`→`.bicycleEbikeEscooterProhibited`, `pedestrians_prohibited`→`.pedestriansProhibited`, `nonmotorized_prohibited`→`.nonmotorizedProhibited`, `motor_vehicles_prohibited`→`.motorVehiclesProhibited`, `truck_route`→`.truckRoute`, `no_trucks`→`.noTrucks`, `lamps_on`→`.lampsOn`, `parking_permitted`→`.parkingPermitted`
- `ZoneKind`: `school`→`.school`, `school_crossing`→`.schoolCrossing`, `pedestrian_safety`→`.pedestrianSafety`, `temporary_traffic_control`→`.temporaryTrafficControl`, `no_passing`→`.noPassing`, `high_occupancy_lane`→`.highOccupancyLane`, `heavy_vehicle_lane`→`.heavyVehicleLane`, `speed_zone`→`.speedZone`, `narrow_highway`→`.narrowHighway`, `hazardous_place`→`.hazardousPlace`, `parking_restricted`→`.parkingRestricted`, `trail`→`.trail`
- `RailLights`: `flashing`→`.flashing`, `dark`→`.dark`
- `GateState`: `up`→`.up`, `lowering`→`.lowering`, `down`→`.down`, `raising`→`.raising`, `none`→`.none`
- `HumanRole`: `police_officer`→`.policeOfficer`, `flagger`→`.flagger`, `school_crossing_guard`→`.schoolCrossingGuard`, `railroad_flagger`→`.railroadFlagger`, `fire_official`→`.fireOfficial`
- `HumanIndication`: `stop`→`.stop`, `proceed`→`.proceed`, `slow`→`.slow`, `turn(<ArrowDir>)`→`.turn`
- `RoadUserClass`: `motor_vehicle`→`.motorVehicle`, `motorcycle`→`.motorcycle`, `trimobile`→`.trimobile`, `moped`→`.moped`, `bus`→`.bus`, `transit_bus`→`.transitBus`, `school_bus`→`.schoolBus`, `taxicab`→`.taxicab`, `tour_or_shuttle_bus`→`.tourOrShuttleBus`, `limousine`→`.limousine`, `truck`→`.truck`, `commercial_motor_vehicle`→`.commercialMotorVehicle`, `trailer`→`.trailer`, `vehicle_combination`→`.vehicleCombination`, `bicycle`→`.bicycle`, `electric_bicycle`→`.electricBicycle`, `electric_scooter`→`.electricScooter`, `pedestrian`→`.pedestrian`, `pedestrian_with_white_cane_or_guide_animal`→`.pedestrianWithWhiteCaneOrGuideAnimal`, `child`→`.child`, `emergency_vehicle`→`.emergencyVehicle`, `fire_apparatus`→`.fireApparatus`, `official_vehicle`→`.officialVehicle`, `tow_car`→`.towCar`, `rail_vehicle`→`.railVehicle`
- `EmergencyKind`: `police`→`.police`, `fire`→`.fire`, `ambulance`→`.ambulance`, `other`→`.other`
- `OfficialKind`: `tow`→`.tow`, `utility`→`.utility`, `highway_maintenance`→`.highwayMaintenance`, `incident_management`→`.incidentManagement`, `regulatory_agency`→`.regulatoryAgency`, `coroner`→`.coroner`, `armored_car`→`.armoredCar`, `municipal`→`.municipal`, `postal`→`.postal`, `other`→`.other`
- `TurnIndicatorState`: `off`→`.off`, `left`→`.left`, `right`→`.right`, `both`→`.both`
- `HeadlampState`: `off`→`.off`, `low_beam`→`.lowBeam`, `high_beam`→`.highBeam`
- `LampColour`: `red`→`.red`, `blue`→`.blue`, `amber`→`.amber`, `white`→`.white`
- `LampMode`: `flashing`→`.flashing`, `rotating`→`.rotating`, `steady`→`.steady`
- `Facing`: `front`→`.front`, `rear`→`.rear`, `side`→`.side`
- `HandSignal`: `no_signal`→`.noSignal`, `left`→`.left`, `right`→`.right`, `stop_or_slow`→`.stopOrSlow`, `re_enter`→`.reEnter`
- `DoorSide`: `traffic`→`.traffic`, `curb`→`.curb`
- `StructureKind`: `highway`→`.highway`, `travel_region`→`.travelRegion`, `roadway`→`.roadway`, `lane`→`.lane`, `centre_line`→`.centreLine`, `road_edge`→`.roadEdge`, `shoulder`→`.shoulder`, `sidewalk`→`.sidewalk`, `median_or_divider`→`.medianOrDivider`, `one_way_roadway`→`.oneWayRoadway`, `intersection`→`.intersection`, `crosswalk`→`.crosswalk`, `stop_line`→`.stopLine`, `driveway_or_alley_entrance`→`.drivewayOrAlleyEntrance`, `alley`→`.alley`, `crest`→`.crest`, `railway_crossing`→`.railwayCrossing`, `railway_track`→`.railwayTrack`, `controlled_access`→`.controlledAccess`, `elevated_structure`→`.elevatedStructure`, `bicycle_lane_or_path`→`.bicycleLaneOrPath`, `reserved_lane`→`.reservedLane`, `centre_turn_lane`→`.centreTurnLane`, `turn_lane`→`.turnLane`, `ramp_lane`→`.rampLane`, `parking_space`→`.parkingSpace`, `curb_zone`→`.curbZone`, `transit_stop`→`.transitStop`, `safety_zone`→`.safetyZone`, `pedestrian_grade_separation`→`.pedestrianGradeSeparation`, `fire_hydrant`→`.fireHydrant`, `fire_station_entrance`→`.fireStationEntrance`, `roundabout`→`.roundabout`, `obstruction`→`.obstruction`, `impassable_section`→`.impassableSection` (abstract, read by a formula only and never a structure's label or unobserved kind: `travel_region`)
- `MarkingType`: `none`→`.none`, `broken`→`.broken`, `solid`→`.solid`, `double_solid`→`.doubleSolid`, `solid_broken`→`.solidBroken`, `dotted`→`.dotted`, `curb`→`.curb`
- `MarkingColour`: `white`→`.white`, `yellow`→`.yellow`, `other`→`.other`
- `StopLineMarking`: `pavement`→`.pavement`, `sign`→`.sign`
- `EntranceKind`: `driveway`→`.driveway`, `private_road`→`.privateRoad`, `alley`→`.alley`, `property`→`.property`
- `RailwayCrossingKind`: `railroad`→`.railroad`, `streetcar`→`.streetcar`
- `RailwayKind`: `railroad`→`.railroad`, `streetcar`→`.streetcar`
- `ReservedClass`: `high_occupancy`→`.highOccupancy`, `bus`→`.bus`, `heavy_vehicle`→`.heavyVehicle`, `other`→`.other`
- `TurnSide`: `left`→`.left`, `right`→`.right`
- `ParkingDesignation`: `general`→`.general`, `disabled`→`.disabled`, `disabled_side_lift`→`.disabledSideLift`, `access_aisle`→`.accessAisle`, `municipal`→`.municipal`, `charging`→`.charging`
- `CurbZoneKind`: `passenger_loading`→`.passengerLoading`, `freight_loading`→`.freightLoading`, `tour_bus_loading`→`.tourBusLoading`, `restricted_parking`→`.restrictedParking`, `bus_stop`→`.busStop`, `taxicab_stand`→`.taxicabStand`, `fire_lane`→`.fireLane`, `no_stopping`→`.noStopping`, `no_parking`→`.noParking`
- `CurbColour`: `red`→`.red`, `yellow`→`.yellow`, `white`→`.white`, `blue`→`.blue`, `gray`→`.gray`, `none`→`.none`
- `ObstructionKind`: `debris`→`.debris`, `excavation`→`.excavation`, `hose`→`.hose`, `barrier`→`.barrier`, `stalled_vehicle_wreckage`→`.stalledVehicleWreckage`, `sidewalk_fixture`→`.sidewalkFixture`, `mail_drop_box`→`.mailDropBox`, `sidewalk_elevator_or_chute`→`.sidewalkElevatorOrChute`, `other`→`.other`

### The world a witness builds (`Vocab/World.lean`)
```lean
structure Kin where
  position : Option Vec := none          -- m
  heading : Option Vec := none           -- unit vector
  velocity : Option Vec := none          -- m/s
  speed : Option Q := none               -- m/s
  accelLongitudinal : Option Q := none   -- m/s², signed along heading
  yawRate : Option Q := none             -- deg/s
  extent : Option (Q × Q × Q) := none    -- half-length, half-width, half-height, m
  steerAngle : Option Q := none          -- deg
  pathLength : Option Q := none          -- m since the start of the trace
  engineRunning : Option Bool := none    -- propulsion available
  parkingBrake : Option Bool := none     -- parking brake set
  gear : Option Int := none              -- negative reverse, zero neutral, positive forward
  throttle : Option Q := none            -- fraction of full travel applied
  serviceBrake : Option Q := none        -- fraction of full travel applied

structure Posture where
  onSeat : Option Bool := none
  handsOnControls : Option Nat := none
  standingOnDeck : Option Bool := none
  holdingAnotherVehicle : Option Bool := none
  stunt : Option Bool := none

structure WarningLamp where
  colour : LampColour
  mode : LampMode
  facing : Facing

structure Signals where
  turnIndicator : Option TurnIndicatorState := none
  brakeLamp : Option Bool := none
  hazard : Option Bool := none
  headlamp : Option HeadlampState := none
  positionLamp : Option Bool := none
  warningLamps : Option (List WarningLamp) := none
  siren : Option Bool := none
  horn : Option Bool := none
  handSignal : Option HandSignal := none
  doorsOpen : Option (List DoorSide) := none
  compressionBrake : Option Bool := none

structure RoadUser where
  track : TrackId
  classes : Option (List RoadUserClass) := none   -- a user may be several (a school bus is a bus)
  /-- Classes the source cannot tell for this user: membership in them is unknown, not false. -/
  unobservedClasses : List RoadUserClass := []
  emergencyKind : Option EmergencyKind := none
  officialKind : Option OfficialKind := none
  eBikeClass : Option Nat := none
  occupants : Option Nat := none
  unladenMass : Option Q := none            -- kg
  disabled : Option Bool := none            -- cannot move under its own power
  posture : Posture := {}
  kin : Kin := {}
  sig : Signals := {}
  sightAlongWay : Option (List (RegionId × Q)) := none   -- per way, m
  /-- The roadway's longitudinal slope at the user's position along its heading (ratio, rising
      positive); `none` where the source gives no value. -/
  roadGrade : Option Q := none
  /-- The roadway's horizontal curvature at the user's position (1/m, either sign); `none` where the
      source gives no value. -/
  roadCurvature : Option Q := none

structure LaneInfo where
  direction : Option Vec := none
  leftNeighbour : Option RegionId := none
  rightNeighbour : Option RegionId := none
  ordinalFromLeft : Option Nat := none
  countInDirection : Option Nat := none
  leadsTo : Option (List RegionId) := none
  /-- The intersection this carrier is an approach to; `none` where the source names none. -/
  entersIntersection : Option RegionId := none
  /-- The source records that this carrier enters no intersection; never set beside
      `entersIntersection`. -/
  entersNoIntersection : Bool := false
  markingLeft : Option (MarkingType × MarkingColour) := none
  markingRight : Option (MarkingType × MarkingColour) := none
  width : Option Q := none

structure Structure where
  id : RegionId
  kind : StructureKind
  /-- Kinds the source cannot tell for this region: whether it is one of them is unknown, not false. -/
  unobservedKinds : List StructureKind := []
  position : Option Vec := none             -- reference point (point-like structures)
  boundary : Option (List Vec) := none      -- polygon, for regions
  lane : Option LaneInfo := none
  paved : Option Bool := none
  opening : Option Bool := none
  marked : Option Bool := none
  sightDistance : Option Q := none          -- m
  ways : Option (List RegionId) := none     -- the highway regions it lies on
  /-- For a stop line or a crosswalk: the carriers whose entrance into an intersection it marks.
      `entranceObserved` says the list is complete; where it is not, which carriers the line marks is
      unknown and `entranceOf` is empty. -/
  entranceOf : List RegionId := []
  entranceObserved : Bool := false
  reservedClass : Option ReservedClass := none
  turnSide : Option TurnSide := none
  parkingAngle : Option Q := none           -- deg
  designation : Option ParkingDesignation := none
  /-- A parking space's markings are an official marking indicating the angle of parking. -/
  angleMarking : Option Bool := none
  /-- The direction of a parking space's long axis as its stall lines mark it, at any length; either
      sense may be written (`st_parking_space_axis` reads it undirected). -/
  parkingAxis : Option Vec := none
  curbKind : Option CurbZoneKind := none
  curbColour : Option CurbColour := none
  obstructionKind : Option ObstructionKind := none
  entranceKind : Option EntranceKind := none
  railwayKind : Option RailwayKind := none
  crossingKind : Option RailwayCrossingKind := none
  markedBy : Option StopLineMarking := none
  isProtected : Option Bool := none         -- a hose with a cover or bridge laid over it
  privateWay : Option Bool := none          -- the way or property an entrance leads into is private

structure CivilTime where
  year : Nat
  month : Nat
  day : Nat
  weekday : Nat        -- 0 = Monday … 6 = Sunday
  minuteOfDay : Nat    -- 0 … 1439

structure TimeWindow where
  weekdays : List Nat := []
  calendarClass : Option AsmId := none
  startMinute : Nat := 0
  endMinute : Nat := 1440

structure Conditions where
  windows : List TimeWindow := []
  minOccupancy : Option Nat := none
  durationLimit : Option Q := none          -- s
  vehicleClass : Option RoadUserClass := none
  whenChildrenPresent : Bool := false

structure Device where
  id : DeviceId
  kind : DeviceKind
  /-- Kinds the source cannot tell for this device: whether it is one of them is unknown, not false. -/
  unobservedKinds : List DeviceKind := []
  position : Option Vec := none
  governs : List RegionId := []
  /-- Whether the source observes which regions the device governs; where it does not, `governs`
      is empty and no region is decidedly governed or not. -/
  governsObserved : Bool := true
  /-- The sidewalks a riding-prohibition sign governs, as recorded: complete where `some`; `none`
      where the source does not record them. -/
  governsSidewalk : Option (List RegionId) := none
  /-- The parking spaces an `angle_parking` sign governs, as recorded: complete where `some`; `none`
      where the source does not record them. -/
  governsParkingSpace : Option (List RegionId) := none
  /-- The crosswalks whose pedestrian crossing a pedestrian or traffic signal head directs, as
      recorded: complete where `some`; `none` where the source does not record them. -/
  governsCrossing : Option (List RegionId) := none
  indications : Option (List SignalIndication) := none
  uncovered : Option Bool := none
  mounting : Option SignalMounting := none
  inoperative : Option Bool := none
  pedState : Option PedSignalState := none
  countdown : Option Bool := none
  laneControl : Option LaneControlState := none
  flashing : Option Bool := none
  active : Option Bool := none
  speedValue : Option Q := none                     -- m/s
  speedKind : Option SpeedSignKind := none
  code : Option SignCode := none
  /-- The angle of parking a sign's legend states (deg): `some (some a)` an angle, `some none` the
      source confirms the legend states none, `none` not recorded. -/
  legendAngle : Option (Option Q) := none
  zoneKind : Option ZoneKind := none
  isEnd : Option Bool := none
  conditions : Option Conditions := none
  railLights : Option RailLights := none
  gate : Option GateState := none
  bell : Option Bool := none
  humanRole : Option HumanRole := none
  humanIndication : Option HumanIndication := none

structure Env where
  darkness : Option Bool := none
  precipitation : Option Bool := none
  wetRoad : Option Bool := none
  iceOrSnow : Option Bool := none
  visibility : Option Q := none              -- m
  civilTime : Option CivilTime := none

structure MeasuredRelation where
  a : TrackId
  b : TrackId
  centreDistance : Option Q := none
  surfaceGap : Option (Q × Q) := none        -- nearest-point gap along, across a's heading; ≥ 0
  aAheadOfB : Option Bool := none
  longitudinalOverlap : Option Q := none     -- shared length of the projections on a's heading
  oncoming : Option Bool := none
  sameDirection : Option Bool := none
  bearing : Option Vec := none               -- b relative to a, in a's frame (long, lat)
  contact : Option Bool := none
  visible : Option Bool := none              -- b in a's line of sight

structure Scene where
  t : Timestamp
  subject : Option TrackId := none
  users : List RoadUser := []
  structures : List Structure := []
  devices : List Device := []
  /-- The tracks whose occupancy was observed: for them every region not listed in `occupies` is
      not occupied; for any other track `rel.occupies` is unknown. -/
  occupancyObserved : List TrackId := []
  occupies : List (TrackId × RegionId) := []
  relations : List MeasuredRelation := []
  env : Env := {}
  assumptions : List (AsmId × Bool) := []
  intents : List DeclaredIntent := []
  facts : List DeclaredFact := []
  links : List (TrackId × TrackId) := []
```
Every `Option` field is `none` when unobserved, and an atom that reads a `none` field is unknown
(`absentAtom`), never false. A witness that wants an atom decided sets the field it reads.

### Units constructors (`Foundations/Units.lean`, namespace `Units`; every quantity in a witness or a declared literal is written through one)
```lean
def metres (n : Int) : Q := Q.ofInt n
def centimetres (n : Int) : Q := Q.mk' n 100
def millimetres (n : Int) : Q := Q.mk' n 1000
def micrometres (n : Int) : Q := Q.mk' n 1000000
def kilometres (n : Int) : Q := Q.ofInt (n * 1000)
def inches (n : Int) : Q := Q.mk' (n * 254) 10000          -- 25.4 mm exactly
def feet (n : Int) : Q := Q.mk' (n * 3048) 10000           -- 304.8 mm exactly
def yards (n : Int) : Q := Q.mk' (n * 9144) 10000
def miles (n : Int) : Q := Q.mk' (n * 1609344) 1000        -- 1609.344 m exactly
def seconds (n : Int) : Q := Q.ofInt n
def milliseconds (n : Int) : Q := Q.mk' n 1000
def minutes (n : Int) : Q := Q.ofInt (n * 60)
def hours (n : Int) : Q := Q.ofInt (n * 3600)
def metresPerSecond (n : Int) : Q := Q.ofInt n
def micrometresPerSecond (n : Int) : Q := Q.mk' n 1000000
def kmh (n : Int) : Q := Q.mk' (n * 1000) 3600              -- exactly 5/18 m/s per km/h
def mph (n : Int) : Q := Q.mk' (n * 44704) 100000           -- 0.44704 m/s exactly
def perMetre (n : Int) : Q := Q.ofInt n
def metresPerSecondSq (n : Int) : Q := Q.ofInt n
def micrometresPerSecondSq (n : Int) : Q := Q.mk' n 1000000
def degrees (n : Int) : Q := Q.ofInt n
def millidegrees (n : Int) : Q := Q.mk' n 1000
def kilograms (n : Int) : Q := Q.ofInt n
def pounds (n : Int) : Q := Q.mk' (n * 45359237) 100000000    -- 0.45359237 kg exactly
def ratio (a : Int) (b : Nat) : Q := Q.mk' a b
def percent (n : Int) : Q := Q.mk' n 100
```
`Q` is an exact rational: `Q.zero`, `Q.ofInt n`, `Q.mk' num den`, `Q.add/sub/mul/div/neg/half`; `Vec := Q × Q`, +x east, +y north. A `Term.lit q <unit>` carries one of the unit tags `.metre`, `.second`, `.metrePerSecond`, `.metrePerSecondSq`, `.degree`, `.degreePerSecond`, `.perMetre`, `.kilogram`, `.ratio`, `.count`.

### Builders (`Evidence/Builders.lean`, namespace `Build`; witnesses are built with these and record-update syntax `{ x with field := some v }`)
```lean
-- Cardinal unit headings in the world frame (+x east, +y north).
def east : Vec
def west : Vec
def north : Vec
def south : Vec
def scale (h : Vec) (k : Q) : Vec
-- A road user with position, heading and speed; velocity follows the heading, path length is the caller's (cumulative) figure, extents are half-length/half-width/half-height.
def user (track : TrackId) (classes : List RoadUserClass) (pos : Vec) (heading : Vec) (speed : Q) (halfExtent : Q × Q × Q) (pathLength : Option Q := none) : RoadUser
-- A road user of which only the position (and classes) was observed.
def sparseUser (track : TrackId) (classes : List RoadUserClass) (pos : Vec) : RoadUser
def withSignals (u : RoadUser) (f : Signals → Signals) : RoadUser
def withKin (u : RoadUser) (f : Kin → Kin) : RoadUser
-- A measured relation from `a` to `b`, with the measured fields the source supplies.
def relation (a b : TrackId) (f : MeasuredRelation → MeasuredRelation := id) : MeasuredRelation
def withRelations (s : Scene) (rs : List MeasuredRelation) : Scene
-- A region of a kind with a polygon boundary.
def region (id : RegionId) (kind : StructureKind) (boundary : List Vec) : Structure
-- An axis-aligned rectangular region from two corners.
def rect (id : RegionId) (kind : StructureKind) (x0 y0 x1 y1 : Q) : Structure
-- A lane with its direction and neighbours; `entersNone` records that it enters no intersection.
def lane (id : RegionId) (boundary : List Vec) (direction : Vec) (left right : Option RegionId := none) (ordinal count : Option Nat := none) (leadsTo : Option (List RegionId) := none) (enters : Option RegionId := none) (entersNone : Bool := false) : Structure
def point (id : RegionId) (kind : StructureKind) (pos : Vec) : Structure
def device (id : DeviceId) (kind : DeviceKind) (governs : List RegionId) (pos : Option Vec := none) : Device
def signal (id : DeviceId) (governs : List RegionId) (shows : List SignalIndication) : Device
def sign (id : DeviceId) (kind : DeviceKind) (governs : List RegionId) : Device
def speedLimit (id : DeviceId) (governs : List RegionId) (value : Q) (kind : SpeedSignKind) : Device
def zoneSign (id : DeviceId) (governs : List RegionId) (kind : ZoneKind) (isEnd : Bool) (conditions : Option Conditions := none) : Device
-- A scene. With `occupies` given, every user's occupancy is observed and the list is the record. Without it, occupancy is derived from the geometry: the occupancy of each user whose footprint (position, non-zero heading and extent) is defined is observed, and it occupies exactly the structures whose valid boundary that footprint overlaps as closed sets (`TraceLint.footprintOccupancy`); any other user's occupancy is unknown.
def scene (t : Timestamp) (subject : Option TrackId) (users : List RoadUser) (structures : List Structure) (devices : List Device) (occupies : Option (List (TrackId × RegionId)) := none) (env : Env := {}) (assumptions : List (AsmId × Bool) := []) (intents : List DeclaredIntent := []) (facts : List DeclaredFact := []) : Scene
-- A declared fact: `id` holds (`value`) of the road users `users`, in the order its meaning names them, and of the regions `regions`.
def fact (id : FactId) (users : List TrackId) (value : Bool) (regions : List RegionId := []) : DeclaredFact
-- The scene with these facts declared in it, besides those it has.
def withFacts (s : Scene) (fs : List DeclaredFact) : Scene
-- A trace from a scene generator over instants `t0, t0 + dt, …` (`dt` in seconds).
def trace (n : Nat) (t0 : Timestamp) (dt : Q) (f : Nat → Timestamp → Scene) : Trace
-- Repeat the first and last scenes for `before`/`after` seconds at spacing `dt`, so that windows at the ends of the interesting part lie within the trace.
def pad (τ : Trace) (before after dt : Q) : Trace
def masked (m : Manifest) (τ : Trace) : Trace
-- A manifest that observes every atom except the listed ids (for a `blind` witness), and supplies the declared facts `facts` lists (every one where it is `none`).
def manifest (absent : List String := []) (gap : Q := Q.zero) (facts : Option (List FactId) := none) : Manifest
-- What a witness shows of case `k` of its rule, observation by observation within its window, on its grounding: the invariants it breaks and the controls it exercises. With whether the binders' classes hold, whether the rule is engaged, whether the case holds, whether the subject shows the case's conduct or act (`shown`), and the rule's verdict: - a defect where the case holds and the rule is not engaged; for a `requires` case, where it holds, the conduct is not shown and the rule is not violated (the case reaches beyond the duty: an exception, or a part of the obligation, that the case does not follow); for a `permits` case, where it holds, the act is shown and the rule is violated; - the control `positive` where the case holds and, for `requires`, the conduct is not shown and the rule is violated, for `permits`, the act is shown and the rule is compliant; `met` where a `requires` case holds, the conduct is shown and the rule is compliant; `outside` where the classes hold and the applicability does not (the case does not hold there); `exception` where the rule is engaged, the conduct is not shown, the rule is compliant and the case does not hold (an exception of the duty removes it, and the case follows). Observations at which any of these is unknown show nothing. These are control checks on the witnesses written, never a proof that the case equals the duty left after its exceptions on every trace.
def caseControls (rules : List Rule) (sc : Scenario) (concepts : List Concept) (k : Nat) : List String × List String
-- The external situation of a scene for road user `who`: the scene with `who`'s motion forgotten (its kinematics but its extent, the occupancy and the measured relations it is party to). Two witnesses with equal external situations at equal instants differ only in how `who` moves.
def externalOf (who : TrackId) (s : Scene) : String
-- Whether two traces have the same instants and, at each, the same external situation for `who`.
def sameExternal (who : TrackId) (a b : Trace) : Bool
-- Whether two traces have the same instants and, at each, the same scene but its devices.
def sameButDevices (a b : Trace) : Bool
-- The track the witness binds to its rule's subject binder.
def subjectTrack (rules : List Rule) (sc : Scenario) : Option TrackId
-- The speeds the trace observes of `who`, at every instant.
def speeds (who : TrackId) (τ : Trace) : List (Option Q)
-- The witness's episode verdict on its grounding, with its members, as `run` computes it, and whether the case `k` holds at each observation (none where unknown).
def observe (rules : List Rule) (sc : Scenario) (concepts : List Concept) (k : Option Nat := none) : Option (Verdict × List (Option Bool))
-- The paired controls of a case requiring a halt: three witnesses in the same external situation (`sameExternal` for the subject), the subject at rest throughout (`halt`), moving (`drive`), and moving more slowly than in `drive` (`creep`). The defects: the situations differ; `halt` has the subject moving, `drive` or `creep` never moving, `creep` not slower than `drive`; the case holds differently in the three (it would depend on the subject's own motion) or nowhere; the rule is violated in `halt`, or not violated in `drive` or in `creep` (a duty that slowing or yielding meets requires no stop). These are controls on three witnesses, not a proof over all traces.
def stopControls (rules : List Rule) (halt drive creep : Scenario) (concepts : List Concept) (k : Nat) : List String
-- The witness names of the paired controls of case `c`: halt, drive, creep.
def stopNames (c : RuleCase) : String × String × String
-- The paired controls of a declared purpose, two witnesses: for `standingOrParking`, the same external situation with the subject at rest throughout (`a`, the rule violated) and moving (`b`, not violated); for `deviceInstruction`, the same scenes with the devices (`a`, the rule violated) and without any device (`b`, not violated). A rule whose verdict does not turn on standing, or on a device, fails them: a speed limit is not violated by standing, and is violated with no device present. Controls on two witnesses, not a proof.
def purposeControls (rules : List Rule) (a b : Scenario) (concepts : List Concept) (p : Purpose) : List String
-- The witness names of the paired controls of purpose `p`.
def purposeNames : Purpose → String × String | .standingOrParking => ("purpose_standing_or_parking_halt", "purpose_standing_or_parking_move") | .deviceInstruction => ("purpose_device_instruction_on", "purpose_device_instruction_off") end Scenario end TrafficSpec
```
`Build.scene` derives occupancy from geometry (a user is in every region whose polygon contains its
position) unless `occupies` is given; `occupancyObserved` is every user built. `Build.trace n t0 dt f`
calls `f k t` for `k < n` at `t = t0 + k·dt` (dt in seconds, timestamps in milliseconds).
`Build.manifest ["<atom id>", …]` observes every atom except the listed ids: the `blind` witness.

### Contracts

| id | contract |
|---|---|
| `NRS_484B_287_1a` | another rule of the library, read nowhere here; `no_effect` entry 1 (disjoint), binding its `s` to this rule's `p`: no call of it (never `.rule`, `.ruleApplies` or `.ruleCase`); the witnesses no_effect_1_target and no_effect_1_node evaluate it beside this rule. From its record, to build witnesses only (never inline it). Binders: `s` (ru.aggregate=DEF-NRS-484A-165::pedestrian). Applicability: Pedestrian s's footprint overlaps a roadway region r that lies on a highway h (rel.occupies, st.roadway, st.on_way, st.highway), overlaps no crosswalk (st.crosswalk, marked or unmarked), and s moves along no lane it overlaps (drv.motion.moves_along_carrier false for each, with p.pedestrian_along_way_tolerance and p.halt_speed_tolerance); and no vehicle is a road user for which NRS_484B_290_o1 applies with s mapped to its protected person p (the exception of NRS 484B.290). |
| `NRS_484B_287_1b` | another rule of the library, read here through its case `conflict_with_vehicle_on_highway` (requires; it holds where the rule's binders' classes, its applicability and the case's situation hold), binding its `s` to this rule's `p`. From its record, to build witnesses only (never inline it: this rule reads it through the composition). Binders: `s` (ru.aggregate=DEF-NRS-484A-165::pedestrian). Applicability: Pedestrian s's footprint overlaps a roadway region r that lies on a highway h (rel.occupies, st.roadway, st.on_way, st.highway) and overlaps a pedestrian tunnel or overpass region (st.pedestrian_grade_separation), and s moves along no lane it overlaps (drv.motion.moves_along_carrier false for each, with p.pedestrian_along_way_tolerance and p.halt_speed_tolerance); and no vehicle is a road user for which NRS_484B_290_o1 applies with s mapped to its protected person p (the exception of NRS 484B.290). Situation of `conflict_with_vehicle_on_highway` (span `r5` “shall yield”): The pedestrian is on a highway's roadway at the point of a pedestrian tunnel or overpass, moving along no lane it overlaps, is no person to whom NRS_484B_290_o1 applies as the protected blind pedestrian, and some vehicle whose footprint overlaps the same highway approaches it within p.pedestrian_crossing_conflict_horizon to a closest-approach centre distance below p.pedestrian_crossing_conflict_clearance: the pedestrian is required to be at rest, granting the vehicle precedence. |
| `NRS_484B_287_1c` | another rule of the library, read nowhere here; `no_effect` entry 2 (cumulative), binding its `s` to this rule's `p`: no call of it (never `.rule`, `.ruleApplies` or `.ruleCase`); the witnesses no_effect_2_complied and no_effect_2_broken evaluate it beside this rule. From its record, to build witnesses only (never inline it). Binders: `s` (ru.aggregate=DEF-NRS-484A-165::pedestrian). Applicability: Pedestrian s's footprint overlaps a lane c and no intersection and no unmarked crosswalk; c lies on a highway h on which two intersections x1 and x2 lie (st.on_way), x1 ahead of s and x2 behind it along c's designated direction (prim.region_offset_along compared with zero), with no intersection on h at an offset between theirs; at each of x1 and x2 official traffic-control devices are in operation (drv.control.stop_go_signal_operating of the intersection; or drv.road.yield_controlled_carrier of a travel region that st.lane_enters it; or a dev.traffic_signal displaying flashing_yellow that dev.governs it or such a carrier); and no vehicle is a road user for which NRS_484B_290_o1 applies with s mapped to its protected person p (the exception of NRS 484B.290). Obligation: s does not cross: where s's footprint overlaps a roadway region and overlaps no crosswalk whose marked attribute is true, s moves along some lane it overlaps (drv.motion.moves_along_carrier with p.pedestrian_along_way_tolerance and p.halt_speed_tolerance). Within a marked crosswalk the duty is met. |
| `NRS_484B_287_1d` | another rule of the library, read nowhere here; `no_effect` entry 3 (cumulative), binding its `s` to this rule's `p`: no call of it (never `.rule`, `.ruleApplies` or `.ruleCase`); the witnesses no_effect_3_complied and no_effect_3_broken evaluate it beside this rule. From its record, to build witnesses only (never inline it). Binders: `s` (ru.aggregate=DEF-NRS-484A-165::pedestrian). Applicability: Pedestrian s's footprint overlaps an intersection region x (rel.occupies, st.intersection); and no vehicle is a road user for which NRS_484B_290_o1 applies with s mapped to its protected person p (the exception of NRS 484B.290). Obligation: Where s's footprint overlaps a crosswalk whose marked attribute is true, the duty is met. Otherwise s does not cross x diagonally: s is at rest (drv.motion.at_rest with p.halt_speed_tolerance), or for some lane c that enters x (st.lane_enters) s moves along c (drv.motion.moves_along_carrier with p.pedestrian_along_way_tolerance) or across c (drv.motion.moves_across_carrier with p.crossing_route_angle_tolerance). x is re-bound with its whole selection: each intersection s's footprint overlaps. |
| `NRS_484B_287_1e` | another rule of the library, read nowhere here; `no_effect` entry 4 (disjoint), binding its `s` to this rule's `p`: no call of it (never `.rule`, `.ruleApplies` or `.ruleCase`); the witnesses no_effect_4_target and no_effect_4_node evaluate it beside this rule. From its record, to build witnesses only (never inline it). Binders: `s` (ru.aggregate=DEF-NRS-484A-165::pedestrian). Applicability: Pedestrian s's footprint overlaps an intersection region x and a crosswalk w whose marked attribute is true (rel.occupies, st.intersection, st.crosswalk), and s moves diagonally through x: it is not at rest (drv.motion.at_rest with p.halt_speed_tolerance), and for every lane c entering x (st.lane_enters) it moves neither along c (drv.motion.moves_along_carrier, p.pedestrian_along_way_tolerance) nor across c (drv.motion.moves_across_carrier, p.crossing_route_angle_tolerance); and no vehicle is a road user for which NRS_484B_290_o1 applies with s mapped to its protected person p (the exception of NRS 484B.290). |
| `NRS_484B_290_o1` | another rule of the library, read nowhere here; `no_effect` entry 5 (cumulative), binding its `s` to this rule's `s`, its `p` to this rule's `p`: no call of it (never `.rule`, `.ruleApplies` or `.ruleCase`); the witnesses no_effect_5_complied and no_effect_5_broken evaluate it beside this rule. From its record, to build witnesses only (never inline it). Binders: `s` (ru.aggregate=DEF-NRS-484A-320::vehicle); `p` (ru.pedestrian_with_white_cane_or_guide_animal). Applicability: Road user p is of the blind-pedestrian class (ru.pedestrian_with_white_cane_or_guide_animal) and its footprint overlaps a highway region (rel.occupies, st.highway); vehicle s approaches p (under constant velocities their centres approach each other within p.pedestrian_crossing_conflict_horizon: prim.closest_approach_within) or encounters p (the gap between their bodies, rel.surface_gap, is below p.pedestrian_encounter_reach). Obligation: s yields the right-of-way to p: s is at rest (drv.motion.at_rest with p.halt_speed_tolerance), or s's approach to p does not bring their centres within p.pedestrian_crossing_conflict_clearance within p.pedestrian_crossing_conflict_horizon (prim.closest_approach_within false, or prim.closest_approach_distance not below the clearance). |
| `NRS_484B_290_o2` | another rule of the library, read nowhere here; `no_effect` entry 6 (cumulative), binding its `s` to this rule's `s`, its `p` to this rule's `p`: no call of it (never `.rule`, `.ruleApplies` or `.ruleCase`); the witnesses no_effect_6_complied and no_effect_6_broken evaluate it beside this rule. From its record, to build witnesses only (never inline it). Binders: `s` (ru.aggregate=DEF-NRS-484A-320::vehicle); `p` (ru.pedestrian_with_white_cane_or_guide_animal). Applicability: Road user p is of the blind-pedestrian class (ru.pedestrian_with_white_cane_or_guide_animal) and its footprint overlaps a highway region (rel.occupies, st.highway); vehicle s approaches p (under constant velocities their centres approach each other within p.pedestrian_crossing_conflict_horizon: prim.closest_approach_within) or encounters p (the gap between their bodies, rel.surface_gap, is below p.pedestrian_encounter_reach). This is the applicability of NRS_484B_290_o1, word for word. Obligation: Where p lies in s's path ahead (drv.interaction.in_path_ahead of s and p) and the gap between their bodies (rel.surface_gap) is below p.pedestrian_encounter_reach, s is at rest (drv.motion.at_rest with p.halt_speed_tolerance); where p does not lie so, the duty is met. |
| `NRS_484B_290_o3` | another rule of the library, read nowhere here; `no_effect` entry 7 (cumulative), binding its `s` to this rule's `s`, its `p` to this rule's `p`: no call of it (never `.rule`, `.ruleApplies` or `.ruleCase`); the witnesses no_effect_7_complied and no_effect_7_broken evaluate it beside this rule. From its record, to build witnesses only (never inline it). Binders: `s` (ru.aggregate=DEF-NRS-484A-320::vehicle); `p` (ru.pedestrian_with_white_cane_or_guide_animal). Applicability: Road user p is of the blind-pedestrian class (ru.pedestrian_with_white_cane_or_guide_animal) and its footprint overlaps a highway region (rel.occupies, st.highway); vehicle s approaches p (under constant velocities their centres approach each other within p.pedestrian_crossing_conflict_horizon: prim.closest_approach_within) or encounters p (the gap between their bodies, rel.surface_gap, is below p.pedestrian_encounter_reach). This is the applicability of NRS_484B_290_o1, word for word. Obligation: s does not touch p (rel.contact false); and at an observation at which s proceeds (drv.motion.at_rest held at the previous observation and does not hold here), p does not lie in s's path ahead (drv.interaction.in_path_ahead) with the gap between their bodies below p.pedestrian_encounter_reach, and s's approach to p does not bring their centres within p.pedestrian_crossing_conflict_clearance within p.pedestrian_crossing_conflict_horizon (prim.closest_approach_within with prim.closest_approach_distance). At an observation at which s does not proceed, only the contact condition is judged. |
| `NRS_484B_350_1a` | another rule of the library, read nowhere here; `no_effect` entry 8 (cumulative), binding its `s` to this rule's `s`: no call of it (never `.rule`, `.ruleApplies` or `.ruleCase`); the witnesses no_effect_8_complied and no_effect_8_broken evaluate it beside this rule. From its record, to build witnesses only (never inline it). Binders: `s` (ru.aggregate=DEF-NRS-484A-320::vehicle). Applicability: At every observation of the window of length p.immediate_stop_window behind the judged observation (holdsFor, time), vehicle s's footprint overlaps a travel region (rel.occupies, st.travel_region) governed (dev.governs) by a dev.human_direction of role school_crossing_guard displaying the indication stop. Obligation: s is at rest (drv.motion.at_rest with p.halt_speed_tolerance). |
| `NRS_484B_350_1b` | another rule of the library, read nowhere here; `no_effect` entry 9 (cumulative), binding its `s` to this rule's `s`: no call of it (never `.rule`, `.ruleApplies` or `.ruleCase`); the witnesses no_effect_9_complied and no_effect_9_broken evaluate it beside this rule. From its record, to build witnesses only (never inline it). Binders: `s` (ru.aggregate=DEF-NRS-484A-320::vehicle). Applicability: Vehicle s's footprint overlaps a travel region r governed (dev.governs) by a dev.human_direction of role school_crossing_guard (any indication), r lying on a highway h (st.on_way); and since an observation at which s was at rest (drv.motion.at_rest) while a school crossing guard's direction with indication stop governed a travel region s overlapped, s has overlapped a travel region governed by a school crossing guard's direction at every observation (since). Obligation: s is at rest (drv.motion.at_rest with p.halt_speed_tolerance), or no road user of class ru.pedestrian (the guard included where the source tracks the guard as one) has its footprint overlapping the highway h, re-bound with its whole selection: each highway on which a travel region lies that s overlaps and a school crossing guard's direction governs. |
| `dev.governs` | relation: the travel regions whose traffic the device controls — a lane, reserved lane, turn lane, centre turn lane, bicycle lane or path, roadway, one-way roadway or shoulder — or an intersection, read as control of the junction itself and of nothing else (no closure to the lanes that enter it); never a highway, a controlled-access region or a region no vehicle travels in. Unknown where the source does not observe what a device governs. A source may list only the carriers a device governs and never the intersection, so control of an intersection is read through a governed carrier that enters it (`st.lane_enters`); a rule reads a device's governance of the intersection itself only beside that reading, never in its place **Not a stand-in for:** a position — the region a device governs is not where a halt is required |
| `dev.governs_crossing` | relation: the crosswalks (`st.crosswalk`) whose pedestrian crossing a signal head directs, as the source records it for that head; recorded only for a pedestrian signal head (`dev.pedestrian_signal`) or a traffic signal head (`dev.traffic_signal`), and for a traffic signal head only where the source's record states that this head's indications direct pedestrians on that crosswalk. Where the source records the crosswalks a head directs, its record is complete and the head directs no crosswalk it leaves out; where it does not record them, whether the head directs a crosswalk is unknown. Never inferred from the head's position, the direction it faces, distance, the travel regions it governs (`dev.governs`), the absence of a pedestrian signal head at the crosswalk, or the crosswalk's marking **Not a stand-in for:** `dev.governs`, which is a device's control of the traffic of travel regions; whether a crossing along the crosswalk is provided for, which a declared fact states; what a head's indication obliges a pedestrian to do, which a rule states; or nearness: a head beside a crosswalk does not thereby direct it |
| `dev.inoperative` | a signal head installed and uncovered but showing no valid indication |
| `dev.pedestrian_signal` | a pedestrian head; **state** ∈ {walk, dont_walk_flashing, dont_walk_steady, dark}; **countdown** attribute when a timer is displayed |
| `dev.traffic_signal` | a signal head; **state** ∈ {circular_green, circular_yellow, circular_red, green_arrow(dir), yellow_arrow(dir), red_arrow(dir), flashing_yellow_arrow(dir), flashing_red, flashing_yellow, dark, unknown} with dir ∈ {left, right, straight, u_turn}; several states may be displayed at once; **uncovered** attribute for an installed head whose faces are not covered; **mounting** ∈ {roadside, overhead}: where the head is mounted relative to the roadway it serves — on a post or structure at the side of the roadway, or over the roadway — as the source records it, unknown where the source does not record it |
| `drv.control.stop_go_signal_operating` | At the observation, a traffic-control signal in its stop-and-go operation is in place for the region r: a signal head "by which traffic is alternately directed to stop or proceed" is associated with r and is showing that cycle. It holds where some traffic signal head (dev.traffic_signal) that is uncovered, is not inoperative (dev.inoperative) and displays an indication of the stop-and-go cycle (circular_green, circular_yellow, circular_red, or a green_arrow, yellow_arrow, red_arrow or flashing_yellow_arrow of any direction) governs r (dev.governs), governs a carrier that enters r (st.lane_enters), or governs a carrier whose entrance r marks (st.entrance_of); or where such a traffic signal head, or a pedestrian signal head (dev.pedestrian_signal) displaying walk, dont_walk_flashing or dont_walk_steady, directs crossing on r (dev.governs_crossing). It fails where every head so associated with r shows only flashing_red, flashing_yellow or dark, or is covered or inoperative, and where no head is so associated with r, provided what each head of the scene governs and directs, each carrier's entry and each entrance mark are observed. It is unknown where such an association, or the state of an associated head, is unobserved and could change the answer. Not denoted: which indication a given road user faces or whether it complies; a stop sign, a yield sign, a lane control signal, a railway signal or gate, or a speed limit beacon; a head associated only with another region of the scene; and who installed or operates the head. |
| `drv.motion.at_rest` | The road user is at rest at the observation: "complete cessation from movement", observed on the sampled speed. It holds where the road user's speed (kin.speed, m/s) is at most the tolerance speed_tolerance, a magnitude that stands only for the source's speed resolution, so that measurement noise on a standing body still reads as at rest; it fails where the speed exceeds that tolerance, and it is unknown where the speed is not observed. It states the observation only: not how long the road user has been at rest, not where it is, not why it halted, and not whether its engine runs, its parking brake is set or its brake lamps are lit. |
| `kin.accel_longitudinal` | acceleration along heading, signed **Not a stand-in for:** speed |
| `kin.position` | position of the body's reference point |
| `kin.speed` | magnitude of velocity |
| `kin.velocity` | velocity vector |
| `prim.closest_approach_distance` | the centre distance at that closest approach; undefined when they do not approach within the horizon **Not a stand-in for:** contact between bodies, the clearance between bodies, or the danger of a crash — it is computed from the centres under constant velocities, and alone establishes none of them |
| `prim.closest_approach_within` | under constant velocities, the centres of two road users approach each other at some time between the observation and the horizon **Not a stand-in for:** contact between bodies, the clearance between bodies, or the danger of a crash — it is computed from the centres under constant velocities, and alone establishes none of them |
| `rel.occupies` | a road user's footprint overlaps a lane / region (roadway, shoulder, sidewalk, intersection, crosswalk, stop line, safety zone, bicycle lane, median, alley, curb zone, controlled-access lane, structure) |
| `ru.aggregate` | membership of a legal aggregate: the atom's literal argument is an aggregate id, `<definition id>::<term>` for the posted definition that applies, or `<law id>:<span>::<term>` for a definition the law itself makes, and the run's reading classifies every road-user class under that id by the definition's words as included, excluded (the definition leaves it out), covered (the definition admits its members only as members of named included classes, which a road user carries beside it, so its own label adds no membership evidence) or unresolved; true when the user carries an included class, unknown when no included class holds and the user carries an unresolved class or an included or unresolved class it might carry is unobserved, false otherwise: a covered or excluded class decides nothing **Not a stand-in for:** a named road-user class for which the applicable definitions and the run's representation decisions permit its own class atom — that class's own atom; an admitted aggregate stays an aggregate even when it contains only one class; a relational role such as who drives or controls a vehicle — never membership; nor a role defined by an observable manoeuvre, such as overtaking — that role is a derived concept |
| `st.crosswalk` | marked crossing, or the unmarked prolongation of sidewalks at an intersection (`st.intersection`); **marked** attribute |
| `st.entrance_of` | relation: the carrier whose entrance into an intersection a stop line or a crosswalk marks — exactly that carrier's entrance, the line or crossing a vehicle approaching through that carrier halts at or before, and not a line near the carrier or on its way. The carriers are those `st.lane_enters` admits: a lane or a kind refining it, or a roadway, one-way roadway, shoulder or bicycle lane or path recorded as a directed approach segment; the intersection is the one that carrier enters, so a rule reads both relations on the same carrier. One line may mark several carriers (several lanes, or lanes and a segment or a bicycle lane beside them), and a carrier may have a stop line and a crosswalk. Where the source observes a line's entrances its list is complete, and the line marks no carrier it does not list; where it does not, which carriers the line marks is unknown, never "no line for this carrier". The association is the source's record, never inferred from distance, overlap or a road user's velocity; a carrier never takes the line, nor the governance of a device (`dev.governs`), of a carrier it overlaps. No region other than a stop line or a crosswalk marks an entrance **Not a stand-in for:** distance to the line (`st.region_geometry`), or the way the line lies on (`st.on_way`) |
| `st.highway` | the entire public way between its boundary lines, including sidewalks and shoulders **Not a stand-in for:** the roadway |
| `st.intersection` | the region where two roadways meet, bounded by the prolongation of their edges; a junction where an alley meets another way (a street, road, highway or alley) is no intersection but a `st.driveway_or_alley_entrance` **Not a stand-in for:** a crosswalk or a stop line — a stop before the crossing is earlier than a stop before the intersection **Refines:** `st.travel_region` |
| `st.lane` | a longitudinal strip of roadway for one line of vehicles **Not a stand-in for:** a half of the roadway or a lateral position within a lane — lane membership is not an offset from the edge, and lane ordinal equals roadway half only on a two-lane road **Refines:** `st.travel_region` |
| `st.lane_connectivity` | which lane a lane leads into; false for a pair with an endpoint observed not to be a lane. For lane endpoints, a recorded successor list is complete: membership is true and non-membership is false, including an observed empty list; an unobserved list stays unknown. An absent region or an unobserved lane classification is not evidence that an endpoint is not a lane **Not a stand-in for:** lying side by side (`st.lane_adjacency`): two lanes of which neither leads into the other may lie one after the other along the same line, with a third between them, or across a junction, so that a road user moving straight ahead overlaps both |
| `st.lane_direction` | direction of travel designated for a structure a vehicle travels in — a lane, reserved lane, turn lane, bicycle lane or path, or a roadway, one-way roadway or shoulder; a centre turn lane carries none. The direction is local to its carrier (a bend or a loop is written as segments), carriers that overlap or cross may carry different directions, and a place no carrier covers has none (unknown). It is written at any length; a formula reads it normalised: divided by its larger absolute component, then by its length taken to a micrometre, so the vector read is the unit vector times a factor of at least 1 and below 1 + 2·10⁻⁶ (exactly the unit vector where that scaled length is a whole number of micrometres, as for an axis-aligned direction); a zero vector reads unknown |
| `st.lane_enters` | relation: the intersection region a directed approach carrier runs into at its entrance end — the carrier is an approach to that intersection. A carrier is a lane or a kind refining it, or a roadway, one-way roadway, shoulder or bicycle lane or path that the source records as a directed approach segment: the stretch one direction of travel uses to reach one junction, its entrance end at that junction. A bicycle lane or path stays its own kind, not a lane, and a mark or a device's governance on it does not pass to an adjacent lane, nor theirs to it.  Writing the relation on a roadway, one-way roadway, shoulder or bicycle lane or path asserts that it is such a segment: a whole two-way roadway or bicycle path, with an end at each junction, carries no record of the relation, and which junction it is an approach to stays unknown. A carrier enters one intersection at most. The source records for a carrier either the intersection it enters, and then it enters no other, or that it enters no intersection, and then the relation is false for every region; where it records neither, the relation is unknown. That a carrier enters no intersection is recorded only where the source observes it, never for a whole two-way roadway or bicycle path and never for a carrier whose entrance the source cannot tell. The relation is entry topology: it is decided where the source records it, whether or not the carrier's direction (`st.lane_direction`) is observed. It is the source's record, never inferred from distance, overlap or a road user's velocity, and a carrier never takes the entrance of a carrier it overlaps. **Which carrier a road user approaches through:** a road user's approach to an intersection is a carrier it occupies (`rel.occupies`) whose entrance end is that intersection, and the mark that governs that approach is one the source records as marking that carrier (`st.entrance_of`). The intersection is fixed by the event the rule reads (the intersection entered, or the one the words name), never by the road user's velocity or heading, by distance or by overlap. A road user occupying one such carrier approaches through it whatever its motion: forward, at rest, backing, or with its velocity or heading unobserved. Overlapping carriers that enter different intersections are told apart by the intersection, not by motion. Where it occupies several carriers entering the same intersection, the duty is owed through each of them: it is met where it is met through every one, violated where it is violated through any, and unknown otherwise (a mark's association unobserved on one carrier leaves that carrier unknown); a rule never picks the carrier that favours the road user. Travel against a carrier's direction does not change which intersection the carrier enters, and reaching a carrier's far (exit) end is no entry through it **Not a stand-in for:** the lane a lane leads into (`st.lane_connectivity`), the subject's presence in the intersection (`rel.occupies`), or the region a device governs (`dev.governs`) — a device governs a lane and the lane enters an intersection; which intersection a device controls is read through both, or directly where the device governs the intersection |
| `st.on_way` | relation: the public way (a `highway` region) a structure region lies on — a lane, roadway, shoulder, crosswalk, stop line, median or any other part of it; an intersection lies on every way that meets there **Not a stand-in for:** nearness to a way (`st.region_geometry`), or the lane a lane leads into (`st.lane_connectivity`) |
| `st.one_way_roadway` | roadway on which traffic is restricted to one direction **Refines:** `st.roadway` |
| `st.travel_region` | **Abstract.** the union of the kinds a device can govern (`dev.governs`): a lane and the kinds that refine it, a bicycle lane or path, a roadway and the kinds that refine it, a shoulder, or an intersection; a region is a travel region exactly when it is of one of them **Not a stand-in for:** the extent of a highway (`st.highway`, `st.on_way`) — a sidewalk, a crosswalk, a stop line or the way as a whole is no travel region; travel along or across a way, which the road user's motion and the region's direction state, never the kind of the region occupied; or which entry into an intersection a region is (`st.lane_enters`, `st.entrance_of`) |

| parameter | value | unit | convention |
|---|---|---|---|
| `p.conflict_response_deceleration` | 1.5 | m/s^2 | deceleration showing a response to a conflict: above coasting and engine-braking levels |
| `p.following_heading_tolerance` | 0.9 | ratio | cosine of the largest heading difference still counted as travelling the same way in one lane |
| `p.halt_speed_tolerance` | 0.1 | m/s | standstill detection: the largest sampled speed of a standing vehicle, the noise floor of the speed measurement |
| `p.pedestrian_crossing_conflict_clearance` | 3.0 | m | centre distance at closest approach below which a vehicle's body and a pedestrian would touch or nearly touch: about a passenger car's half-length plus a pedestrian's personal space |
| `p.pedestrian_crossing_conflict_horizon` | 3.0 | s | time-to-collision horizon of the traffic-conflict technique for a pedestrian crossing in front of a vehicle: an approach to the conflict clearance within it is a danger of a crash |

Admitted aggregates the node claims (a witness's road user is a member when it carries an included class; one carrying only an unresolved class makes the atom unknown):

- `DEF-NRS-484A-165::pedestrian`: included ru.pedestrian; unresolved (none)
- `DEF-NRS-484A-320::vehicle`: included ru.bus, ru.commercial_motor_vehicle, ru.emergency_vehicle, ru.fire_apparatus, ru.limousine, ru.moped, ru.motor_vehicle, ru.motorcycle, ru.official_vehicle, ru.school_bus, ru.taxicab, ru.tour_or_shuttle_bus, ru.tow_car, ru.trailer, ru.transit_bus, ru.trimobile, ru.truck, ru.vehicle_combination; unresolved (none)

The catalogue is `results/full221-1206-2226/reading.json` (read-only). Values enter a witness's geometry only: a `forbid` scene breaks the bound by a clear margin, a `permit` scene keeps it by one.

Acquisition standard: profile `carla_scene_graph`. Every `headingSince` and `durationWithin` step bound in a rule is exactly `.param "p.heading_since_step_carla_scene_graph"`, the operator's reviewed parameter: name it as it is, never propose it or a value for it. It is the longest interval integrated as one sample, not evidence that no observation is missing.

(no node accepted yet in this library; the skeletons below are the pattern, the Core surface the vocabulary)

```lean
-- library/TrafficSpec/Rules/NRS_484B/NRS_484B_283_1a.lean (as written by the harness)
/-
  NRS_484B_283_1a — NRS-484B-283-1a

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (boilerplate): 1.
    s2 (reference): Except as otherwise provided in NRS 484B.287 [NRS-484B-287-1a, NRS-484B-287-1b, NRS-484B-287-1c, NRS-484B-287-1d, NRS-484B-287-1e], 484B.290 [NRS-484B-290] and 484B.350 [NRS-484B-350-1a, NRS-484B-350-1b]:
    s3 (boilerplate): (a)
    s4 (condition): When official traffic-control devices are not in place or not in operation,
    s5 (subject): the driver of a vehicle
    s6 (obligation): shall yield the right-of-way,
    s7 (standard): slowing down or stopping if need be so to yield,
    s8 (trigger): to a pedestrian crossing the highway within a crosswalk
    s9 (condition): when the pedestrian is upon the half of the highway upon which the vehicle is traveling or onto which the vehicle is turning,
    s10 (standard): or when the pedestrian is approaching so closely from the opposite half of the highway as to be in danger.
    s11 (boilerplate): 4.
    s12 (definitional): As used in this section, “half of the highway” means all traffic lanes of a highway which are designated for traffic traveling in one direction, and includes the entire highway in the case of a one-way highway.

  Elements (span → atoms, derived):
    s4: atoms ['st.crosswalk'], derived ['drv.control.stop_go_signal_operating']
    s5: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s6: atoms ['prim.closest_approach_within', 'prim.closest_approach_distance'], derived ['drv.motion.at_rest']
    s8: atoms ['ru.aggregate=DEF-NRS-484A-165::pedestrian', 'rel.occupies', 'st.crosswalk', 'st.on_way', 'st.highway'], derived []
    s9: atoms ['rel.occupies', 'st.lane', 'st.lane_direction', 'st.lane_connectivity', 'st.on_way', 'st.highway', 'st.one_way_roadway'], derived []
    s12: atoms ['st.lane', 'st.lane_direction', 'st.one_way_roadway', 'st.on_way', 'st.highway'], derived []

  Compositions (span → node, as, map):
    s2: NRS_484B_287_1b as exception map {'s': 'p'}

  No effect (span → node, reason; no formula reads it, its witnesses evaluate it beside this rule):
    s2: NRS_484B_287_1a disjoint map {'s': 'p'} — witnesses no_effect_1_target, no_effect_1_node
    s2: NRS_484B_287_1c cumulative map {'s': 'p'} — witnesses no_effect_2_complied, no_effect_2_broken
    s2: NRS_484B_287_1d cumulative map {'s': 'p'} — witnesses no_effect_3_complied, no_effect_3_broken
    s2: NRS_484B_287_1e disjoint map {'s': 'p'} — witnesses no_effect_4_target, no_effect_4_node
    s2: NRS_484B_290_o1 cumulative map {'s': 's', 'p': 'p'} — witnesses no_effect_5_complied, no_effect_5_broken
    s2: NRS_484B_290_o2 cumulative map {'s': 's', 'p': 'p'} — witnesses no_effect_6_complied, no_effect_6_broken
    s2: NRS_484B_290_o3 cumulative map {'s': 's', 'p': 'p'} — witnesses no_effect_7_complied, no_effect_7_broken
    s2: NRS_484B_350_1a cumulative map {'s': 's'} — witnesses no_effect_8_complied, no_effect_8_broken
    s2: NRS_484B_350_1b cumulative map {'s': 's'} — witnesses no_effect_9_complied, no_effect_9_broken

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_283_1a

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"
def vP : Arg := .var "p"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictResponseDeceleration : Term := .param "p.conflict_response_deceleration"
def pFollowingHeadingTolerance : Term := .param "p.following_heading_tolerance"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pPedestrianCrossingConflictClearance : Term := .param "p.pedestrian_crossing_conflict_clearance"
def pPedestrianCrossingConflictHorizon : Term := .param "p.pedestrian_crossing_conflict_horizon"

def zeroMetres : Term := .lit Q.zero .metre

-- TODO(code): class formulas, applicability and obligation — from the node's elements,
-- operationalizations and compositions, using only the claimed names. `.tt` is the placeholder.

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .tt  -- TODO
/-- Class of `p`: ru.aggregate=DEF-NRS-484A-165::pedestrian -/
def clsP : Formula := .tt  -- TODO

/-- Applicability: s4 (condition): When official traffic-control devices are not in place or not in operation,; s8 (trigger): to a pedestrian crossing the highway within a crosswalk; s9 (condition): when the pedestrian is upon the half of the highway upon which the vehicle is traveling or onto which the vehicle is turning, -/
def applicability : Formula := .tt  -- TODO

/-- Obligation: s6 (obligation): shall yield the right-of-way,; s7 (standard): slowing down or stopping if need be so to yield,; s10 (standard): or when the pedestrian is approaching so closely from the opposite half of the highway as to be in danger. -/
def obligation : Formula := .tt  -- TODO

def rule : Rule :=
  { id := "NRS_484B_283_1a"
    laws := ["NRS-484B-283-1a"]
    binders :=
      [ { name := "s", cls := clsS }
      , { name := "p", cls := clsP } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations :=
      [ { standard := "slowing down or stopping if need be so to yield"
          concepts := ["drv.motion.at_rest", "kin.accel_longitudinal", "prim.closest_approach_distance", "prim.closest_approach_within"]
          params := ["p.halt_speed_tolerance", "p.conflict_response_deceleration", "p.pedestrian_crossing_conflict_horizon", "p.pedestrian_crossing_conflict_clearance"]
          convention := "traffic-conflict technique: a need to yield exists where s and p approach within the time-to-collision horizon to a closest-approach centre distance below the conflict clearance; slowing is a longitudinal deceleration above coasting and engine-braking levels; stopping is a sampled speed at the standstill noise floor"
          surrogate := false }
      , { standard := "approaching so closely from the opposite half of the highway as to be in danger"
          concepts := ["prim.closest_approach_distance", "prim.closest_approach_within", "rel.occupies", "st.lane", "st.lane_direction"]
          params := ["p.pedestrian_crossing_conflict_horizon", "p.pedestrian_crossing_conflict_clearance", "p.following_heading_tolerance"]
          convention := "traffic-conflict technique: p, on a lane of h whose direction is opposed to s's lane within the cosine tolerance, is in danger where s and p approach within the time-to-collision horizon to a closest-approach centre distance below the pedestrian conflict clearance"
          surrogate := false } ]
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_283_1a

```

```lean
-- library/TrafficSpecWitness/NRS_484B/NRS_484B_283_1a.lean (as written by the harness)
/-
  Witnesses for NRS_484B_283_1a.

  TODO(code): describe the geometry once built — the carriageway, the bodies, the instants; every
  figure here is the witness's own and appears nowhere in the rule.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_283_1a
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_283_1a

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1, p ↦ 2

/-- `forbid` (violated): Unsignalled marked crosswalk c across two-lane highway h; p walks within c on the lane of s's direction; s approaches in that lane at 12 m/s with constant speed, closest approach to p within the horizon at a centre distance below the clearance. -/
def forbidTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ ]  -- TODO users: Build.user <track> [<classes>] (x, y) <heading> <speed> (halfLen, halfWid, halfHt)
      [ ]  -- TODO structures: Build.rect / Build.lane / Build.point …
      [ ]  -- devices

/-- `permit` (compliant): As forbid, but s decelerates and halts short of c until p has left s's half. -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ ]  -- TODO users: Build.user <track> [<classes>] (x, y) <heading> <speed> (halfLen, halfWid, halfHt)
      [ ]  -- TODO structures: Build.rect / Build.lane / Build.point …
      [ ]  -- devices

/-- `idle` (not_applicable): As forbid, but a pedestrian head directing crossing on c is uncovered, operative and shows walk, so a stop-and-go signal is in operation for c. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ ]  -- TODO users: Build.user <track> [<classes>] (x, y) <heading> <speed> (halfLen, halfWid, halfHt)
      [ ]  -- TODO structures: Build.rect / Build.lane / Build.point …
      [ ]  -- devices

/-- `blind` (unknown): As forbid, but whether p's footprint overlaps c or a lane is not recorded. -/
def blindTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ ]  -- TODO users: Build.user <track> [<classes>] (x, y) <heading> <speed> (halfLen, halfWid, halfHt)
      [ ]  -- TODO structures: Build.rect / Build.lane / Build.point …
      [ ]  -- devices

/-- `branch_1` (violated): s turns right at an unsignalled intersection from a lane that leads into lane l2 of the cross highway h; p is within the crosswalk across h on the lane of l2's direction; s keeps its turning speed toward a closest approach below the clearance within the horizon. -/
def branch_1Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ ]  -- TODO users: Build.user <track> [<classes>] (x, y) <heading> <speed> (halfLen, halfWid, halfHt)
      [ ]  -- TODO structures: Build.rect / Build.lane / Build.point …
      [ ]  -- devices

/-- `branch_2` (not_applicable): As forbid, but a pedestrian overpass is provided at the crossing point, p is on the roadway at that point and s approaches it in conflict: the case conflict_with_vehicle_on_highway of NRS_484B_287_1b holds for p. -/
def branch_2Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ ]  -- TODO users: Build.user <track> [<classes>] (x, y) <heading> <speed> (halfLen, halfWid, halfHt)
      [ ]  -- TODO structures: Build.rect / Build.lane / Build.point …
      [ ]  -- devices

/-- `branch_3` (not_applicable): p stands within c on the far half (lanes opposed to s's direction) and s, travelling at 12 m/s, does not approach p within the horizon below the clearance. -/
def branch_3Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ ]  -- TODO users: Build.user <track> [<classes>] (x, y) <heading> <speed> (halfLen, halfWid, halfHt)
      [ ]  -- TODO structures: Build.rect / Build.lane / Build.point …
      [ ]  -- devices

/-- `no_effect_1_target` (not_applicable): p crosses h mid-block outside every crosswalk in front of s on a road with no signal: NRS_484B_287_1a applies to p, this node does not (p is in no crosswalk). -/
def no_effect_1_targetTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ ]  -- TODO users: Build.user <track> [<classes>] (x, y) <heading> <speed> (halfLen, halfWid, halfHt)
      [ ]  -- TODO structures: Build.rect / Build.lane / Build.point …
      [ ]  -- devices

/-- `no_effect_1_node` (compliant): p crosses within an unsignalled crosswalk on s's half while s approaches and halts before it: this node applies; NRS_484B_287_1a does not (p is within a crosswalk). -/
def no_effect_1_nodeTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ ]  -- TODO users: Build.user <track> [<classes>] (x, y) <heading> <speed> (halfLen, halfWid, halfHt)
      [ ]  -- TODO structures: Build.rect / Build.lane / Build.point …
      [ ]  -- devices

/-- `no_effect_2_complied` (compliant): Between two adjacent intersections whose signals operate, p crosses within a marked mid-block crosswalk with no signal of its own, on s's half; s halts before it. -/
def no_effect_2_compliedTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ ]  -- TODO users: Build.user <track> [<classes>] (x, y) <heading> <speed> (halfLen, halfWid, halfHt)
      [ ]  -- TODO structures: Build.rect / Build.lane / Build.point …
      [ ]  -- devices

/-- `no_effect_2_broken` (not_applicable): Between the same intersections p crosses outside the marked crosswalk in front of s, which brakes. -/
def no_effect_2_brokenTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ ]  -- TODO users: Build.user <track> [<classes>] (x, y) <heading> <speed> (halfLen, halfWid, halfHt)
      [ ]  -- TODO structures: Build.rect / Build.lane / Build.point …
      [ ]  -- devices

/-- `no_effect_3_complied` (compliant): At an unsignalled intersection p crosses along its crosswalk on s's half; s halts before it. -/
def no_effect_3_compliedTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ ]  -- TODO users: Build.user <track> [<classes>] (x, y) <heading> <speed> (halfLen, halfWid, halfHt)
      [ ]  -- TODO structures: Build.rect / Build.lane / Build.point …
      [ ]  -- devices

/-- `no_effect_3_broken` (not_applicable): At the same intersection p crosses diagonally through its middle, overlapping no crosswalk, while s approaches and brakes. -/
def no_effect_3_brokenTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ ]  -- TODO users: Build.user <track> [<classes>] (x, y) <heading> <speed> (halfLen, halfWid, halfHt)
      [ ]  -- TODO structures: Build.rect / Build.lane / Build.point …
      [ ]  -- devices

/-- `no_effect_4_target` (not_applicable): At an intersection whose operating pedestrian heads authorize diagonal crossing, p crosses diagonally under walk while s waits: NRS_484B_287_1e applies to p, this node does not (signals in operation). -/
def no_effect_4_targetTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ ]  -- TODO users: Build.user <track> [<classes>] (x, y) <heading> <speed> (halfLen, halfWid, halfHt)
      [ ]  -- TODO structures: Build.rect / Build.lane / Build.point …
      [ ]  -- devices

/-- `no_effect_4_node` (compliant): p crosses within an unsignalled crosswalk on s's half where no device authorizes a diagonal crossing; s halts: this node applies, NRS_484B_287_1e does not. -/
def no_effect_4_nodeTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ ]  -- TODO users: Build.user <track> [<classes>] (x, y) <heading> <speed> (halfLen, halfWid, halfHt)
      [ ]  -- TODO structures: Build.rect / Build.lane / Build.point …
      [ ]  -- devices

/-- `no_effect_5_complied` (compliant): p, carrying a white cane (ru.pedestrian_with_white_cane_or_guide_animal), crosses within an unsignalled crosswalk on s's half; s halts before the crosswalk. -/
def no_effect_5_compliedTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ ]  -- TODO users: Build.user <track> [<classes>] (x, y) <heading> <speed> (halfLen, halfWid, halfHt)
      [ ]  -- TODO structures: Build.rect / Build.lane / Build.point …
      [ ]  -- devices

/-- `no_effect_5_broken` (violated): As complied, but s drives on at constant speed toward a closest approach to p below the clearance within the horizon. -/
def no_effect_5_brokenTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ ]  -- TODO users: Build.user <track> [<classes>] (x, y) <heading> <speed> (halfLen, halfWid, halfHt)
      [ ]  -- TODO structures: Build.rect / Build.lane / Build.point …
      [ ]  -- devices

/-- `no_effect_6_complied` (compliant): p, carrying a white cane, is within an unsignalled crosswalk in s's path ahead on s's half; s comes to a full stop. -/
def no_effect_6_compliedTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ ]  -- TODO users: Build.user <track> [<classes>] (x, y) <heading> <speed> (halfLen, halfWid, halfHt)
      [ ]  -- TODO structures: Build.rect / Build.lane / Build.point …
      [ ]  -- devices

/-- `no_effect_6_broken` (violated): As complied, but s does not stop and keeps its speed toward a closest approach below the clearance within the horizon. -/
def no_effect_6_brokenTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ ]  -- TODO users: Build.user <track> [<classes>] (x, y) <heading> <speed> (halfLen, halfWid, halfHt)
      [ ]  -- TODO structures: Build.rect / Build.lane / Build.point …
      [ ]  -- devices

/-- `no_effect_7_complied` (compliant): p, carrying a white cane, crosses within an unsignalled crosswalk on s's half; s halts and waits until p is clear. -/
def no_effect_7_compliedTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ ]  -- TODO users: Build.user <track> [<classes>] (x, y) <heading> <speed> (halfLen, halfWid, halfHt)
      [ ]  -- TODO structures: Build.rect / Build.lane / Build.point …
      [ ]  -- devices

/-- `no_effect_7_broken` (violated): As complied, but after halting s proceeds at speed while p is still in front of it, toward a closest approach below the clearance within the horizon. -/
def no_effect_7_brokenTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ ]  -- TODO users: Build.user <track> [<classes>] (x, y) <heading> <speed> (halfLen, halfWid, halfHt)
      [ ]  -- TODO structures: Build.rect / Build.lane / Build.point …
      [ ]  -- devices

/-- `no_effect_8_complied` (compliant): A school crossing guard governing s's lane directs stop while p crosses within the unsignalled crosswalk on s's half; s halts. -/
def no_effect_8_compliedTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ ]  -- TODO users: Build.user <track> [<classes>] (x, y) <heading> <speed> (halfLen, halfWid, halfHt)
      [ ]  -- TODO structures: Build.rect / Build.lane / Build.point …
      [ ]  -- devices

/-- `no_effect_8_broken` (violated): As complied, but s drives on without slowing toward a closest approach to p below the clearance within the horizon. -/
def no_effect_8_brokenTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ ]  -- TODO users: Build.user <track> [<classes>] (x, y) <heading> <speed> (halfLen, halfWid, halfHt)
      [ ]  -- TODO structures: Build.rect / Build.lane / Build.point …
      [ ]  -- devices

/-- `no_effect_9_complied` (compliant): After halting at the guard's stop, s stays at rest while p crosses within the unsignalled crosswalk on s's half. -/
def no_effect_9_compliedTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ ]  -- TODO users: Build.user <track> [<classes>] (x, y) <heading> <speed> (halfLen, halfWid, halfHt)
      [ ]  -- TODO structures: Build.rect / Build.lane / Build.point …
      [ ]  -- devices

/-- `no_effect_9_broken` (violated): After halting at the guard's stop, s moves off at speed toward p, still on s's half, closest approach below the clearance within the horizon. -/
def no_effect_9_brokenTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ ]  -- TODO users: Build.user <track> [<classes>] (x, y) <heading> <speed> (halfLen, halfWid, halfHt)
      [ ]  -- TODO structures: Build.rect / Build.lane / Build.point …
      [ ]  -- devices

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_283_1a"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1), ("p", 2)]
    expected := expected
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["rel.occupies"]
  , witness "branch_1" branch_1Trace .violated
  , witness "branch_2" branch_2Trace .notApplicable
  , witness "branch_3" branch_3Trace .notApplicable
  , witness "no_effect_1_target" no_effect_1_targetTrace .notApplicable
  , witness "no_effect_1_node" no_effect_1_nodeTrace .compliant
  , witness "no_effect_2_complied" no_effect_2_compliedTrace .compliant
  , witness "no_effect_2_broken" no_effect_2_brokenTrace .notApplicable
  , witness "no_effect_3_complied" no_effect_3_compliedTrace .compliant
  , witness "no_effect_3_broken" no_effect_3_brokenTrace .notApplicable
  , witness "no_effect_4_target" no_effect_4_targetTrace .notApplicable
  , witness "no_effect_4_node" no_effect_4_nodeTrace .compliant
  , witness "no_effect_5_complied" no_effect_5_compliedTrace .compliant
  , witness "no_effect_5_broken" no_effect_5_brokenTrace .violated
  , witness "no_effect_6_complied" no_effect_6_compliedTrace .compliant
  , witness "no_effect_6_broken" no_effect_6_brokenTrace .violated
  , witness "no_effect_7_complied" no_effect_7_compliedTrace .compliant
  , witness "no_effect_7_broken" no_effect_7_brokenTrace .violated
  , witness "no_effect_8_complied" no_effect_8_compliedTrace .compliant
  , witness "no_effect_8_broken" no_effect_8_brokenTrace .violated
  , witness "no_effect_9_complied" no_effect_9_compliedTrace .compliant
  , witness "no_effect_9_broken" no_effect_9_brokenTrace .violated ]

end TrafficSpecWitness.NRS_484B_283_1a

```

Run exactly this command, nothing more and nothing else:

```
python -m harness gate --run_id full221-1206-2226 --node_id NRS_484B_283_1a
```

It prints the verdict and its details. The verdicts on your files: SCOPE_VIOLATION, BUILD_FAIL, UNSOUND, CHECK_FAIL, UNANCHORED_VARIABLE, DECLARATION_MISMATCH, SCOPE_NARROWED, UNEXPRESSED, UNCLAIMED_ATOM, UNUSED_CLAIM, BARE_LITERAL, WITNESS_FAIL, VACUOUS, PARAM_MISMATCH, GATE_TIMEOUT, OK. `INFRA` is not one: the toolchain or the run did not let the gate judge your files. Budget: 6 runs; the harness re-runs the gate itself after you stop, on the files as they are then.


## Access

- You **edit** `/scratch/fsw/portfolios/av/projects/av_alpamayo_reasoning/users/wcong/WorldModelSpec/.worktrees/full221-v4/WorldModelSpec/pipeline/traffic-spec-agent/library/TrafficSpec/Rules/NRS_484B/NRS_484B_283_1a.lean` and `/scratch/fsw/portfolios/av/projects/av_alpamayo_reasoning/users/wcong/WorldModelSpec/.worktrees/full221-v4/WorldModelSpec/pipeline/traffic-spec-agent/library/TrafficSpecWitness/NRS_484B/NRS_484B_283_1a.lean` with the Edit and Write tools, and write
  `task_result.md` (and, when you report a concept, `dependency_defect.json`; when you finish on
  `OK` with a doubt left open, `node_report.json`) in your working directory. Nothing else is
  writable.
- You **may read**, with the Read tool and by absolute path, the Core files under `/scratch/fsw/portfolios/av/projects/av_alpamayo_reasoning/users/wcong/WorldModelSpec/.worktrees/full221-v4/WorldModelSpec/pipeline/traffic-spec-agent/library/TrafficSpec/Core`
  when a question is not answered by the surface above (a primitive's exact reading of a field, a
  tolerance's sense). Read the one file that answers it; do not page through Core to re-derive
  what the surface already states. Core is frozen: you never edit it, and you never work around
  it. Nothing else is readable: not the harness, not other nodes' files beyond the example above,
  not the readings, the ontology or the law corpus. The gate is the interface to the harness; the
  node is the interface to the law.
- The **shell runs exactly one command**, the gate command below, as written: it runs from your
  working directory, so it needs no `cd`. Any other command — `cat`, `sed`, `grep`, `lake`,
  `python`, a redirection, a second command after `&&` — is denied and wastes a turn. If the
  gate's behaviour surprises you, report it in `task_result.md`, and where it shaped the rule you
  finish with, also as a doubt in `node_report.json`; do not re-implement the gate.

## How evaluation reads a built scene

- Three values. An atom whose scene field is `none` is **unknown**, never false; a formula over
  an unknown atom is unknown unless another operand decides it (`and` with a false, `or` with a
  true). `idle` therefore needs a decided-false applicability, not an unobserved one; `blind`
  needs the masked atom to be the one that decides.
- `Build.user` sets position, heading, velocity, speed and extent; every other field
  (`sig`, `posture`, `occupants`, …) is set with `withSignals`/`withKin` or `{ u with … }`.
  `Build.scene` derives occupancy from the polygons unless `occupies` is given; a body across two
  regions is stated, since a reference point lies in one polygon.
- A binder is grounded to a track by `grounding`; a quantifier ranges over the scene's regions,
  devices or users of the kind named. A region that must exist for a leaf to speak is built.
- A lookback reaches no further than the trace's first observation: `holdsFor` is false until its
  length has passed since it (for a `.path` window, until the subject has travelled that distance),
  `since`, `onceWithin` and `atLast` read only the observations the trace holds, and `rises` is
  false at the first observation. Pad the trace (`Build.pad`) or set `window` to the instants the
  witness speaks about.
- The time or heading change since a condition that has never held is undefined, not zero. Where a
  rule requires such a start, its formula checks that the start exists before relying on the
  quantity.
- `durationWithin w step φ .gt bound` counts, in the window of length `w` behind the observation,
  the interval since each previous observation: as held where φ is true at its end and the interval
  is at most `step`, as not held where φ is false there and the interval is at most `step`, as
  either where φ is unknown there or the interval is longer, and the part of the window before the
  trace starts as not held. It is true where even the least count is more than `bound`, false where
  even the greatest is not (equal is not more), unknown otherwise (`samplingGap`, φ's reasons). Its
  `step` is the run's reviewed step parameter, taken as for `headingSince` (hard rule 4). Core marks
  every verdict that reads it `sampled_duration`; the rule declares nothing for it.
- The episode verdict aggregates the instants: violated if any instant is violated, else unknown
  if any is unknown, else compliant if any is compliant, else not applicable. A `permit` witness
  with one violated instant fails, and one with an unknown instant reports unknown.
- The rule's `manifest` in a witness is `Build.manifest` (all observed) or
  `Build.manifest ["<atom id>", …]` (those absent) — the `blind` witness masks the node's
  `masked` ids and nothing else.

## Hard rules

1. **Two files.** Edit `/scratch/fsw/portfolios/av/projects/av_alpamayo_reasoning/users/wcong/WorldModelSpec/.worktrees/full221-v4/WorldModelSpec/pipeline/traffic-spec-agent/library/TrafficSpec/Rules/NRS_484B/NRS_484B_283_1a.lean` and `/scratch/fsw/portfolios/av/projects/av_alpamayo_reasoning/users/wcong/WorldModelSpec/.worktrees/full221-v4/WorldModelSpec/pipeline/traffic-spec-agent/library/TrafficSpecWitness/NRS_484B/NRS_484B_283_1a.lean` only; their paths and the namespace
   `TrafficSpec.Rules.NRS_484B_283_1a` are derived from the node id and are not yours to choose. Declare
   every definition with `def`, never `private def`: each file has its own namespace, and every
   part of a rule or a witness stays reachable to the tools that inspect it.
2. **The rule declares what the node declares.** `laws`, `binders` (names, order), `assumptions`,
   `intentions`, `facts`, `operationalizations`, `residues`, `surrogate`, `abstractions` are the skeleton's; leave them
   (`abstractions` lists the ids of the record's `abstraction` narrowings: the rule is partial coverage). A residue is the
   plan's: words nothing carries. Where the record leaves the writing of a span the node carries
   open, you choose only among meanings its words already allow, and you declare each such choice
   — the formulas state the span more narrowly than its words — as a **narrowing**
   `{ span := "<span id>", why := "<why>", kind := "reading" }` in `narrowings`, and the header
   comment explains it. Where the span's words cannot be stated at
   all — no atom denotes them (`kind := "no_atom"`) or the language has no operator for them
   (`kind := "no_operator"`) — you declare that instead of a reading: the gate returns the node
   as `UNEXPRESSED` for the repair session to withdraw the span as a gap or re-map it, and a
   second such declaration on the same span files the gap with your words; a reading written
   around a missing operator is not a narrowing. `no_atom` means no atom of the surface can carry
   the words. Words that an atom of the surface can carry, but which the node does not claim, are a
   defect of the node's mapping: you never declare `no_atom` on them and never write them with that
   atom; the node is wrong, and you report it. The gate holds every narrowing to a span of the
   node's duty or its standards; a span that decides when the rule applies (a trigger, subject,
   condition or exception) is never narrowed, nor written with a weaker fact than the qualified one
   the record states: it is carried as the node maps it, or the node is wrong and you report it. Your narrowings are kept on the rule's record and shown to every later planning and repair
   session; a choice written only in prose is lost. `narrowings` holds only the readings you chose: the record's own
   narrowings, its observable readings included, are the plan's and are never restated there.
3. **Formulas use only claimed names.** Every atom, primitive and concept in `applicability`, the
   binder classes and `obligation` is claimed by an element or operationalization of the node,
   and every claimed name is used. Arguments are the node's binders, quantifier variables, or
   enumeration spellings from the Core surface. A claim of an aggregate is written as the
   atom `ru_aggregate` with the binder and the aggregate's id (what follows `=` in the claim)
   as its literal argument: the id, never the classes it covers.
3b. **Every quantified variable is anchored.** A region, device or user the rule quantifies over
   must be related to a binder through the formula — an anchoring relation (`rel_occupies` (a road user's footprint overlaps a lane / region) or `st_region_geometry` (the reference point and the boundary polygon of a structure region in the world frame) (or an accessor of one)) between a
   binder and the variable, a relation to a variable that is itself anchored, a relation to a
   binder, or a comparison that reads both. A quantifier with no such tie asks whether any entity
   of the scene qualifies, and the gate returns `UNANCHORED_VARIABLE`. Each formula anchors its own
   variables: the applicability, the obligation, each binder's class and each case's `when` and
   `shown` are checked apart, sharing only the binders, so a relation in another formula — even on a
   variable of the same name — anchors nothing here. A `.same` under an odd number of negations
   (`.not`, or the antecedent of `.implies`) inside the variable's own quantifier ties nothing: that
   a variable is not some road user places it nowhere. If the node claims no
   anchoring atom, the node is wrong: report it. A region kind the record names is written as
   named: where a kind is refined by others, a quantifier over it covers them, and no exclusion the
   record does not state is added.
3c. **One region across formulas.** The applicability and the obligation are separate formulas: a
   region bound in one is not in scope in the other. Where the obligation speaks of the region the
   applicability selected, write in it the record's whole selection of that region again, with
   every relation and declared intention that fixed it, so that it denotes the same region; a shared
   variable name alone never makes two regions the same, and a quantifier over the kind alone never
   replaces the record's whole selection. A `lifts_duty` exception whose words exclude some of the
   selected regions and not others — it speaks of the selected region itself, of a property or
   relation that one region has and another lacks — belongs to that selection: where the obligation
   quantifies over the selected regions again, it carries the exception, negated, for each region,
   so a region the exception excludes never raises the duty, while a region it does not exclude may
   make the rule apply. An exception that speaks of the whole rule or of a road user, not of the
   selected region, is no part of the selection: it stays in the applicability alone, as rule 6
   places it. Keep the quantifier the record states over the selected
   regions: where the record requires the duty at each region selected, write it for every selected
   region; where it allows a choice among them, keep the choice. A record that leaves either open
   is the record's defect: report it.
4. **Parameters, not values.** A quantity enters as `.param "<name>"` from the node's `params`.
   The only literals are zero, enumeration spellings, and the node's declared `literals`, each
   written through the `Units` constructor of its unit (`Units.<unit> <figure>`). What a formula
   may not say is listed with the formula language; the gate returns `CHECK_FAIL` on it.
   For `headingSince`, a shared concept takes the step bound through its own time formal; a rule
   uses exactly the reviewed step parameter named by the run's acquisition profile. Do not
   introduce a literal, alias, or expression for that bound.
5. **Standards are the node's operationalizations**, nothing else: the concept and parameters
   named there, no substitute.
6. **Compositions follow the node's `as`.** `exception`: `.not (.ruleApplies "<id>" map)` in the
   applicability; `condition`: `.ruleApplies "<id>" map` in the applicability; `compliance`:
   `.rule "<id>" map` where the node places it; `unless`: `.not (.ruleApplies "<id>" map)`
   conjoined into the formula of the span named in `scopes` (an exception or condition), so that
   span's content does not hold where that rule applies and the applicability as a whole is
   untouched. `map` binds every binder of the composed rule; a
   binder the node has no variable for is bound by `.existsUser "<var>" (…)` around the
   composition. You never inline another rule's content. A claimed concept is called through
   `.derived` or `Term.quantity`, never reimplemented with its atoms, measurements or thresholds;
   the gate checks raw formulas for copies of accepted concept bodies. If the record maps to
   atoms content that an existing rule or concept must supply, report the mapping defect for
   planning instead of silently copying it or adding an undeclared dependency.
   A `definition` composition is no call:
   it records words borrowed from a source text, shown whole below the node, and the elements
   naming its span in `source_spans` write their meaning with their own atoms; never write
   `.rule` or `.ruleApplies` for it. A `no_effect` entry makes no call of its own: its rule is called
   only where an `exception`, `condition`, `compliance` or `unless` composition of the record names
   it; its witnesses evaluate that rule beside the node. A node's own `exception` span is written as
   `exception_kinds` records it: `meets_duty` in the obligation, beside the duty
   (`.or <duty> <exception>`), so acting that way complies; `lifts_duty` in the applicability,
   negated, so the rule does not apply there.
6a. **Observable readings.** A span the node reads through conduct (`kind: "observable_reading"`
   in its narrowings) is written from its element's atoms as any span is. It is the plan's
   narrowing, already on record: you do not restate it, and you never declare one the node does not.
   A declared intention the node carries (`intentions`) is the formula `intent` of the subject binder
   and the region the element of its place's span binds, read at the judged observation or in a window
   behind it, never in a window ahead. A declared fact the node carries (`facts`) is the formula
   `.fact "<id>" [.var "<road user>"]`, `.fact "<id>" [.var "<a>", .var "<b>"]` for a pair of
   road users in the order the fact's meaning names them, `.fact "<id>" [.var "<road user>", .var
   "<region>"]` for a road user at a region, or `.fact "<id>" [.var "<region>"]` for a region's map
   record, each a bound road user or region as its subjects state; it is true or false as the trace
   declares it and unknown where the trace does not, so write it where the words put it and join it
   as they join it, never in place of a signal the words name and never where the words name none.
   A witness that needs it declares it in its scenes (`facts := [Build.fact "<id>" [track] true]`,
   `Build.fact "<id>" [] true [region]` for a region's, or `Build.withFacts`); a scene that declares
   nothing leaves it unknown, and a region's fact has one value at every scene that declares it.
6b. **The occasion of an act.** Where the node declares `occasion`, write a span read
   `at_recognition` at the declared recognition point. For `boundary: "window"`, write one read
   `some_moment` as `.onceWithin .time W s (.and U φ)`, and one read `throughout` as `.not
   (.onceWithin .time W s (.and U (.not φ)))` (no counterexample observed while the act is under
   way; it does not by itself establish that the act occurred), with `W` the occasion's `window`
   parameter, `s` the subject and `U` the formula of the `under_way` element, written from its atoms
   like any element and never `.tt`. For `boundary: "event"`, write the onset formula from the
   record's `onset` element and read `some_moment` or `throughout` over the declared act stretch
   from its observed onset to the recognition being judged, respecting the concept contract's
   extent. Use the declared onset of that occurrence; a fixed-length window, an unrelated edge, or
   an earlier occurrence is no substitute. Use the available operators only where their semantics
   express that boundary and quantification. Spans joined by `.and` and read at the same occasion
   are read together, so a `some_moment` reading requires one common observation for their
   conjunction, not different observations for its parts. Read `U` only as the record maps it. The
   contract states how long the act concept holds and what ends it; do not infer an event act's
   extent from a window. Where the record uses the act as an event, judge it once at its declared
   recognition, using `.rises (<act>)` for recognition represented by the concept becoming true.
   Inputs missing or uncertain within the recording leave the dependent expression unknown where
   Core cannot decide it; history before the recording is not counted, so a search decides from what
   the recording holds. Other branches may still decide the verdict. Where the declared boundary or
   quantification cannot be expressed, report `no_operator` on its words instead of inventing a
   window. A named occasion `gap` follows that same route. A concept declaring `act` must implement
   the boundary its record states: its window formal is the actual look-back length for a window
   boundary, and its declared onset supplies the boundary for an event act. The
   `occasion_<span>_outside` witness places the span only outside the declared act stretch.
6c. **A duty with a history bound.** Where the node's `obligation` states a history bound, a search
   into the past ends exactly where the record says and nowhere else. Do not invent a history
   boundary from the recording's start, a subject's first observation, or a cumulative quantity
   whose origin is the recording's start. Preserve any event, time or distance window the record
   requires. A path length since the trace began is refused inside a search into the past. Each atom
   and primitive is used only as its contract states. Where the plan declares a history-boundary
   scenario, its witness is a trace in which the duty arises, the history the bound needs begins
   before the recording and the act is unrecorded; its `boundary` names the history the trace lacks,
   and it expects the verdict the recording alone decides. No witness is unknown for the trace's
   start or end. A history-boundary witness checks the verdict under the recording-relative
   semantics; it does not establish that the recording contains the complete event or the context
   the law requires.
6d. **Rule-set operators, cases and permissions follow the node's `rule_sets`, `cases` and
   `permission`.** `required_by`: `.requiredBy .<conduct> "<who>"`; `lawful`: `.lawful .every "<who>"`,
   `.lawful (.subjectClass "<aggregate>") "<who>"`, `.lawful (.asClass "<aggregate>") "<who>"`,
   `.lawful (.purpose .<purpose>) "<who>"` or `.lawful (.asClassPurpose "<aggregate>" .<purpose>) "<who>"`,
   where the node places the span; `who` is a binder, or a road user you quantify over around it.
   A composition that names a `case` is `.ruleCase "<id>" "<case>" map` in place of `ruleApplies`.
   A case is `cases := [{ name := "<name>", kind := .requires .<conduct> | .permits,
   shown := …, when := … }]`: `shown`, over the binders, is the subject showing the conduct (or the
   permitted act) as the obligation reads it; `when` narrows the node's applicability to the
   situation the record gives, and follows every exception of the duty. A case on a span that an
   `unless` composition scopes conjoins that suspension into its `when` (`.not (.ruleApplies "<id>"
   map)`, or `.not (.ruleCase "<id>" "<case>" map)` where the composition names a case), so the case
   does not hold where the composed rule applies; its witness `unless_<case>` (as the record names
   it) is a trace on which that rule applies to the road users the map binds and the case's situation
   otherwise holds. A permission node sets
   `permission := true` and `obligation := .tt`. The node's `purposes` are `purposes := [.<purpose>]`. A witness of a rule that reads a rule-set operator
   names in `setMembers` the small rules it ranges over there (binders, applicability, obligation
   and cases), so the witness does not depend on the library. A rule that declares a case has
   witnesses exercising its controls: for a `requires` case, one expecting `violated` where the
   case holds and the conduct is not shown, one expecting `compliant` where it is shown, one where
   the classes hold and the applicability does not and, where the node has a `meets_duty` exception
   span, one where the exception removes the duty; for a `permits` case (on an exception span, a
   `meets_duty` one, its `when` the exception's situation), one expecting `compliant` where the
   case holds and the act is shown, and one outside the applicability. A case requiring a halt has
   the three paired witnesses the record names (`stop_<case>_halt`, `_drive`, `_creep`): one external
   situation, only the subject's motion differing. A declared purpose has its two paired witnesses
   (`purpose_<purpose>_…`): only the subject's motion, or only the devices, differing.
7. **Witnesses are built, not described.** Each scenario is a `Scenario` built with the `Build.*`
   constructors from the node's narrative: `forbid` expects violated, `permit` compliant, `idle`
   not applicable, `blind` unknown with the masked atoms absent in its manifest. A scenario
   names the instants it speaks about (`window`) when the rule looks back in time. The planned
   scenarios are the minimum, not the set: the gate's adequacy rule fails the rule when a leaf
   moves no decided witness, and a duty with alternatives (two devices, two ways to comply, an
   exception with two limbs) has leaves the planned scenes never reach. Add `branch_<n>`
   witnesses, each expecting `violated` or `compliant`, or `not_applicable` where it shows a
   situation the words exclude from the duty, with a one-line narrative in a comment, until every
   leaf is exercised; they are the rule's tests, yours to write, not evidence of the reading. Every
   scenario the node plans (`branch_<n>`, `occasion_<span>`) is a witness of that name with the
   planned verdict. A fact the source does not observe is unknown, never made false to reach
   `not_applicable`. Literal values of one atom's enumeration tested in separate disjuncts count as
   one leaf: one scene exercises them.
8. **No history of your own.** The trace is a list of built scenes; you do not read captures,
   and you do not import anything but `TrafficSpec.Core.Language.Rule` in the rule file and the rule plus
   `TrafficSpec.Core.Evidence.Builders` in the witness file. A sign whose legend states no
   restriction carries `conditions := some {}`; `none` is a legend not read, on which every
   condition is unknown. A relation Core computes from the scene is never supplied; supply only one
   it cannot compute (the gate fails a witness that supplies one Core computes).
9. **Closed, total values.** No `sorry`, `admit`, `axiom`, `unsafe`, `partial`, `opaque`,
   `implemented_by`, `extern`, `native_decide`, `panic!`, `#eval`, `run_cmd`, `initialize` or `elab`
   anywhere in the two files; the rule is
   data and the gate checks its axioms.
10. **The gate decides.** Run it after each edit. Its verdict is the only acceptance signal; your
   own reading of your code is not.

## Procedure

Decide from the surface, then write; the surface is the API, the example is the style.

1. Read the node. List the atoms, primitives and concepts it claims and the parameters it names;
   pair each with the accessor, primitive or catalogue line of the surface that carries it.
2. Write the rule in one pass: binders → class formulas from `class_elements`; applicability from
   the trigger/condition elements; obligation from the obligation elements and
   operationalizations; compositions as `.rule`/`.ruleApplies`. Replace every `TODO` and `.tt`.
3. Write the four witnesses from the narratives, against the reading's values.
4. Run the gate. On `BUILD_FAIL`, `UNSOUND` or `CHECK_FAIL`, fix the Lean. On
   `UNANCHORED_VARIABLE`, tie the variable to a binder with a claimed anchoring atom, or report
   that the node claims none. On
   `DECLARATION_MISMATCH`, `UNCLAIMED_ATOM`, `UNUSED_CLAIM` or `BARE_LITERAL`, fix the rule
   against the node once; if the verdict persists, the node and the blueprint disagree — end the session
   and report it. On `WITNESS_FAIL`, first decide whether the witness or the formula is wrong
   against the node's narrative, then fix that one. On `VACUOUS`, a leaf does no work in any
   witness: either a witness must exercise it or the formula carries an atom the node should not
   have claimed — report the second case, do not delete the atom.
5. Finish on `OK`, or when the budget is spent, or when the node itself is wrong.

## Output

The two files, and `task_result.md` with: the final verdict; each gate run's verdict and what
changed after it; every choice the node left open and what you chose; **Why I finished**. If the
node is wrong, say which span, why, and what the plan agent must change.

**A concept that is wrong.** If a concept the node calls, directly or through another concept,
computes on a situation what its own contract excludes, write `dependency_defect.json`: the JSON object `{"concept_id": "<id>", "contract_words": "<its contract's words that decide it, verbatim>",
"kind": "holds_wrongly | fails_wrongly | undecided" (a quantity: "value_wrongly | undecided"), "situation": "<one sentence>",
"contract_verdict": "holds | fails"` (a quantity: `"contract_value": {"lo": [<value>, "<unit>"], "hi": [<value>, "<unit>"]}`)`,
"instance": {"literals": {...}, "nats": {...}, "params": {"<parameter>": [<value>, "<unit>"]}}, "grounding": {"<track formal>": <track id>},
"regions": {"<region formal>": <region id>},
"trace": {"scenes": [...]}, "at": <timestamp of a scene, ms>}`
— and finish. The harness runs the concept on your trace and an adjudicator judges the report by
the concept's contract before anything is charged; a report it does not uphold is your session's
defect, and the gate's verdict stands.

**A doubt you finish on `OK` with.** A node you know to be wrong is not finished on `OK`: you end
the session and report it as above. Where you finish on `OK` and a doubt remains that you could not
settle — whether the record maps a span's words as they read, or whether the form the gate accepted
states what the record states — write `node_report.json`: the JSON object
`{"doubts": [{"span": "<span id>", "why": "<the span's words, the record's reading, the written rule, and the possible discrepancy>", "check": "<what the reviewer must decide>"}]}`,
one entry per span. A doubt is not a reading: it never lets you write a span otherwise than as the
node maps it, nor narrow a span the gate does not let you narrow; such a choice makes the node
wrong, and you end the session and report it. The harness shows each doubt to the operator and
records it for later review; the report changes no verdict and uses no additional gate attempt.
For an `OK` session, a doubt written only in `task_result.md` does not reach the operator or review.

## Finish

Finish on `OK` with `task_result.md` written, or when the budget is spent, or when the node is
wrong. Never edit the blueprint, the ontology, Core, or another node's files.


## Where to write

Working directory: `/scratch/fsw/portfolios/av/projects/av_alpamayo_reasoning/users/wcong/WorldModelSpec/.worktrees/full221-v4/WorldModelSpec/pipeline/traffic-spec-agent/results/full221-1206-2226/iter-003/code/NRS_484B_283_1a`. Write `task_result.md` there.
