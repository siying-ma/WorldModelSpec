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
 "node_id": "NRS_484B_208_1",
 "law_refs": [
  "NRS-484B-208-1"
 ],
 "subject": {
  "binder": "s",
  "class_elements": [
   "ru.aggregate=DEF-NRS-484A-130::motor_vehicle"
  ]
 },
 "segmentation": [
  {
   "id": "s1",
   "text": "1. Except as otherwise provided in subsection 2,",
   "role": "boilerplate"
  },
  {
   "id": "s2",
   "text": "on a controlled-access highway",
   "role": "condition"
  },
  {
   "id": "s3",
   "text": "which has two or more clearly marked lanes for traveling in the same direction,",
   "role": "condition"
  },
  {
   "id": "s4",
   "text": "a driver may not continue to operate",
   "role": "obligation"
  },
  {
   "id": "s5",
   "text": "a motor vehicle",
   "role": "subject"
  },
  {
   "id": "s6",
   "text": "in the extreme left lane",
   "role": "condition"
  },
  {
   "id": "s7",
   "text": "if the driver knows, or reasonably should know,",
   "role": "condition"
  },
  {
   "id": "s8",
   "text": "that he or she is traveling at a rate of speed which is less than the posted speed limit",
   "role": "condition"
  },
  {
   "id": "s9",
   "text": "for that portion of the controlled-access highway",
   "role": "condition"
  },
  {
   "id": "s10",
   "text": "and is being overtaken in that lane from the rear",
   "role": "condition"
  },
  {
   "id": "s11",
   "text": "by a motor vehicle traveling at a higher rate of speed.",
   "role": "condition"
  },
  {
   "id": "s12",
   "text": "2. The requirements of subsection 1 do not apply: (a) To a driver operating a motor vehicle that is:",
   "role": "boilerplate"
  },
  {
   "id": "s13",
   "text": "(1) Overtaking another vehicle proceeding in the same direction;",
   "role": "exception"
  },
  {
   "id": "s14",
   "text": "(2) Preparing for a left turn",
   "role": "exception"
  },
  {
   "id": "s15",
   "text": "at an intersection;",
   "role": "exception"
  },
  {
   "id": "s16",
   "text": "(3) Traveling in a lane designated for the use of high-occupancy vehicles pursuant to NRS 484A.460,",
   "role": "exception"
  },
  {
   "id": "s17",
   "text": "if the driver complies with the requirements to travel in such a lane",
   "role": "exception"
  },
  {
   "id": "s17r",
   "text": "[DEF-NRS-484A-460-2, NRS-484B-323-1];",
   "role": "reference"
  },
  {
   "id": "s18",
   "text": "or (4) Engaged in the construction, maintenance or repair of the highway, including, without limitation, the removal of snow.",
   "role": "exception"
  },
  {
   "id": "s19",
   "text": "(b) When traffic conditions, inclement weather, obstructions or hazards make it necessary to drive in the extreme left lane.",
   "role": "standard"
  },
  {
   "id": "s20",
   "text": "(c) When compliance with an official traffic control device or the directions given by a peace officer makes it necessary to drive in the extreme left lane.",
   "role": "exception"
  },
  {
   "id": "s21",
   "text": "(d) To the driver of an authorized emergency vehicle",
   "role": "exception"
  },
  {
   "id": "s22",
   "text": "in the course of his or her official duties.",
   "role": "exception"
  },
  {
   "id": "s23",
   "text": "(e) To a driver operating a motor vehicle within the geographical limits of a city or town.",
   "role": "exception"
  }
 ],
 "elements": [
  {
   "span": "s2",
   "atoms": [
    "st.controlled_access",
    "st.highway",
    "st.on_way",
    "rel.occupies",
    "st.lane"
   ],
   "derived": [],
   "justification": "DEF-NRS-484A-060: a controlled-access highway is a highway to which persons have \"no legal right of access except at such points only\" as a public authority determines; st.controlled_access denotes \"a highway with access only at designated points, and its entrance and exit lanes\". The subject is anchored on it: the lane it occupies (rel.occupies: \"a road user's footprint overlaps a lane / region\") lies on that way (st.on_way: \"the public way (a highway region) a structure region lies on\"); st.highway is the kind of the way argument (\"the entire public way between its boundary lines\"). Not a stand-in: st.on_way is not read as nearness to a way, and st.highway is not read as the roadway."
  },
  {
   "span": "s3",
   "atoms": [
    "st.lane",
    "st.lane_adjacency",
    "st.lane_marking"
   ],
   "derived": [],
   "justification": "\"lanes for traveling in the same direction\": st.lane_adjacency carries \"the count of lanes in that direction\", read on the lane the subject occupies and compared with the stated figure two (a literal). \"clearly marked\" follows the ontology's reading of a clearly marked marking: the side the extreme left lane shares with its right neighbour carries a painted line (st.lane_marking type broken, solid, double_solid, solid_broken or dotted); curb and none are no painted marking, and an unobserved marking is unknown. Not a stand-in: lane_adjacency is not read as the marking between lanes; the marking is read by its own atom."
  },
  {
   "span": "s4",
   "atoms": [
    "rel.occupies",
    "st.lane",
    "kin.time"
   ],
   "derived": [],
   "justification": "\"may not continue to operate\" forbids the motor vehicle's staying in the extreme left lane under the conditions: its footprint overlapping that lane (rel.occupies: \"a road user's footprint overlaps a lane / region\"). \"continue\" is read over a time window behind the judged observation (kin.time: \"instant of observation of a scene\"), of length p.left_lane_continuation_time: the duty is violated where every condition, the subject in the lane included, has held throughout that window. \"operate\" and \"a driver\" are read through the vehicle's controlled presence in the lane, whoever controls it."
  },
  {
   "span": "s5",
   "atoms": [
    "ru.aggregate=DEF-NRS-484A-130::motor_vehicle"
   ],
   "derived": [],
   "justification": "\"motor vehicle\" is admitted as the aggregate DEF-NRS-484A-130::motor_vehicle (\"every vehicle which is self-propelled but not operated upon rails\"); ru.aggregate carries \"membership of a legal aggregate\". Not a stand-in for a relational role: the driver role is read through the vehicle's conduct, never as membership."
  },
  {
   "span": "s6",
   "atoms": [
    "rel.occupies",
    "st.lane",
    "st.lane_adjacency"
   ],
   "derived": [],
   "justification": "\"the extreme left lane\": st.lane_adjacency gives the \"lane ordinal within the carriageway\" where \"ordinal 1 is the leftmost lane, looking along the lane's direction\"; the subject's footprint overlaps that lane (rel.occupies). Not a stand-in: lane ordinal is not read as a roadway half or a lateral offset; it is the lane's own ordinal."
  },
  {
   "span": "s7",
   "atoms": [
    "kin.speed"
   ],
   "derived": [
    "drv.interaction.follows"
   ],
   "justification": "\"knows, or reasonably should know\" is a perception: per the ontology it is read through the facts the driver is held to know, as the trace shows them: the subject's own speed (kin.speed: \"magnitude of velocity\") and a faster motor vehicle following it in its lane (drv.interaction.follows). No further condition is added; the knowledge is not observable and is disclosed as an observable_reading of category perception."
  },
  {
   "span": "s8",
   "atoms": [
    "kin.speed",
    "dev.speed_limit_sign",
    "dev.speed_limit_beacon",
    "dev.governs"
   ],
   "derived": [],
   "justification": "\"traveling at a rate of speed which is less than the posted speed limit\": the subject's speed (kin.speed) is below the value of a speed limit sign (dev.speed_limit_sign: \"sign stating a maximum or minimum speed, with value and unit\", kind maximum) governing its lane (dev.governs: \"the travel regions whose traffic the device controls\"). Where speed limit beacons govern that lane, the ontology's reading of the sign a beacon belongs to applies: the sign's limit is in effect only while they flash, and is unknown where two or more speed limit signs govern the lane. \"posted\" is read by the sign's presence (status reading). Not a stand-in: the beacon is not read as a sign; the sign is not read as a manoeuvre."
  },
  {
   "span": "s9",
   "atoms": [
    "dev.governs",
    "rel.occupies",
    "st.lane"
   ],
   "derived": [],
   "justification": "\"for that portion of the controlled-access highway\": the limit read is one a sign gives for the place the subject is, the extreme left lane it occupies, through dev.governs (\"the travel regions whose traffic the device controls — a lane …\"). Not a stand-in for a position: governance is read, not the sign's location."
  },
  {
   "span": "s10",
   "atoms": [
    "rel.occupies"
   ],
   "derived": [
    "drv.interaction.follows"
   ],
   "justification": "\"being overtaken in that lane from the rear\": another road user b occupies the same extreme left lane (rel.occupies) and follows the subject in it: drv.interaction.follows(b, s) holds where \"b is ahead of a in the same lane along the lane direction\" with a and b swapped, headings aligned, and no third road user between them. Being overtaken from the rear is read as the road user immediately behind in that lane closing on the subject at a higher speed (s11); a faster vehicle farther back, with another between, is not yet overtaking it."
  },
  {
   "span": "s11",
   "atoms": [
    "ru.aggregate=DEF-NRS-484A-130::motor_vehicle",
    "kin.speed"
   ],
   "derived": [],
   "justification": "\"by a motor vehicle\": the follower b is a member of the admitted aggregate DEF-NRS-484A-130::motor_vehicle (ru.aggregate). \"traveling at a higher rate of speed\": b's speed (kin.speed: \"magnitude of velocity\") exceeds the subject's."
  },
  {
   "span": "s13",
   "atoms": [
    "ru.aggregate=DEF-NRS-484A-320::vehicle"
   ],
   "derived": [
    "drv.interaction.passes_alongside"
   ],
   "justification": "\"Overtaking another vehicle proceeding in the same direction\": the subject moves past a vehicle v (ru.aggregate DEF-NRS-484A-320::vehicle, \"every device in, upon or by which any person or property is or may be transported\") side by side with it, faster, headings aligned: drv.interaction.passes_alongside(s, v) (\"side by side with it and faster than it, travelling the same way\"). The concept reads the abreast phase of the pass; the approach before the bodies are abreast is not read, so the exception lifts the duty while the subject is alongside the vehicle it passes."
  },
  {
   "span": "s15",
   "atoms": [
    "st.intersection",
    "st.on_way",
    "rel.occupies"
   ],
   "derived": [],
   "justification": "\"at an intersection\": the target region of the declared intention is an intersection (st.intersection: \"the region where two roadways meet\"; DEF-NRS-484A-105 \"the area embraced within the prolongation or connection of the lateral curb lines\") lying on the highway h on which the lane the subject occupies lies (st.on_way: \"an intersection lies on every way that meets there\"; rel.occupies anchors the subject's lane). Not a stand-in: st.on_way is not read as nearness."
  },
  {
   "span": "s17",
   "atoms": [
    "dev.zone_sign",
    "dev.governs",
    "prim.conditions_hold"
   ],
   "derived": [],
   "source_spans": [
    "s17r"
   ],
   "justification": "\"if the driver complies with the requirements to travel in such a lane\": NRS 484A.460, borrowed through the definition reference, has the Department \"Determine the conditions for use of the lane, including, without limitation: (1) The number of occupants required per vehicle; and (2) The hours of the day that the use of the lane is restricted\" and \"Identify the lane as designated for the use of high-occupancy vehicles\" by signs that advise the conditions; complying with the requirements to travel in the lane is read as those posted conditions holding for the subject: a zone sign of kind high_occupancy_lane (dev.zone_sign: \"conditions attribute: a structured reading of the sign's legend — a list of time windows …, a minimum occupancy …\") governs the lane (dev.governs) and its conditions hold for the subject at the observation (prim.conditions_hold: \"env.civil_time falls in one of its time windows … and any occupancy or class condition is met\"). Not a stand-in: the zone sign is not read as the condition holding, which prim.conditions_hold decides. NRS-484B-323-1, also named by the reference, is neither accepted nor planned in this run, so it is not composed; the requirements are read from the posted conditions the definition reference states."
  },
  {
   "span": "s16",
   "atoms": [
    "rel.occupies",
    "st.reserved_lane",
    "ru.aggregate=DEF-NRS-484A-460-2::high_occupancy_vehicle"
   ],
   "derived": [],
   "source_spans": [
    "s17r"
   ],
   "justification": "\"Traveling in a lane designated for the use of high-occupancy vehicles\": the subject's footprint overlaps (rel.occupies) its lane, which is a reserved lane of class high_occupancy (st.reserved_lane: \"lane reserved for a class of vehicles; class ∈ {high_occupancy, …}\"); NRS 484A.460, borrowed through the definition reference, has the Department \"Identify the lane as designated for the use of high-occupancy vehicles\" by signs, so the designation is read by the lane's reserved class (status reading); the conditions of use it has the Department \"Determine the conditions for use of the lane, including, without limitation: (1) The number of occupants required per vehicle; and (2) The hours of the day that the use of the lane is restricted\" are read on span s17. \"high-occupancy vehicles\" is the admitted aggregate DEF-NRS-484A-460-2::high_occupancy_vehicle, read of the subject: it is a member of the class the lane is designated for."
  },
  {
   "span": "s20",
   "atoms": [
    "dev.lane_control_signal",
    "dev.regulatory_sign",
    "dev.temporary_traffic_control",
    "dev.human_direction",
    "dev.governs",
    "st.lane",
    "st.lane_adjacency"
   ],
   "derived": [],
   "justification": "\"compliance with an official traffic control device or the directions given by a peace officer makes it necessary to drive in the extreme left lane\" is read from the instructions that close the right neighbour lane L2 (st.lane_adjacency, right side) to the subject: a lane control signal governing L2 shows red_x or yellow_x (dev.lane_control_signal: \"an overhead per-lane signal; state ∈ {green_down_arrow, red_x, yellow_x, …}\"); a regulatory sign of code closed_to_traffic or do_not_enter governs L2 (dev.regulatory_sign); a temporary traffic control device governs L2 (dev.temporary_traffic_control: \"cones, barricades … marking works, a closure\"); or a human direction of role police_officer governing L2 indicates stop (dev.human_direction: \"role ∈ {police_officer, …}; indication ∈ {stop, …}\"). Governance through dev.governs. Not a stand-in: a role is never read as another (a flagger is no peace officer); a sign is a condition, not a manoeuvre. \"official\" is read by the device's presence."
  },
  {
   "span": "s21",
   "atoms": [
    "ru.aggregate=DEF-NRS-484A-020::authorized_emergency_vehicle"
   ],
   "derived": [],
   "justification": "\"an authorized emergency vehicle\" is the admitted aggregate DEF-NRS-484A-020::authorized_emergency_vehicle (\"a vehicle permitted to depart from certain traffic laws\"), read of the subject through ru.aggregate. Not a stand-in: the class shows no official duty under way, which s22 carries by a declared fact."
  }
 ],
 "operationalizations": [
  {
   "span": "s19",
   "standard": "traffic conditions, inclement weather, obstructions or hazards make it necessary to drive in the extreme left lane",
   "concepts": [
    "rel.occupies",
    "st.lane",
    "st.lane_adjacency",
    "st.lane_width",
    "rel.longitudinal_overlap",
    "rel.surface_gap",
    "kin.speed",
    "kin.extent",
    "st.obstruction",
    "st.region_geometry",
    "prim.region_lateral_offset"
   ],
   "params": [
    "p.lane_change_critical_gap"
   ],
   "convention": "lane-change gap acceptance: moving right is not possible where a road user in the right neighbour lane is abreast of the subject or nearer than the distance the subject covers over the critical gap, or where an obstruction on the pavement to the subject's right, within the right lane's width beyond its half-width, is that near; the bound moves with the subject's speed",
   "surrogate": false
  }
 ],
 "assumptions": [
  {
   "span": "s23",
   "id": "asm.within_city_or_town_limits",
   "meaning": "the trace's scene lies within the geographical limits of a city or a town"
  }
 ],
 "intentions": [
  {
   "span": "s14",
   "id": "int.left_turn",
   "meaning": "the road user plans, or is preparing, to make a left turn at the target region"
  }
 ],
 "facts": [
  {
   "span": "s18",
   "id": "fact.highway_works_on_region",
   "meaning": "the road user is engaged, at the scene, in construction, maintenance or repair work on the region, snow removal included",
   "kind": "duty",
   "subjects": "user_region",
   "true_when": "the source holds a work assignment or work log placing the road user in construction, maintenance or repair work, snow removal included, on the region in progress at the scene",
   "false_when": "the source holds a record that the road user is engaged in no construction, maintenance or repair work on the region at the scene (a vehicle of the public, or one whose work assignment lies elsewhere)"
  },
  {
   "span": "s22",
   "id": "fact.on_official_business",
   "meaning": "the road user is being operated on the official business of the service that operates it",
   "kind": "duty",
   "subjects": "user",
   "true_when": "the source holds a route, dispatch or work record of the operating service placing the road user on an official run (a collection or delivery route) under way at the scene",
   "false_when": "the source holds a record that the road user is out of service, off its run or used for another purpose at the scene"
  }
 ],
 "compositions": [
  {
   "span": "s17r",
   "as": "definition",
   "source": "DEF-NRS-484A-460-2",
   "quote": "Identify the lane as designated for the use of high-occupancy vehicles"
  },
  {
   "span": "s17r",
   "as": "definition",
   "source": "DEF-NRS-484A-460-2",
   "quote": "Determine the conditions for use of the lane, including, without limitation: (1) The number of occupants required per vehicle; and (2) The hours of the day that the use of the lane is restricted"
  }
 ],
 "no_effect": [],
 "rule_sets": [],
 "cases": [],
 "purposes": [],
 "residues": [],
 "exception_kinds": [
  {
   "span": "s13",
   "kind": "lifts_duty"
  },
  {
   "span": "s14",
   "kind": "lifts_duty"
  },
  {
   "span": "s15",
   "kind": "lifts_duty"
  },
  {
   "span": "s16",
   "kind": "lifts_duty"
  },
  {
   "span": "s17",
   "kind": "lifts_duty"
  },
  {
   "span": "s18",
   "kind": "lifts_duty"
  },
  {
   "span": "s20",
   "kind": "lifts_duty"
  },
  {
   "span": "s21",
   "kind": "lifts_duty"
  },
  {
   "span": "s22",
   "kind": "lifts_duty"
  },
  {
   "span": "s23",
   "kind": "lifts_duty"
  }
 ],
 "binders": [
  {
   "name": "s",
   "class_elements": [
    "ru.aggregate=DEF-NRS-484A-130::motor_vehicle"
   ]
  }
 ],
 "applicability": "s is a motor vehicle (ru.aggregate DEF-NRS-484A-130::motor_vehicle) and C(s) holds at the judged observation. C(s): s's footprint overlaps a lane L (rel.occupies, st.lane) whose ordinal (st.lane_adjacency) is the leftmost and whose count of lanes in its direction is at least two (literal); L lies on (st.on_way) a highway region h (st.highway) that is a controlled-access highway (st.controlled_access); the side L shares with its right neighbour L2 carries a painted marking (st.lane_marking type broken, solid, double_solid, solid_broken or dotted); a speed limit sign of kind maximum governs L (dev.governs), its limit in effect (where speed limit beacons govern L and that sign is the only speed limit sign governing L, only while they flash; unknown where two or more speed limit signs govern L with a beacon), and s's speed (kin.speed) is below its value; some road user b, a member of DEF-NRS-484A-130::motor_vehicle, occupies L and follows s (drv.interaction.follows(b, s), heading_tolerance p.following_heading_tolerance), and b's speed exceeds s's; and none of these exceptions holds: (a)(1) s passes alongside some vehicle v (ru.aggregate DEF-NRS-484A-320::vehicle; drv.interaction.passes_alongside(s, v), heading_tolerance p.following_heading_tolerance, speed_tolerance p.halt_speed_tolerance); (a)(2) the declared intention int.left_turn of s is true at some intersection x (st.intersection) lying on h (st.on_way); (a)(3) L is a reserved lane of class high_occupancy (st.reserved_lane), s is a member of DEF-NRS-484A-460-2::high_occupancy_vehicle, and some zone sign of kind high_occupancy_lane (dev.zone_sign) governing L (dev.governs) has conditions that hold for s at the observation (prim.conditions_hold); (a)(4) fact.highway_works_on_region holds of s and h; (b) the right neighbour L2 is blocked: some road user w other than s, whatever its class (traffic in L2), occupies L2 and either the bodies of s and w overlap along s's heading (rel.longitudinal_overlap above zero) or their surface gap (rel.surface_gap) is below kin.speed(s) times p.lane_change_critical_gap; or some obstruction o (st.obstruction of kind debris, excavation, barrier, stalled_vehicle_wreckage or other, or a hose not recorded protected) lies to s's right (prim.region_lateral_offset negative, its magnitude at most the width of L2 (st.lane_width) plus half of s's width (kin.extent)) at a ground distance from s's body (st.region_geometry) below kin.speed(s) times p.lane_change_critical_gap; (c) L2 is closed by an instruction: a lane control signal governing L2 shows red_x or yellow_x, a regulatory sign of code closed_to_traffic or do_not_enter or a temporary traffic control device governs L2, or a human direction of role police_officer governing L2 indicates stop; (d) s is a member of DEF-NRS-484A-020::authorized_emergency_vehicle and fact.on_official_business holds of s; (e) the assumption asm.within_city_or_town_limits holds.",
 "obligation": "s does not continue to operate in the extreme left lane under C: the formula holdsFor .time p.left_lane_continuation_time s C(s) is false at the judged observation. Violated where C(s), as stated in the applicability (s in the leftmost lane L of a controlled-access highway with at least two marked lanes in its direction, below the posted maximum, a faster motor vehicle following it in L, no exception), has held at every observation of the window of that length behind the judged observation; compliant where it has not held throughout that window (the situation has only just arisen, or an exception or a change of lane interrupted it).",
 "params": [
  "p.left_lane_continuation_time",
  "p.following_heading_tolerance",
  "p.halt_speed_tolerance",
  "p.lane_change_critical_gap"
 ],
 "narrowings": [
  {
   "span": "s3",
   "why": "\"clearly marked\" is read through the painted marking the scene records on the side the lanes share; its clarity or wear is not modelled",
   "kind": "observable_reading",
   "category": "status"
  },
  {
   "span": "s4",
   "why": "\"a driver … operate\" is read through the motor vehicle's controlled presence in the lane, whoever or whatever controls it",
   "kind": "observable_reading",
   "category": "agency"
  },
  {
   "span": "s4",
   "why": "\"continue\" is read as the conditions having held throughout a window of length p.left_lane_continuation_time behind the judged observation: a stay shorter than the time needed to perceive the situation and change lanes is not yet continuing",
   "kind": "reading"
  },
  {
   "span": "s7",
   "why": "\"knows, or reasonably should know\" is read through the facts known or knowable from the trace: the subject's own speed against the posted limit and a faster motor vehicle following it in its lane",
   "kind": "observable_reading",
   "category": "perception"
  },
  {
   "span": "s8",
   "why": "\"posted\" is read by the presence of a speed limit sign governing the lane",
   "kind": "observable_reading",
   "category": "status"
  },
  {
   "span": "s16",
   "why": "\"designated … pursuant to NRS 484A.460\" is read by the lane's reserved class high_occupancy, the designation's presence on the road",
   "kind": "observable_reading",
   "category": "status"
  },
  {
   "span": "s19",
   "why": "\"inclement weather\" is a named factor no contract carries per lane (env.precipitation, env.ice_or_snow and env.visibility are scene-wide): it is read only through the traffic and obstructions it leaves in the right neighbour lane; \"hazards\" is read only through obstructions and road users in that lane",
   "kind": "reading"
  },
  {
   "span": "s20",
   "why": "\"official\" is read by the device's presence on the road",
   "kind": "observable_reading",
   "category": "status"
  }
 ],
 "scenarios": [
  {
   "name": "forbid",
   "expected": "violated",
   "narrative": "On a controlled-access highway with three painted-marked lanes in the subject's direction, the subject motor vehicle holds the leftmost lane below the maximum shown by the speed limit sign governing that lane, while a faster motor vehicle follows it immediately behind in that lane. The right neighbour lane is empty and unobstructed, no device or officer closes it, the subject declares no left turn, is no emergency vehicle and has no works record, the lane is no high-occupancy lane, and the trace declares the scene outside any city or town. The situation has lasted longer than the continuation window."
  },
  {
   "name": "permit",
   "expected": "compliant",
   "narrative": "As forbid, but the faster motor vehicle has only just closed up behind the subject, so the conditions have held for less than the continuation window at the judged observation."
  },
  {
   "name": "idle",
   "expected": "not_applicable",
   "narrative": "The subject travels alone in the leftmost lane of the controlled-access highway below the posted maximum; no other road user is in the scene, so no motor vehicle follows it."
  },
  {
   "name": "blind",
   "expected": "unknown",
   "narrative": "As forbid, but the subject's speed is not observed, so whether it travels below the posted limit and slower than its follower is unknown.",
   "masked": [
    "kin.speed"
   ]
  },
  {
   "name": "branch_1",
   "expected": "not_applicable",
   "narrative": "As forbid, but a vehicle travels abreast of the subject in the right neighbour lane, so traffic makes it necessary to stay in the leftmost lane."
  },
  {
   "name": "branch_2",
   "expected": "not_applicable",
   "narrative": "As forbid, but the trace declares the scene within the geographical limits of a city."
  },
  {
   "name": "branch_3",
   "expected": "not_applicable",
   "narrative": "As forbid, but the subject is passing alongside a slower vehicle in the right neighbour lane, travelling the same way."
  },
  {
   "name": "branch_4",
   "expected": "not_applicable",
   "narrative": "As forbid, but a lane control signal governing the right neighbour lane shows red_x."
  }
 ],
 "literals": [
  {
   "span": "s3",
   "text": "two",
   "value": 2,
   "unit": "count"
  }
 ],
 "param_proposals": [
  {
   "name": "p.left_lane_continuation_time",
   "unit": "s",
   "value": 8.0,
   "convention": "time a driver needs, once the conditions for leaving the extreme left lane arise, to perceive them and complete a lane change to the right: a perception-reaction time plus the duration of a lane change; a stay under those conditions lasting longer is continuing to operate in that lane",
   "source": "AASHTO perception-reaction time; naturalistic lane-change duration studies"
  },
  {
   "name": "p.following_heading_tolerance",
   "unit": "ratio",
   "value": 0.9,
   "convention": "cosine of the largest heading difference still counted as travelling the same way in one lane",
   "source": "heading alignment convention of the run's following rules"
  },
  {
   "name": "p.halt_speed_tolerance",
   "unit": "m/s",
   "value": 0.1,
   "convention": "standstill detection: the largest sampled speed of a standing vehicle, the noise floor of the speed measurement",
   "source": "speed measurement noise floor of vehicle tracking"
  },
  {
   "name": "p.lane_change_critical_gap",
   "unit": "s",
   "value": 2.0,
   "convention": "critical time gap of lane-change gap acceptance: a road user in the target lane, or an obstruction toward it, nearer than the distance the subject covers in this time leaves no acceptable gap for the lane change",
   "source": "lane-change gap acceptance models (NGSIM-based studies)"
  }
 ],
 "gaps": [],
 "gap_resolutions": [],
 "planned_on": {},
 "planned_on_concepts": {
  "drv.interaction.follows": {
   "kind": "formula",
   "args": [
    [
     "a",
     "track",
     []
    ],
    [
     "b",
     "track",
     []
    ]
   ],
   "params": [
    [
     "heading_tolerance",
     "ratio"
    ]
   ],
   "act": null
  },
  "drv.interaction.passes_alongside": {
   "kind": "formula",
   "args": [
    [
     "a",
     "track",
     []
    ],
    [
     "b",
     "track",
     []
    ]
   ],
   "params": [
    [
     "heading_tolerance",
     "ratio"
    ],
    [
     "speed_tolerance",
     "m/s"
    ]
   ],
   "act": null
  }
 }
}

### Definition sources (posted text the harness took from the corpus, whole, with the definitions that apply to it: a `definition` reference of the record borrows words from it; its own duties are not judged here)

#### `DEF-NRS-484A-460-2` — Authority of Department of Transportation to designate carpool lanes; duties of Department of Transportation; regulations
_NRS 484A.460(2), (4)_

2. The Department of Transportation shall, for each lane that it designates pursuant to this section for the use of high-occupancy vehicles: (a) Determine the conditions for use of the lane, including, without limitation: (1) The number of occupants required per vehicle; and (2) The hours of the day that the use of the lane is restricted. (b) Place and maintain signs and other official traffic-control devices that: (1) Identify the lane as designated for the use of high-occupancy vehicles; and (2) Advise operators of vehicles of the required conditions for the use of the lane. 4. As used in this section, “high-occupancy vehicle” means: (a) A vehicle that is transporting more than one person; (b) A motorcycle, regardless of the number of passengers; (c) A bus, regardless of the number of passengers; and (d) Any other vehicle designated by regulation.

Posted definitions that apply to its words:

- `DEF-NRS-484A-320` — “Vehicle” means every device in, upon or by which any person or property is or may be transported or drawn upon a highway, except: 1. Devices moved by human power or used exclusively upon stationary rails; 2. Electric bicycles; 3. Electric personal assistive mobility devices as defined in NRS 482.029 [DEF-NRS-482-029]; and 4. An electric scooter.
- `DEF-NRS-484A-095` — “Highway” means the entire width between the boundary lines of every way dedicated to a public authority when any part of the way is open to the use of the public for purposes of vehicular traffic, whether or not the public authority is maintaining the way.
- `DEF-NRS-484A-195` — “Public authority” means the Department of Transportation or the local authority having jurisdiction to enact laws or ordinances or adopt regulations relating to traffic over a highway.
- `DEF-NRS-484A-115` — “Local authority” means the governing board of a county, city or other political subdivision having authority to enact laws or ordinances or promulgate regulations relating to traffic over a highway.
- `DEF-NRS-484A-045` — “City” means any incorporated city, whether incorporated under general or special law.
- `DEF-NRS-484A-285` — “Traffic” means pedestrians, ridden or herded animals, vehicles and other conveyances either singly or together using any highway for purposes of travel.
- `DEF-NRS-484A-165` — “Pedestrian” means a person afoot, a person in a manual or motorized wheelchair, or a person on an electric personal assistive mobility device as defined in NRS 482.029 [DEF-NRS-482-029].
- `DEF-NRS-482-029` — “Electric personal assistive mobility device” means a self-balancing, two nontandem wheeled device, designed to transport only one person, with an electric propulsion system that limits the maximum speed of the device to 15 miles per hour or less.
- `DEF-NRS-484A-081` — “Electric bicycle” has the meaning ascribed to it in NRS 484B.017 [DEF-NRS-484B-017].
- `DEF-NRS-484B-017` — “Electric bicycle” means a device upon which a person may ride, having two or three wheels, or every such device generally recognized as a bicycle that has fully operable pedals, a seat or saddle for the rider, an electric motor which produces not more than 750 watts and meets the requirements of one of the following three classes: 1. “Class 1 electric bicycle” means an electric bicycle equipped with a motor that provides assistance only when the rider is pedaling and ceases to provide assistance when the bicycle reaches the speed of 20 miles per hour. 2. “Class 2 electric bicycle” means an electric bicycle equipped with a motor that may be used exclusively to propel the bicycle and is not capable of providing assistance when the bicycle reaches the speed of 20 miles per hour. 3. “Class 3 electric bicycle” means an electric bicycle equipped with a motor that provides assistance only when the rider is pedaling and ceases to provide assistance when the bicycle reaches the speed of 28 miles per hour. The term does not include a moped or an electric scooter.
- `DEF-NRS-484A-025` — “Bicycle” means a device propelled by human power upon which a person may ride, having two tandem wheels either of which is over 14 inches in diameter, or every such device generally recognized as a bicycle though equipped with two front or two rear wheels except a moped.
- `DEF-NRS-484A-125` — “Moped” means a motor-driven scooter, motor-driven cycle or similar vehicle that is propelled by a small engine which produces not more than 2 gross brake horsepower, has a displacement of not more than 50 cubic centimeters or produces not more than 1500 watts final output, and: 1. Is designed to travel on not more than three wheels in contact with the ground but is not a tractor; and 2. Is capable of a maximum speed of not more than 30 miles per hour on a flat surface with not more than 1 percent grade in any direction when the motor is engaged. The term does not include an electric bicycle or an electric scooter.
- `DEF-NRS-484A-082` — “Electric scooter” means a vehicle with handlebars and an electric motor that is designed to be ridden on in an upright or seated position and propelled by its electric motor or by propulsion provided by the rider. Such a vehicle: 1. Must not weigh more than 100 pounds without a rider; and 2. Must have a maximum speed of not more than 20 miles per hour when powered solely by its electric motor.
- `DEF-NRS-484B-018` — “Electric scooter” means a vehicle with handlebars and an electric motor that is designed to be ridden on in an upright or seated position and propelled by its electric motor or by propulsion provided by the rider. Such a vehicle: 1. Must not weigh more than 100 pounds without a rider; and 2. Must have a maximum speed of not more than 20 miles per hour when powered solely by its electric motor.
- `DEF-NRS-484A-145` — “Official traffic-control device” means every sign, signal, marking and device not inconsistent with chapters 484A to 484E, inclusive, of NRS or prohibited by law, placed or erected by a public authority or railroad for the purpose of regulating, warning or guiding traffic.
- `DEF-NRS-484A-200` — “Railroad” means a carrier of persons or property upon cars, other than streetcars, operated upon stationary rails.
- `DEF-NRS-484A-135` — “Motorcycle” means every motor vehicle equipped with a seat or saddle for the use of the driver and designed to travel on not more than three wheels in contact with the ground, excluding an electric bicycle, a tractor or a moped.
- `DEF-NRS-484A-130` — “Motor vehicle” means every vehicle which is self-propelled but not operated upon rails. The term does not include an electric bicycle or an electric scooter.
- `DEF-NRS-484A-080` — 1. Except as otherwise provided in subsection 2, “driver” means every person who drives or is in actual physical control of a vehicle. 2. If a vehicle is an autonomous vehicle, as defined in NRS 482A.030 [DEF-NRS-482A-030], and the automated driving system, as defined in NRS 482A.025 [DEF-NRS-482A-025], of the autonomous vehicle is engaged, “driver” means a person who causes the automated driving system of the autonomous vehicle to engage. 3. If a vehicle is a fully autonomous vehicle, as defined in NRS 482A.036 [DEF-NRS-482A-036], and the automated driving system, as defined in NRS 482A.025 [DEF-NRS-482A-025], of the fully autonomous vehicle is engaged, “driver” does not include a natural person who causes the automated driving system of the fully autonomous vehicle to engage unless the natural person is the owner of the fully autonomous vehicle.
- `DEF-NRS-482A-030` — “Autonomous vehicle” means a motor vehicle that is equipped with an automated driving system which is designed to function at a level of driving automation of level 3, 4 or 5 pursuant to SAE J3016. The term includes a fully autonomous vehicle.
- `DEF-NRS-482A-025` — “Automated driving system” has the meaning ascribed to it in SAE J3016.
- `DEF-NRS-482A-036` — “Fully autonomous vehicle” means a vehicle equipped with an automated driving system which is designed to function at a level of driving automation of level 4 or 5 pursuant to SAE J3016.
- `DEF-NRS-484A-150` — “Owner” means a person who holds the legal title to a vehicle. The term includes a conditional vendee or lessee, in the event a vehicle is the subject of an agreement for the conditional sale or lease thereof, with or without the right of purchase upon performance of the conditions stated in the agreement and with an immediate right of possession vested in the conditional vendee or lessee. The term also includes a mortgagor, in the event of a mortgage of the vehicle, when the mortgagor of a vehicle is entitled to possession.
- `DEF-NRS-484A-030` — “Bus” means a vehicle owned by the State, a political subdivision or a private school or nursery, designed for carrying more than 10 passengers and used for the transportation of persons, or a vehicle, other than a taxicab, designed and used for the transportation of persons for compensation.
- `DEF-NRS-484A-270` — “Taxicab” means a motor vehicle designed or constructed to accommodate and transport not more than six passengers, including the driver, and used to transport passengers for a charge or fee.


- rule: `/scratch/fsw/portfolios/av/projects/av_alpamayo_reasoning/users/wcong/WorldModelSpec/.worktrees/full221-v4/WorldModelSpec/pipeline/traffic-spec-agent/library/TrafficSpec/Rules/NRS_484B/NRS_484B_208_1.lean` — `namespace TrafficSpec.Rules.NRS_484B_208_1`, `def rule : Rule`
- witness: `/scratch/fsw/portfolios/av/projects/av_alpamayo_reasoning/users/wcong/WorldModelSpec/.worktrees/full221-v4/WorldModelSpec/pipeline/traffic-spec-agent/library/TrafficSpecWitness/NRS_484B/NRS_484B_208_1.lean` — `namespace TrafficSpecWitness.NRS_484B_208_1`, `def scenarios : List Scenario`
- imports: the rule file imports `TrafficSpec.Core.Language.Rule` only; the witness file imports `TrafficSpec.Rules.NRS_484B.NRS_484B_208_1` and `TrafficSpec.Core.Evidence.Builders`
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
| `drv.interaction.follows` | formula | Road user a follows road user b at the observation: b is ahead of a in the same lane along the lane direction (rel.ahead_behind_in_lane), their headings are aligned (rel.same_direction, with heading_tolerance the cosine of the largest angle between the headings still counted as aligned), and no third road user of the scene, of whatever class, is ahead of a and behind b in that lane, so that b is the road user immediately ahead of a. A road user lies between them in that lane where it is ahead of a and b is ahead of it (rel.ahead_behind_in_lane) and its footprint overlaps a lane (st.lane, or a kind refining it) that the footprints of a and b both overlap (rel.occupies); a road user that is ahead of a or behind b only through another lane, its footprint on no lane a and b share, does not lie between them. False where b is not ahead of a in a shared lane, where their headings are not aligned, or where another road user lies between them in that lane; unknown where one of these relations is unobserved and could change the answer. Not denoted: the distance between them or whether it is enough, a road user ahead in another lane, an oncoming road user, or one ahead outside any lane. **Review notes (not confirmed differences):** an upheld challenge is met by this body under the current contract; it stays an obligation: challenge d356c343b9bb (t=0 ms), rechecked: the current contract: holds; the body: holds |  | a:track, b:track | heading_tolerance (ratio) | rel.ahead_behind_in_lane, rel.occupies, rel.same_direction, st.lane | no concept |
| `drv.interaction.passes_alongside` | formula | Road user a moves past road user b at the observation, side by side with it and faster than it, travelling the same way: the projections of the two bodies on a's heading share a length (rel.longitudinal_overlap of a and b above zero, so that the bodies are abreast), their headings are aligned (rel.same_direction, with heading_tolerance the cosine of the largest angle between the headings still counted as aligned), and a's speed (kin.speed, m/s) exceeds b's speed by more than speed_tolerance, a magnitude that stands only for the source's speed resolution. It is a state at the observation: false where the bodies are not abreast, where the headings are not aligned, or where a's speed does not exceed b's by more than speed_tolerance; unknown where the overlap, the alignment or either speed is unobserved. Not denoted: on which side of b or in which lane a moves, how close a passes, whether a came up from behind b or will draw wholly ahead of it, whether b is moving or at rest, or a road user moving the other way. |  | a:track, b:track | heading_tolerance (ratio), speed_tolerance (m/s) | kin.speed, rel.longitudinal_overlap, rel.same_direction | no concept |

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
def ru_child (s : Scene) (x : TrackId) : Option Bool := hasClass s x .child
def ru_aggregate (s : Scene) (x : TrackId) (members : List RoadUserClass) : Option Bool :=  -- (body continues in Vocab/Atoms.lean)
def ru_occupant_count (s : Scene) (x : TrackId) : Option Nat := (s.user x).bind (·.occupants)
def kin_time (s : Scene) : Timestamp := s.t
def kin_position (s : Scene) (x : TrackId) : Option Vec := (s.user x).bind (·.kin.position)
def kin_heading (s : Scene) (x : TrackId) : Option Vec := (s.user x).bind (·.kin.heading)
def kin_speed (s : Scene) (x : TrackId) : Option Q := (s.user x).bind (·.kin.speed)
def kin_extent (s : Scene) (x : TrackId) : Option (Q × Q × Q) := (s.user x).bind (·.kin.extent)
def isKind (s : Scene) (r : RegionId) (k : StructureKind) : Option Bool :=  -- (body continues in Vocab/Atoms.lean)
def st_highway (s : Scene) (r : RegionId) : Option Bool := isKind s r .highway
def st_lane (s : Scene) (r : RegionId) : Option Bool := isKind s r .lane
def st_lane_adjacency (s : Scene) (r : RegionId) : Option LaneInfo := (s.structure? r).bind (·.lane)
def st_lane_adjacency_left (s : Scene) (r : RegionId) : Option RegionId := (st_lane_adjacency s r).bind (·.leftNeighbour)
def st_lane_adjacency_right (s : Scene) (r : RegionId) : Option RegionId := (st_lane_adjacency s r).bind (·.rightNeighbour)
def st_lane_adjacency_ordinal (s : Scene) (r : RegionId) : Option Nat := (st_lane_adjacency s r).bind (·.ordinalFromLeft)
def st_lane_adjacency_count (s : Scene) (r : RegionId) : Option Nat := (st_lane_adjacency s r).bind (·.countInDirection)
def st_lane_not_beside (s : Scene) (r r' : RegionId) : Bool :=  -- (body continues in Vocab/Atoms.lean)
def st_lane_left_of (s : Scene) (r r' : RegionId) : Option Bool :=  -- (body continues in Vocab/Atoms.lean)
def st_lane_right_of (s : Scene) (r r' : RegionId) : Option Bool :=  -- (body continues in Vocab/Atoms.lean)
def st_on_way (s : Scene) (r : RegionId) : Option (List RegionId) := (s.structure? r).bind (·.ways)
def st_lane_marking (s : Scene) (r : RegionId) : Option ((Option (MarkingType × MarkingColour)) × (Option (MarkingType × MarkingColour))) :=  -- (body continues in Vocab/Atoms.lean)
def st_lane_marking_left (s : Scene) (r : RegionId) : Option (MarkingType × MarkingColour) := (st_lane_adjacency s r).bind (·.markingLeft)
def st_lane_marking_right (s : Scene) (r : RegionId) : Option (MarkingType × MarkingColour) := (st_lane_adjacency s r).bind (·.markingRight)
def st_lane_width (s : Scene) (r : RegionId) : Option Q := (st_lane_adjacency s r).bind (·.width)
def st_intersection (s : Scene) (r : RegionId) : Option Bool := isKind s r .intersection
def st_controlled_access (s : Scene) (r : RegionId) : Option Bool := isKind s r .controlledAccess
def st_reserved_lane (s : Scene) (r : RegionId) : Option Bool := isKind s r .reservedLane
def st_reserved_lane_class (s : Scene) (r : RegionId) : Option ReservedClass := (s.structure? r).bind (·.reservedClass)
def st_obstruction (s : Scene) (r : RegionId) : Option Bool := isKind s r .obstruction
def st_obstruction_kind (s : Scene) (r : RegionId) : Option ObstructionKind := (s.structure? r).bind (·.obstructionKind)
def st_obstruction_protected (s : Scene) (r : RegionId) : Option Bool := (s.structure? r).bind (·.isProtected)
def st_region_geometry (s : Scene) (r : RegionId) : Option (Option Vec × Option (List Vec)) :=  -- (body continues in Vocab/Atoms.lean)
def st_region_geometry_position (s : Scene) (r : RegionId) : Option Vec := (s.structure? r).bind (·.position)
def st_region_geometry_boundary (s : Scene) (r : RegionId) : Option (List Vec) := (s.structure? r).bind (·.boundary)
def footprint (s : Scene) (x : TrackId) : Option (List Vec) := do
def st_region_geometry_distance (s : Scene) (x : TrackId) (r : RegionId) : Option Q := do
def regionsOfKind (s : Scene) (k : StructureKind) : List RegionId :=  -- (body continues in Vocab/Atoms.lean)
def regionCandidates (s : Scene) (k : StructureKind) : List RegionId :=  -- (body continues in Vocab/Atoms.lean)
def rel_occupies (s : Scene) (x : TrackId) (r : RegionId) : Option Bool :=  -- (body continues in Vocab/Atoms.lean)
def rel_occupies_regions (s : Scene) (x : TrackId) : Option (List RegionId) :=  -- (body continues in Vocab/Atoms.lean)
def devKind (s : Scene) (d : DeviceId) (k : DeviceKind) : Option Bool :=  -- (body continues in Vocab/Atoms.lean)
def dev_lane_control_signal (s : Scene) (d : DeviceId) : Option Bool := devKind s d .laneControlSignal
def dev_lane_control_signal_state (s : Scene) (d : DeviceId) : Option LaneControlState := (s.device d).bind (·.laneControl)
def dev_speed_limit_beacon (s : Scene) (d : DeviceId) : Option Bool := devKind s d .speedLimitBeacon
def dev_speed_limit_beacon_flashing (s : Scene) (d : DeviceId) : Option Bool := (s.device d).bind (·.flashing)
def dev_speed_limit_sign (s : Scene) (d : DeviceId) : Option Bool := devKind s d .speedLimitSign
def dev_speed_limit_sign_value (s : Scene) (d : DeviceId) : Option Q := (s.device d).bind (·.speedValue)
def dev_speed_limit_sign_kind (s : Scene) (d : DeviceId) : Option SpeedSignKind := (s.device d).bind (·.speedKind)
def dev_regulatory_sign (s : Scene) (d : DeviceId) : Option Bool := devKind s d .regulatorySign
def dev_regulatory_sign_code (s : Scene) (d : DeviceId) : Option SignCode := (s.device d).bind (·.code)
def dev_regulatory_sign_conditions (s : Scene) (d : DeviceId) : Option Conditions := (s.device d).bind (·.conditions)
def dev_regulatory_sign_legend_angle (s : Scene) (d : DeviceId) : Option Q := ((s.device d).bind (·.legendAngle)).bind id
def dev_regulatory_sign_legend_angle_stated (s : Scene) (d : DeviceId) : Option Bool := ((s.device d).bind (·.legendAngle)).map (·.isSome)
def dev_zone_sign (s : Scene) (d : DeviceId) : Option Bool := devKind s d .zoneSign
def dev_zone_sign_kind (s : Scene) (d : DeviceId) : Option ZoneKind := (s.device d).bind (·.zoneKind)
def dev_zone_sign_end (s : Scene) (d : DeviceId) : Option Bool := (s.device d).bind (·.isEnd)
def dev_zone_sign_conditions (s : Scene) (d : DeviceId) : Option Conditions := (s.device d).bind (·.conditions)
def dev_zone_sign_duration_limit (s : Scene) (d : DeviceId) : Option Q := (dev_zone_sign_conditions s d).bind (·.durationLimit)
def dev_temporary_traffic_control (s : Scene) (d : DeviceId) : Option Bool := devKind s d .temporaryTrafficControl
def dev_human_direction (s : Scene) (d : DeviceId) : Option Bool := devKind s d .humanDirection
def dev_human_direction_role (s : Scene) (d : DeviceId) : Option HumanRole := (s.device d).bind (·.humanRole)
def dev_human_direction_indication (s : Scene) (d : DeviceId) : Option HumanIndication := (s.device d).bind (·.humanIndication)
def dev_governs (s : Scene) (d : DeviceId) (r : RegionId) : Option Bool :=  -- (body continues in Vocab/Atoms.lean)
def dev_governs_regions (s : Scene) (d : DeviceId) : Option (List RegionId) :=  -- (body continues in Vocab/Atoms.lean)
def devicesOfKind (s : Scene) (k : DeviceKind) : List DeviceId :=  -- (body continues in Vocab/Atoms.lean)
def deviceCandidates (s : Scene) (k : DeviceKind) : List DeviceId :=  -- (body continues in Vocab/Atoms.lean)
def env_civil_time (s : Scene) : Option CivilTime := s.env.civilTime
def rel_surface_gap (s : Scene) (a b : TrackId) : Option (Q × Q) :=  -- (body continues in Vocab/Atoms.lean)
def rel_surface_gap_longitudinal (s : Scene) (a b : TrackId) : Option Q := (rel_surface_gap s a b).map (·.1)
def rel_surface_gap_lateral (s : Scene) (a b : TrackId) : Option Q := (rel_surface_gap s a b).map (·.2)
def rel_surface_gap_distance (s : Scene) (a b : TrackId) : Option Q := (rel_surface_gap s a b).map Geom.norm
def rel_ahead_behind_in_lane (s : Scene) (a b : TrackId) : Option Bool :=  -- (body continues in Vocab/Atoms.lean)
def rel_ahead_in_lane (s : Scene) (a b : TrackId) : Option Bool := rel_ahead_behind_in_lane s a b
def rel_behind_in_lane (s : Scene) (a b : TrackId) : Option Bool := rel_ahead_behind_in_lane s b a
def rel_longitudinal_overlap (s : Scene) (a b : TrackId) : Option Q :=  -- (body continues in Vocab/Atoms.lean)
def rel_same_direction (s : Scene) (a b : TrackId) (cosTol : Q) : Option Bool :=  -- (body continues in Vocab/Atoms.lean)
```

(The accessor and primitive tables are cut to what the record claims and what its concepts read; every other name is off limits for this task, and the whole tables are in the files named.)

### Primitives (`Vocab/Primitives.lean`): Lean signature (the parameters after the tracks are the formula's `params`, in order), contract, formula arity
```lean
def prim_conditions_hold (c : Ctx) (d : DeviceId) (x : TrackId) : Array R
    -- The legend conditions of device d hold now for road user x: a time window on a listed day (or a calendar class the scene declares), any occupancy or class condition, children present.
    -- formula form: args [d, x] params []
def prim_region_lateral_offset (c : Ctx) (x : TrackId) (r : RegionId) : Array QR
    -- The signed lateral offset of region r from road user x (m, left positive): the component, perpendicular to x's heading, of the vector from x's reference point to the nearest point of r's boundary; zero where the reference point lies inside r. Where several boundary points are equally nearest, their common component; undefined where those components differ.
    -- formula form: args [x, r] params []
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
| `asm.within_city_or_town_limits` | the trace's scene lies within the geographical limits of a city or a town |
| `dev.governs` | relation: the travel regions whose traffic the device controls — a lane, reserved lane, turn lane, centre turn lane, bicycle lane or path, roadway, one-way roadway or shoulder — or an intersection, read as control of the junction itself and of nothing else (no closure to the lanes that enter it); never a highway, a controlled-access region or a region no vehicle travels in. Unknown where the source does not observe what a device governs. A source may list only the carriers a device governs and never the intersection, so control of an intersection is read through a governed carrier that enters it (`st.lane_enters`); a rule reads a device's governance of the intersection itself only beside that reading, never in its place **Not a stand-in for:** a position — the region a device governs is not where a halt is required |
| `dev.human_direction` | a person directing traffic and the direction given; **role** ∈ {police_officer, flagger, school_crossing_guard, railroad_flagger, fire_official}, a `fire_official` being the fire department official in command at the scene of a fire; **indication** ∈ {stop, proceed, slow, turn(dir)} **Not a stand-in for:** a permission or a consent the role may give — what was directed is the **indication**, and a role is never read as another (a fire official is no police officer) |
| `dev.lane_control_signal` | an overhead per-lane signal; **state** ∈ {green_down_arrow, red_x, yellow_x, yellow_arrow(dir), dark} |
| `dev.regulatory_sign` | a point regulation by catalogue **code**, with the same structured **conditions** attribute as `dev.zone_sign`, read as that row says (unconditional when empty, unknown when absent), where the sign states hours, days, a duration or a class: no_left_turn, no_right_turn, no_u_turn, no_straight, one_way, keep_right, do_not_enter, wrong_way, no_stopping, no_standing, no_parking, angle_parking, right_turn_only, entrance, exit, closed_to_traffic, exempt_crossing, abandoned_crossing, shoulder_use_permitted, bicycles_prohibited, bicycle_ebike_escooter_prohibited, pedestrians_prohibited, nonmotorized_prohibited, motor_vehicles_prohibited, truck_route, no_trucks, lamps_on, parking_permitted; **legend_angle** attribute, on an `angle_parking` sign: the angle of parking its legend states, in degrees, or `none` where the source confirms that the legend states no angle; where the source does not record it, which angle the legend states is unknown, never `none` **Not a stand-in for:** a manoeuvre or a road feature — a prohibition sign is a condition, a warning sign is not the hazard it warns of, and a sign is not a signal; a `lamps_on` sign directs the lamps of the vehicles in the regions it governs to be lit, and is not the lamps being lit (`sig.headlamp`); a `parking_permitted` sign permits parking in the regions it governs, under its conditions, and is not the absence of a prohibition — where no such sign governs, nothing is permitted by it; a `bicycle_ebike_escooter_prohibited` sign prohibits riding a bicycle, an electric bicycle or an electric scooter (`ru.bicycle`, `ru.electric_bicycle`, `ru.electric_scooter`), exactly these three classes and no other, and a `bicycles_prohibited` sign concerns bicycles alone |
| `dev.speed_limit_beacon` | a pair or more of yellow lamps mounted with a speed sign, flashing alternately when the sign's limit is in effect; **flashing** attribute |
| `dev.speed_limit_sign` | sign stating a maximum or minimum speed, with value and unit; **kind** ∈ {maximum, minimum, structure_maximum, zone} |
| `dev.temporary_traffic_control` | cones, barricades, temporary signs and flashers marking works, a closure or an obstruction |
| `dev.zone_sign` | a sign that begins or ends a signed zone along the road; **kind** ∈ {school, school_crossing, pedestrian_safety, temporary_traffic_control, no_passing, high_occupancy_lane, heavy_vehicle_lane, speed_zone, narrow_highway, hazardous_place, parking_restricted, trail}; **end** attribute; **conditions** attribute: a structured reading of the sign's legend — a list of time windows (a set of weekdays or a calendar class such as school days, a start and an end time of day), a minimum occupancy, a duration limit, a vehicle class, or a "when children present" flag; a legend read with no restriction is the empty set (unconditional), a legend not read is absent (every condition unknown); a formula reads the duration limit, of this sign's or a regulatory sign's conditions, as the measure `dev_zone_sign_duration_limit` (s), unknown where the legend is not read or states no duration **Not a stand-in for:** whether the condition holds now — that is `prim.conditions_hold` |
| `drv.interaction.follows` | Road user a follows road user b at the observation: b is ahead of a in the same lane along the lane direction (rel.ahead_behind_in_lane), their headings are aligned (rel.same_direction, with heading_tolerance the cosine of the largest angle between the headings still counted as aligned), and no third road user of the scene, of whatever class, is ahead of a and behind b in that lane, so that b is the road user immediately ahead of a. A road user lies between them in that lane where it is ahead of a and b is ahead of it (rel.ahead_behind_in_lane) and its footprint overlaps a lane (st.lane, or a kind refining it) that the footprints of a and b both overlap (rel.occupies); a road user that is ahead of a or behind b only through another lane, its footprint on no lane a and b share, does not lie between them. False where b is not ahead of a in a shared lane, where their headings are not aligned, or where another road user lies between them in that lane; unknown where one of these relations is unobserved and could change the answer. Not denoted: the distance between them or whether it is enough, a road user ahead in another lane, an oncoming road user, or one ahead outside any lane. |
| `drv.interaction.passes_alongside` | Road user a moves past road user b at the observation, side by side with it and faster than it, travelling the same way: the projections of the two bodies on a's heading share a length (rel.longitudinal_overlap of a and b above zero, so that the bodies are abreast), their headings are aligned (rel.same_direction, with heading_tolerance the cosine of the largest angle between the headings still counted as aligned), and a's speed (kin.speed, m/s) exceeds b's speed by more than speed_tolerance, a magnitude that stands only for the source's speed resolution. It is a state at the observation: false where the bodies are not abreast, where the headings are not aligned, or where a's speed does not exceed b's by more than speed_tolerance; unknown where the overlap, the alignment or either speed is unobserved. Not denoted: on which side of b or in which lane a moves, how close a passes, whether a came up from behind b or will draw wholly ahead of it, whether b is moving or at rest, or a road user moving the other way. |
| `env.civil_time` | the local calendar time of the observation: date, weekday, time of day (from the recording's metadata, not from the scene) **Not a stand-in for:** `kin.time`, which orders observations within a trace and carries no date |
| `fact.highway_works_on_region` | the road user is engaged, at the scene, in construction, maintenance or repair work on the region, snow removal included |
| `fact.on_official_business` | the road user is being operated on the official business of the service that operates it |
| `int.left_turn` | the road user plans, or is preparing, to make a left turn at the target region |
| `kin.extent` | the body's size along its axes about the reference point: a trace writes the half-length, half-width and half-height; a formula reads the full length, width and height, twice each |
| `kin.heading` | direction the body points; a formula reads it normalised: divided by its larger absolute component, then by its length taken to a micrometre, so the vector read is the unit vector times a factor of at least 1 and below 1 + 2·10⁻⁶ (exactly the unit vector where that scaled length is a whole number of micrometres, as for an axis-aligned direction); a zero vector reads unknown |
| `kin.position` | position of the body's reference point |
| `kin.speed` | magnitude of velocity |
| `kin.time` | instant of observation of a scene |
| `prim.conditions_hold` | the structured conditions of a device (`dev.zone_sign`, `dev.regulatory_sign`) hold at the observation for a road user: `env.civil_time` falls in one of its time windows on one of its days (a calendar class is an assumption), and any occupancy or class condition is met |
| `prim.region_lateral_offset` | the signed lateral offset (m, left positive) of a structure region from a road user: the component, perpendicular to the road user's heading, of the vector from its reference point to the point of the region's boundary nearest that reference point; zero where the reference point lies inside the region; where several boundary points are equally nearest, their common component, and undefined where their components differ; unknown where the position, the heading or the boundary is absent |
| `rel.ahead_behind_in_lane` | a is ahead of / behind b in the same lane, along the lane direction |
| `rel.longitudinal_overlap` | the bodies overlap along the subject's heading (side by side): the length the two footprints' projections on that axis share, negative for the gap between the projections; a projection, so neither a contact nor a distance between the bodies |
| `rel.occupies` | a road user's footprint overlaps a lane / region (roadway, shoulder, sidewalk, intersection, crosswalk, stop line, safety zone, bicycle lane, median, alley, curb zone, controlled-access lane, structure) |
| `rel.same_direction` | headings aligned: the cosine of the angle between the headings is above its tolerance, which is the cosine of the largest angle allowed, a ratio between -1 and 1 |
| `rel.surface_gap` | distance between the nearest points of two bodies, each body's footprint read with its own heading and extent: zero when they touch or overlap, never negative; its longitudinal and lateral components are the lengths of the vector between those nearest points along and across the subject's heading, and a read without a component is the distance; a supplied gap with a negative component reads unknown, never as its magnitude, as zero or as contact |
| `ru.aggregate` | membership of a legal aggregate: the atom's literal argument is an aggregate id, `<definition id>::<term>` for the posted definition that applies, or `<law id>:<span>::<term>` for a definition the law itself makes, and the run's reading classifies every road-user class under that id by the definition's words as included, excluded (the definition leaves it out), covered (the definition admits its members only as members of named included classes, which a road user carries beside it, so its own label adds no membership evidence) or unresolved; true when the user carries an included class, unknown when no included class holds and the user carries an unresolved class or an included or unresolved class it might carry is unobserved, false otherwise: a covered or excluded class decides nothing **Not a stand-in for:** a named road-user class for which the applicable definitions and the run's representation decisions permit its own class atom — that class's own atom; an admitted aggregate stays an aggregate even when it contains only one class; a relational role such as who drives or controls a vehicle — never membership; nor a role defined by an observable manoeuvre, such as overtaking — that role is a derived concept |
| `ru.child` | pedestrian who is visibly a child. This class describes a pedestrian person, not a vehicle or device. |
| `ru.occupant_count` | the number of persons in or on a vehicle (an integer attribute of a road user) **Not a stand-in for:** a person arriving at or leaving a vehicle — a change in the count is not the count |
| `st.controlled_access` | a highway with access only at designated points, and its entrance and exit lanes |
| `st.highway` | the entire public way between its boundary lines, including sidewalks and shoulders **Not a stand-in for:** the roadway |
| `st.intersection` | the region where two roadways meet, bounded by the prolongation of their edges; a junction where an alley meets another way (a street, road, highway or alley) is no intersection but a `st.driveway_or_alley_entrance` **Not a stand-in for:** a crosswalk or a stop line — a stop before the crossing is earlier than a stop before the intersection **Refines:** `st.travel_region` |
| `st.lane` | a longitudinal strip of roadway for one line of vehicles **Not a stand-in for:** a half of the roadway or a lateral position within a lane — lane membership is not an offset from the edge, and lane ordinal equals roadway half only on a two-lane road **Refines:** `st.travel_region` |
| `st.lane_adjacency` | left / right neighbouring lane of the same direction, lying side by side with it; lane ordinal within the carriageway and the count of lanes in that direction; ordinal 1 is the leftmost lane, looking along the lane's direction. A recorded neighbour decides the pair; where none is recorded on that side, the pair is false where either region is observed not to be a lane, or where the recorded successor list of either holds the other (a lane ahead or behind on the same line is no neighbour), false on the left of a lane of ordinal 1 and on the right of a lane whose ordinal is its count, and unknown otherwise. A move from a lane into another lane (a lane change) is a move into its left or right neighbour of the same direction, read through this relation; a lane ahead or behind on the same line (`st.lane_connectivity`), or one across a junction, is no such neighbour, and a move into it is no lane change. A lane change is made by a road user travelling along the lane (its heading along the lane's designated direction, within the rule's tolerance) and outside any intersection: a road user crossing the lanes of a way, or whose footprint lies on an intersection, is turning, crossing or passing through, and its move between the lanes or paths there is no lane change. A move out of a lane onto a region that is no lane (a shoulder, a bicycle lane), or across the centre into a lane of the opposite direction, is no lane change either: where a law's words reach such a move, the rule reads it through that region and the road user's position, as the words say **Not a stand-in for:** the marking between two lanes |
| `st.lane_marking` | per side of a lane: **type** ∈ {none, broken, solid, double_solid, solid_broken, dotted, curb}, **colour** ∈ {white, yellow, other} |
| `st.lane_width` | width of a lane at a point |
| `st.obstruction` | a physical object on or beside the roadway that is not a road user; **kind** ∈ {debris, excavation, hose, barrier, stalled_vehicle_wreckage, sidewalk_fixture, mail_drop_box, sidewalk_elevator_or_chute, other}, a `sidewalk_elevator_or_chute` being a freight lift or chute opening in the sidewalk; **protected** attribute, for a hose: a cover or a bridge is laid over it so that a vehicle passes over the cover and not the hose, false where the hose lies bare, unknown where the source does not record it **Not a stand-in for:** a road user, or a temporary traffic control device (`dev.temporary_traffic_control`); nor is a hose's being protected read from its kind — only the **protected** attribute says |
| `st.on_way` | relation: the public way (a `highway` region) a structure region lies on — a lane, roadway, shoulder, crosswalk, stop line, median or any other part of it; an intersection lies on every way that meets there **Not a stand-in for:** nearness to a way (`st.region_geometry`), or the lane a lane leads into (`st.lane_connectivity`) |
| `st.region_geometry` | the reference point and the boundary polygon of a structure region in the world frame, and the ground distance from a road user's body outline to it (zero when they overlap); where the outline is not recorded, every such distance is unknown **Not a stand-in for:** occupancy — a footprint inside a boundary is `rel.occupies`, which a source may observe without geometry |
| `st.reserved_lane` | lane reserved for a class of vehicles; **class** ∈ {high_occupancy, bus, heavy_vehicle, other} **Refines:** `st.lane` |

| parameter | value | unit | convention |
|---|---|---|---|
| `p.following_heading_tolerance` | 0.9 | ratio | cosine of the largest heading difference still counted as travelling the same way in one lane |
| `p.halt_speed_tolerance` | 0.1 | m/s | standstill detection: the largest sampled speed of a standing vehicle, the noise floor of the speed measurement |
| `p.lane_change_critical_gap` | 2.0 | s | critical time gap of lane-change gap acceptance: a road user in the target lane, or an obstruction toward it, nearer than the distance the subject covers in this time leaves no acceptable gap for the lane change |
| `p.left_lane_continuation_time` | 8.0 | s | time a driver needs, once the conditions for leaving the extreme left lane arise, to perceive them and complete a lane change to the right: a perception-reaction time plus the duration of a lane change; a stay under those conditions lasting longer is continuing to operate in that lane |

Admitted aggregates the node claims (a witness's road user is a member when it carries an included class; one carrying only an unresolved class makes the atom unknown):

- `DEF-NRS-484A-020::authorized_emergency_vehicle`: included ru.emergency_vehicle; unresolved (none)
- `DEF-NRS-484A-130::motor_vehicle`: included ru.limousine, ru.moped, ru.motor_vehicle, ru.motorcycle, ru.school_bus, ru.taxicab, ru.tour_or_shuttle_bus, ru.tow_car, ru.trimobile, ru.truck; unresolved ru.bus, ru.commercial_motor_vehicle, ru.emergency_vehicle, ru.fire_apparatus, ru.transit_bus, ru.vehicle_combination
- `DEF-NRS-484A-320::vehicle`: included ru.bus, ru.commercial_motor_vehicle, ru.emergency_vehicle, ru.fire_apparatus, ru.limousine, ru.moped, ru.motor_vehicle, ru.motorcycle, ru.official_vehicle, ru.school_bus, ru.taxicab, ru.tour_or_shuttle_bus, ru.tow_car, ru.trailer, ru.transit_bus, ru.trimobile, ru.truck, ru.vehicle_combination; unresolved (none)
- `DEF-NRS-484A-460-2::high_occupancy_vehicle`: included ru.bus, ru.commercial_motor_vehicle, ru.emergency_vehicle, ru.fire_apparatus, ru.limousine, ru.moped, ru.motor_vehicle, ru.motorcycle, ru.official_vehicle, ru.school_bus, ru.taxicab, ru.tour_or_shuttle_bus, ru.tow_car, ru.trailer, ru.transit_bus, ru.trimobile, ru.truck, ru.vehicle_combination; unresolved (none)

The catalogue is `results/full221-1206-2226/reading.json` (read-only). Values enter a witness's geometry only: a `forbid` scene breaks the bound by a clear margin, a `permit` scene keeps it by one.

Acquisition standard: profile `carla_scene_graph`. Every `headingSince` and `durationWithin` step bound in a rule is exactly `.param "p.heading_since_step_carla_scene_graph"`, the operator's reviewed parameter: name it as it is, never propose it or a value for it. It is the longest interval integrated as one sample, not evidence that no observation is missing.

(no node accepted yet in this library; the skeletons below are the pattern, the Core surface the vocabulary)

```lean
-- library/TrafficSpec/Rules/NRS_484B/NRS_484B_208_1.lean (as written by the harness)
/-
  NRS_484B_208_1 — NRS-484B-208-1

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (boilerplate): 1. Except as otherwise provided in subsection 2,
    s2 (condition): on a controlled-access highway
    s3 (condition): which has two or more clearly marked lanes for traveling in the same direction,
    s4 (obligation): a driver may not continue to operate
    s5 (subject): a motor vehicle
    s6 (condition): in the extreme left lane
    s7 (condition): if the driver knows, or reasonably should know,
    s8 (condition): that he or she is traveling at a rate of speed which is less than the posted speed limit
    s9 (condition): for that portion of the controlled-access highway
    s10 (condition): and is being overtaken in that lane from the rear
    s11 (condition): by a motor vehicle traveling at a higher rate of speed.
    s12 (boilerplate): 2. The requirements of subsection 1 do not apply: (a) To a driver operating a motor vehicle that is:
    s13 (exception): (1) Overtaking another vehicle proceeding in the same direction;
    s14 (exception): (2) Preparing for a left turn
    s15 (exception): at an intersection;
    s16 (exception): (3) Traveling in a lane designated for the use of high-occupancy vehicles pursuant to NRS 484A.460,
    s17 (exception): if the driver complies with the requirements to travel in such a lane
    s17r (reference): [DEF-NRS-484A-460-2, NRS-484B-323-1];
    s18 (exception): or (4) Engaged in the construction, maintenance or repair of the highway, including, without limitation, the removal of snow.
    s19 (standard): (b) When traffic conditions, inclement weather, obstructions or hazards make it necessary to drive in the extreme left lane.
    s20 (exception): (c) When compliance with an official traffic control device or the directions given by a peace officer makes it necessary to drive in the extreme left lane.
    s21 (exception): (d) To the driver of an authorized emergency vehicle
    s22 (exception): in the course of his or her official duties.
    s23 (exception): (e) To a driver operating a motor vehicle within the geographical limits of a city or town.

  Elements (span → atoms, derived):
    s2: atoms ['st.controlled_access', 'st.highway', 'st.on_way', 'rel.occupies', 'st.lane'], derived []
    s3: atoms ['st.lane', 'st.lane_adjacency', 'st.lane_marking'], derived []
    s4: atoms ['rel.occupies', 'st.lane', 'kin.time'], derived []
    s5: atoms ['ru.aggregate=DEF-NRS-484A-130::motor_vehicle'], derived []
    s6: atoms ['rel.occupies', 'st.lane', 'st.lane_adjacency'], derived []
    s7: atoms ['kin.speed'], derived ['drv.interaction.follows']
    s8: atoms ['kin.speed', 'dev.speed_limit_sign', 'dev.speed_limit_beacon', 'dev.governs'], derived []
    s9: atoms ['dev.governs', 'rel.occupies', 'st.lane'], derived []
    s10: atoms ['rel.occupies'], derived ['drv.interaction.follows']
    s11: atoms ['ru.aggregate=DEF-NRS-484A-130::motor_vehicle', 'kin.speed'], derived []
    s13: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived ['drv.interaction.passes_alongside']
    s15: atoms ['st.intersection', 'st.on_way', 'rel.occupies'], derived []
    s17: atoms ['dev.zone_sign', 'dev.governs', 'prim.conditions_hold'], derived [], borrowing ['s17r']
    s16: atoms ['rel.occupies', 'st.reserved_lane', 'ru.aggregate=DEF-NRS-484A-460-2::high_occupancy_vehicle'], derived [], borrowing ['s17r']
    s20: atoms ['dev.lane_control_signal', 'dev.regulatory_sign', 'dev.temporary_traffic_control', 'dev.human_direction', 'dev.governs', 'st.lane', 'st.lane_adjacency'], derived []
    s21: atoms ['ru.aggregate=DEF-NRS-484A-020::authorized_emergency_vehicle'], derived []

  Borrowed words (span → source: the words; no rule is composed, the elements naming the span carry them):
    s17r: DEF-NRS-484A-460-2: Identify the lane as designated for the use of high-occupancy vehicles
    s17r: DEF-NRS-484A-460-2: Determine the conditions for use of the lane, including, without limitation: (1) The number of occupants required per vehicle; and (2) The hours of the day that the use of the lane is restricted

  Literals the text states (each written through its Units constructor):
    s3: 2 count — two

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_208_1

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pFollowingHeadingTolerance : Term := .param "p.following_heading_tolerance"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pLaneChangeCriticalGap : Term := .param "p.lane_change_critical_gap"
def pLeftLaneContinuationTime : Term := .param "p.left_lane_continuation_time"

def zeroMetres : Term := .lit Q.zero .metre

-- TODO(code): class formulas, applicability and obligation — from the node's elements,
-- operationalizations and compositions, using only the claimed names. `.tt` is the placeholder.

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-130::motor_vehicle -/
def clsS : Formula := .tt  -- TODO

/-- Applicability: s2 (condition): on a controlled-access highway; s3 (condition): which has two or more clearly marked lanes for traveling in the same direction,; s6 (condition): in the extreme left lane; s7 (condition): if the driver knows, or reasonably should know,; s8 (condition): that he or she is traveling at a rate of speed which is less than the posted speed limit; s9 (condition): for that portion of the controlled-access highway; s10 (condition): and is being overtaken in that lane from the rear; s11 (condition): by a motor vehicle traveling at a higher rate of speed.; s13 (exception, lifts_duty: negated): (1) Overtaking another vehicle proceeding in the same direction;; s14 (exception, lifts_duty: negated): (2) Preparing for a left turn; s15 (exception, lifts_duty: negated): at an intersection;; s16 (exception, lifts_duty: negated): (3) Traveling in a lane designated for the use of high-occupancy vehicles pursuant to NRS 484A.460,; s17 (exception, lifts_duty: negated): if the driver complies with the requirements to travel in such a lane; s18 (exception, lifts_duty: negated): or (4) Engaged in the construction, maintenance or repair of the highway, including, without limitation, the removal of snow.; s20 (exception, lifts_duty: negated): (c) When compliance with an official traffic control device or the directions given by a peace officer makes it necessary to drive in the extreme left lane.; s21 (exception, lifts_duty: negated): (d) To the driver of an authorized emergency vehicle; s22 (exception, lifts_duty: negated): in the course of his or her official duties.; s23 (exception, lifts_duty: negated): (e) To a driver operating a motor vehicle within the geographical limits of a city or town. -/
def applicability : Formula := .tt  -- TODO

/-- Obligation: s4 (obligation): a driver may not continue to operate; s19 (standard): (b) When traffic conditions, inclement weather, obstructions or hazards make it necessary to drive in the extreme left lane. -/
def obligation : Formula := .tt  -- TODO

def rule : Rule :=
  { id := "NRS_484B_208_1"
    laws := ["NRS-484B-208-1"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := ["asm.within_city_or_town_limits"]
    intentions := ["int.left_turn"]
    facts := ["fact.highway_works_on_region", "fact.on_official_business"]
    operationalizations :=
      [ { standard := "traffic conditions, inclement weather, obstructions or hazards make it necessary to drive in the extreme left lane"
          concepts := ["kin.extent", "kin.speed", "prim.region_lateral_offset", "rel.longitudinal_overlap", "rel.occupies", "rel.surface_gap", "st.lane", "st.lane_adjacency", "st.lane_width", "st.obstruction", "st.region_geometry"]
          params := ["p.lane_change_critical_gap"]
          convention := "lane-change gap acceptance: moving right is not possible where a road user in the right neighbour lane is abreast of the subject or nearer than the distance the subject covers over the critical gap, or where an obstruction on the pavement to the subject's right, within the right lane's width beyond its half-width, is that near; the bound moves with the subject's speed"
          surrogate := false } ]
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_208_1

```

```lean
-- library/TrafficSpecWitness/NRS_484B/NRS_484B_208_1.lean (as written by the harness)
/-
  Witnesses for NRS_484B_208_1.

  TODO(code): describe the geometry once built — the carriageway, the bodies, the instants; every
  figure here is the witness's own and appears nowhere in the rule.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_208_1
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_208_1

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

/-- `forbid` (violated): On a controlled-access highway with three painted-marked lanes in the subject's direction, the subject motor vehicle holds the leftmost lane below the maximum shown by the speed limit sign governing that lane, while a faster motor vehicle follows it immediately behind in that lane. The right neighbour lane is empty and unobstructed, no device or officer closes it, the subject declares no left turn, is no emergency vehicle and has no works record, the lane is no high-occupancy lane, and the trace declares the scene outside any city or town. The situation has lasted longer than the continuation window. -/
def forbidTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ ]  -- TODO users: Build.user <track> [<classes>] (x, y) <heading> <speed> (halfLen, halfWid, halfHt)
      [ ]  -- TODO structures: Build.rect / Build.lane / Build.point …
      [ ]  -- devices

/-- `permit` (compliant): As forbid, but the faster motor vehicle has only just closed up behind the subject, so the conditions have held for less than the continuation window at the judged observation. -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ ]  -- TODO users: Build.user <track> [<classes>] (x, y) <heading> <speed> (halfLen, halfWid, halfHt)
      [ ]  -- TODO structures: Build.rect / Build.lane / Build.point …
      [ ]  -- devices

/-- `idle` (not_applicable): The subject travels alone in the leftmost lane of the controlled-access highway below the posted maximum; no other road user is in the scene, so no motor vehicle follows it. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ ]  -- TODO users: Build.user <track> [<classes>] (x, y) <heading> <speed> (halfLen, halfWid, halfHt)
      [ ]  -- TODO structures: Build.rect / Build.lane / Build.point …
      [ ]  -- devices

/-- `blind` (unknown): As forbid, but the subject's speed is not observed, so whether it travels below the posted limit and slower than its follower is unknown. -/
def blindTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ ]  -- TODO users: Build.user <track> [<classes>] (x, y) <heading> <speed> (halfLen, halfWid, halfHt)
      [ ]  -- TODO structures: Build.rect / Build.lane / Build.point …
      [ ]  -- devices

/-- `branch_1` (not_applicable): As forbid, but a vehicle travels abreast of the subject in the right neighbour lane, so traffic makes it necessary to stay in the leftmost lane. -/
def branch_1Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ ]  -- TODO users: Build.user <track> [<classes>] (x, y) <heading> <speed> (halfLen, halfWid, halfHt)
      [ ]  -- TODO structures: Build.rect / Build.lane / Build.point …
      [ ]  -- devices

/-- `branch_2` (not_applicable): As forbid, but the trace declares the scene within the geographical limits of a city. -/
def branch_2Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ ]  -- TODO users: Build.user <track> [<classes>] (x, y) <heading> <speed> (halfLen, halfWid, halfHt)
      [ ]  -- TODO structures: Build.rect / Build.lane / Build.point …
      [ ]  -- devices

/-- `branch_3` (not_applicable): As forbid, but the subject is passing alongside a slower vehicle in the right neighbour lane, travelling the same way. -/
def branch_3Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ ]  -- TODO users: Build.user <track> [<classes>] (x, y) <heading> <speed> (halfLen, halfWid, halfHt)
      [ ]  -- TODO structures: Build.rect / Build.lane / Build.point …
      [ ]  -- devices

/-- `branch_4` (not_applicable): As forbid, but a lane control signal governing the right neighbour lane shows red_x. -/
def branch_4Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ ]  -- TODO users: Build.user <track> [<classes>] (x, y) <heading> <speed> (halfLen, halfWid, halfHt)
      [ ]  -- TODO structures: Build.rect / Build.lane / Build.point …
      [ ]  -- devices

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_208_1"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["kin.speed"]
  , witness "branch_1" branch_1Trace .notApplicable
  , witness "branch_2" branch_2Trace .notApplicable
  , witness "branch_3" branch_3Trace .notApplicable
  , witness "branch_4" branch_4Trace .notApplicable ]

end TrafficSpecWitness.NRS_484B_208_1

```

Run exactly this command, nothing more and nothing else:

```
python -m harness gate --run_id full221-1206-2226 --node_id NRS_484B_208_1
```

It prints the verdict and its details. The verdicts on your files: SCOPE_VIOLATION, BUILD_FAIL, UNSOUND, CHECK_FAIL, UNANCHORED_VARIABLE, DECLARATION_MISMATCH, SCOPE_NARROWED, UNEXPRESSED, UNCLAIMED_ATOM, UNUSED_CLAIM, BARE_LITERAL, WITNESS_FAIL, VACUOUS, PARAM_MISMATCH, GATE_TIMEOUT, OK. `INFRA` is not one: the toolchain or the run did not let the gate judge your files. Budget: 6 runs; the harness re-runs the gate itself after you stop, on the files as they are then.


## Access

- You **edit** `/scratch/fsw/portfolios/av/projects/av_alpamayo_reasoning/users/wcong/WorldModelSpec/.worktrees/full221-v4/WorldModelSpec/pipeline/traffic-spec-agent/library/TrafficSpec/Rules/NRS_484B/NRS_484B_208_1.lean` and `/scratch/fsw/portfolios/av/projects/av_alpamayo_reasoning/users/wcong/WorldModelSpec/.worktrees/full221-v4/WorldModelSpec/pipeline/traffic-spec-agent/library/TrafficSpecWitness/NRS_484B/NRS_484B_208_1.lean` with the Edit and Write tools, and write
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

1. **Two files.** Edit `/scratch/fsw/portfolios/av/projects/av_alpamayo_reasoning/users/wcong/WorldModelSpec/.worktrees/full221-v4/WorldModelSpec/pipeline/traffic-spec-agent/library/TrafficSpec/Rules/NRS_484B/NRS_484B_208_1.lean` and `/scratch/fsw/portfolios/av/projects/av_alpamayo_reasoning/users/wcong/WorldModelSpec/.worktrees/full221-v4/WorldModelSpec/pipeline/traffic-spec-agent/library/TrafficSpecWitness/NRS_484B/NRS_484B_208_1.lean` only; their paths and the namespace
   `TrafficSpec.Rules.NRS_484B_208_1` are derived from the node id and are not yours to choose. Declare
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

Working directory: `/scratch/fsw/portfolios/av/projects/av_alpamayo_reasoning/users/wcong/WorldModelSpec/.worktrees/full221-v4/WorldModelSpec/pipeline/traffic-spec-agent/results/full221-1206-2226/iter-002/code/NRS_484B_208_1`. Write `task_result.md` there.
