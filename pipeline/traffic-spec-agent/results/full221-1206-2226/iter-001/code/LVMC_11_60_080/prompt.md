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
 "node_id": "LVMC_11_60_080",
 "law_refs": [
  "LVMC-11-60-080"
 ],
 "subject": {
  "binder": "s",
  "class_elements": [
   "ru.aggregate=DEF-NRS-484A-320::vehicle"
  ]
 },
 "segmentation": [
  {
   "id": "u1",
   "text": "Except for authorized emergency vehicles",
   "role": "exception"
  },
  {
   "id": "u2",
   "text": "it is unlawful to stop, stand or park",
   "role": "obligation"
  },
  {
   "id": "u3",
   "text": "a vehicle of any description",
   "role": "subject"
  },
  {
   "id": "u4",
   "text": "for any purpose or period of time",
   "role": "condition"
  },
  {
   "id": "u5",
   "text": "at any area designated as a taxistand",
   "role": "condition"
  },
  {
   "id": "u6",
   "text": "in accordance with the provisions of Section 11.60.050 et seq. [DEF-LVMC-11-60-050]",
   "role": "reference"
  },
  {
   "id": "u7",
   "text": "provided, however, that any such other vehicle may temporarily stop thereat",
   "role": "exception"
  },
  {
   "id": "u8",
   "text": "subject to the provisions of this Code",
   "role": "condition"
  },
  {
   "id": "u9",
   "text": "only for the purpose of and while actually and",
   "role": "exception"
  },
  {
   "id": "u10",
   "text": "expeditiously",
   "role": "standard"
  },
  {
   "id": "u11",
   "text": "engaged in unloading passengers",
   "role": "exception"
  },
  {
   "id": "u12",
   "text": "when such stopping does not interfere",
   "role": "standard"
  },
  {
   "id": "u13",
   "text": "with any cab lawfully entitled to occupy such stand",
   "role": "condition"
  },
  {
   "id": "u14",
   "text": "waiting to enter or about to enter upon such stand",
   "role": "condition"
  }
 ],
 "elements": [
  {
   "span": "u1",
   "atoms": [
    "ru.aggregate=DEF-NRS-484A-020::authorized_emergency_vehicle"
   ],
   "derived": [],
   "justification": "'authorized emergency vehicle' is DEF-NRS-484A-020 (\"a vehicle permitted to depart from certain traffic laws when equipped and operated in the manner provided by law\"), admitted as DEF-NRS-484A-020::authorized_emergency_vehicle; the duty does not apply to its members (membership false required; unknown where unknown)."
  },
  {
   "span": "u2",
   "atoms": [
    "rel.surface_gap",
    "dev.governs",
    "dev.human_direction",
    "dev.stop_sign",
    "dev.traffic_signal",
    "dev.railway_signal_or_gate",
    "st.travel_region",
    "rel.occupies"
   ],
   "derived": [
    "drv.motion.at_rest",
    "drv.interaction.in_path_ahead"
   ],
   "justification": "'stop' where prohibited is DEF-NRS-484A-260: \"when prohibited, any halting, even momentarily, of a vehicle, whether occupied or not, except when necessary to avoid conflict with other traffic or in compliance with the directions of a police officer or official traffic-control device\" (DEF-NRS-484A-255, 'when required', is not this use). Any halting is drv.motion.at_rest (\"The road user is at rest at the observation\"); standing and parking (DEF-NRS-484A-250, DEF-NRS-484A-155) are halts, so the prohibition of any halt carries all three words. The definition's exceptions are carried with the word: a halt necessary to avoid conflict with other traffic is read through another road user in the vehicle's path ahead (drv.interaction.in_path_ahead: \"b is in front of a along a's heading and within the width a's body sweeps\") with the gap between the bodies (rel.surface_gap, \"distance between the nearest points of two bodies\") within the standstill queue spacing, whatever lane that road user is in; a halt in compliance with directions is read from the directing source and its association with the vehicle: a police officer (dev.human_direction, role police_officer, indication stop) or a device (a dev.traffic_signal displaying circular_red, a red_arrow or flashing_red, a dev.stop_sign, or a dev.railway_signal_or_gate with lights flashing or gate down) that governs (dev.governs, \"the travel regions whose traffic the device controls\") a travel region the vehicle occupies (rel.occupies)."
  },
  {
   "span": "u3",
   "atoms": [
    "ru.aggregate=DEF-NRS-484A-320::vehicle"
   ],
   "derived": [],
   "justification": "'vehicle' is DEF-NRS-484A-320 (\"every device in, upon or by which any person or property is or may be transported or drawn upon a highway\", with its exclusions), admitted as DEF-NRS-484A-320::vehicle; 'of any description' adds no restriction."
  },
  {
   "span": "u5",
   "atoms": [
    "rel.occupies",
    "st.curb_zone"
   ],
   "derived": [],
   "source_spans": [
    "u6"
   ],
   "justification": "The taxistand is the stand DEF-LVMC-11-60-050 describes: \"at stands designated therefor, as herein provided, and marked by appropriate signs and curb painting by the Traffic Engineer\" — a marked length of curb: st.curb_zone \"a signed or marked length of curb; kind ∈ {... taxicab_stand ...}; colour ... where the curb itself is painted\", kind taxicab_stand. The vehicle is at it where rel.occupies holds (\"a road user's footprint overlaps a lane / region (... curb zone ...)\"). Same mapping as the index for 'in a taxicab stand'."
  },
  {
   "span": "u7",
   "atoms": [],
   "derived": [
    "drv.motion.at_rest"
   ],
   "justification": "'may temporarily stop thereat': a halt (drv.motion.at_rest) of the vehicle with its footprint on the same taxistand; its temporariness is bounded with the standard on 'expeditiously'. 'any such other vehicle' is a vehicle the prohibition binds (not an authorized emergency vehicle, nor a cab entitled to the stand: see u13)."
  },
  {
   "span": "u9",
   "atoms": [
    "sig.door_open"
   ],
   "derived": [],
   "justification": "'only for the purpose of and while actually' unloading: the purpose is read through the conduct it explains, sig.door_open \"a door open; side ∈ {traffic, curb}\", at the judged observation (purpose reading). An open door is the physical passage of passengers, not a signal such as a lamp or horn the subject emits to claim an exemption."
  },
  {
   "span": "u11",
   "atoms": [
    "sig.door_open"
   ],
   "derived": [],
   "justification": "Unloading passengers is read through an open door of the halted vehicle (sig.door_open \"a door open\"); the trace does not tell unloading from loading, disclosed as a purpose reading."
  },
  {
   "span": "u13",
   "atoms": [
    "ru.taxicab",
    "rel.occupies",
    "st.curb_zone"
   ],
   "derived": [],
   "justification": "'cab' has no definition in the table; it is read by ru.taxicab: \"a taxicab. Legal classification: the source lists this class for a road user only where it confirms that the road user is a taxicab under NRS 484A.270\". A cab 'lawfully entitled to occupy such stand' is a taxicab, the stand being \"set aside for taxicabs to stand for passengers\" (DEF-NRS-484B-067); 'such stand' is the same taxistand region the subject occupies (rel.occupies of st.curb_zone). The same words show that a cab entitled to the stand is not 'such other vehicle': a subject that is a taxicab is outside the prohibition."
  },
  {
   "span": "u14",
   "atoms": [
    "rel.occupies",
    "st.curb_zone"
   ],
   "derived": [
    "drv.interaction.in_path_ahead"
   ],
   "justification": "A cab 'waiting to enter or about to enter upon such stand' is one whose footprint does not overlap the stand (rel.occupies false of the same curb zone) and that has the halted vehicle in its path ahead (drv.interaction.in_path_ahead of the cab and the subject: \"b is in front of a along a's heading and within the width a's body sweeps moving straight on, so that a cannot move straight ahead without coming up to b\"): the waiting or the imminent entry read through its position and motion toward the stand the subject occupies."
  }
 ],
 "operationalizations": [
  {
   "span": "u10",
   "standard": "expeditiously (and temporarily) engaged in unloading",
   "concepts": [
    "drv.motion.at_rest",
    "kin.time",
    "sig.door_open"
   ],
   "params": [
    "p.door_open_passenger_time"
   ],
   "convention": "The unloading is expeditious where the time (kin.time) since the vehicle's halt on the taxistand last began (drv.motion.at_rest with its footprint on the stand) is at most the time a passenger needs to alight through a door with belongings; a longer halt is no longer expeditious unloading.",
   "surrogate": false
  },
  {
   "span": "u12",
   "standard": "does not interfere with a cab waiting or about to enter",
   "concepts": [
    "drv.interaction.in_path_ahead",
    "rel.surface_gap",
    "ru.taxicab"
   ],
   "params": [
    "p.taxistand_approach_reach"
   ],
   "convention": "The halt interferes where some taxicab outside the stand has the halted vehicle in its path ahead and the gap between their bodies is at most the reach of a short queue of cabs at a curbside stand; no such cab, no interference.",
   "surrogate": false
  }
 ],
 "assumptions": [],
 "intentions": [],
 "facts": [],
 "compositions": [
  {
   "span": "u6",
   "as": "definition",
   "source": "DEF-LVMC-11-60-050",
   "quote": "at stands designated therefor, as herein provided, and marked by appropriate signs and curb painting by the Traffic Engineer"
  }
 ],
 "no_effect": [],
 "rule_sets": [],
 "cases": [],
 "purposes": [
  {
   "purpose": "standing_or_parking",
   "span": "u2",
   "why": "The words constrain where a vehicle may stop, stand or park: not at a taxistand."
  }
 ],
 "residues": [
  {
   "span": "u4",
   "why": "'for any purpose or period of time' widens the prohibition to every halt whatever its purpose or length; it imposes no condition, so the duty is the same whether or not the words hold.",
   "scope": "none"
  },
  {
   "span": "u8",
   "why": "'subject to the provisions of this Code' leaves the other provisions in force over the permitted stop; whether the stop complies with them is judged by those provisions, and this provision's verdict on the stop is the same either way.",
   "scope": "none"
  }
 ],
 "exception_kinds": [
  {
   "span": "u1",
   "kind": "lifts_duty"
  },
  {
   "span": "u7",
   "kind": "meets_duty"
  },
  {
   "span": "u9",
   "kind": "meets_duty"
  },
  {
   "span": "u11",
   "kind": "meets_duty"
  }
 ],
 "binders": [
  {
   "name": "s",
   "class_elements": [
    "ru.aggregate=DEF-NRS-484A-320::vehicle"
   ]
  }
 ],
 "applicability": "The subject s is a vehicle (DEF-NRS-484A-320::vehicle), not an authorized emergency vehicle (DEF-NRS-484A-020::authorized_emergency_vehicle) and not a taxicab (ru.taxicab), and its footprint overlaps a taxicab_stand curb zone r at the observation.",
 "obligation": "s is not at rest (drv.motion.at_rest, p.halt_speed_tolerance) on r, except where (a) some road user lies in s's path ahead (drv.interaction.in_path_ahead) with the gap between their bodies (rel.surface_gap) at most p.queue_standstill_gap; or (b) a police officer (dev.human_direction, role police_officer, indication stop), a traffic signal displaying circular_red, a red_arrow or flashing_red, a stop sign, or a railway signal or gate with lights flashing or gate down governs (dev.governs) a travel region s occupies; or (c) s has a door open (sig.door_open), the time since s's halt with its footprint on r last began is at most p.door_open_passenger_time, and no taxicab whose footprint does not overlap r has s in its path ahead with the gap between their bodies at most p.taxistand_approach_reach. Violated where s is at rest on r and none of (a)-(c) holds; compliant where s moves or one of them holds; unknown where an unobserved atom could change the verdict.",
 "params": [
  "p.halt_speed_tolerance",
  "p.queue_standstill_gap",
  "p.door_open_passenger_time",
  "p.taxistand_approach_reach"
 ],
 "narrowings": [
  {
   "span": "u5",
   "why": "The designation of the taxistand is read through the presence of the signed or painted curb zone of kind taxicab_stand.",
   "kind": "observable_reading",
   "category": "status"
  },
  {
   "span": "u9",
   "why": "The purpose of unloading is read through an open door of the halted vehicle.",
   "kind": "observable_reading",
   "category": "purpose"
  },
  {
   "span": "u11",
   "why": "Unloading passengers is read through an open door; the trace cannot tell unloading from loading, so a loading halt with a door open within the bound is also excepted.",
   "kind": "observable_reading",
   "category": "purpose"
  },
  {
   "span": "u13",
   "why": "A cab's lawful entitlement to occupy the stand is read through its taxicab class, the stand being set aside for taxicabs.",
   "kind": "observable_reading",
   "category": "status"
  },
  {
   "span": "u14",
   "why": "A cab about to enter the stand is read through its position behind the halted vehicle in its path ahead; an entry from another side of the stand is not read.",
   "kind": "observable_reading",
   "category": "intention"
  },
  {
   "span": "u12",
   "why": "Interference is read only with a cab coming up behind the halted vehicle, within the queue reach; an obstruction of a cab approaching the stand from another direction is not read."
  }
 ],
 "scenarios": [
  {
   "name": "forbid",
   "expected": "violated",
   "narrative": "A passenger car, no taxicab and no emergency vehicle, is at rest with its doors closed and its footprint on a taxicab_stand curb zone; nothing lies in its path ahead and no device or officer governs its lane."
  },
  {
   "name": "permit",
   "expected": "compliant",
   "narrative": "The same car halts on the taxicab stand with its curb-side door open while a passenger alights, for twenty seconds, no taxicab near; it then drives away."
  },
  {
   "name": "idle",
   "expected": "not_applicable",
   "narrative": "The car is at rest on a lane far from any taxicab stand."
  },
  {
   "name": "blind",
   "expected": "unknown",
   "narrative": "The car's footprint is on the taxicab stand with its doors closed, but its speed is not observed.",
   "masked": [
    "kin.speed"
   ]
  },
  {
   "name": "branch_1",
   "expected": "violated",
   "narrative": "The car halts on the stand with its door open for twenty seconds while a taxicab, outside the stand, waits at rest directly behind it five metres back."
  },
  {
   "name": "branch_2",
   "expected": "violated",
   "narrative": "The car halts on the stand with its door open for three minutes, no taxicab near."
  },
  {
   "name": "branch_3",
   "expected": "compliant",
   "narrative": "The car is at rest on the stand because a vehicle at rest lies directly in its path ahead two metres away."
  },
  {
   "name": "branch_4",
   "expected": "not_applicable",
   "narrative": "An authorized emergency vehicle is at rest on the taxicab stand with its doors closed."
  },
  {
   "name": "branch_5",
   "expected": "not_applicable",
   "narrative": "A taxicab stands on the taxicab stand with its doors closed."
  },
  {
   "name": "purpose_standing_or_parking_halt",
   "expected": "violated",
   "narrative": "A passenger car with its footprint on a taxicab stand, at rest with its doors closed, nothing ahead and no device governing it."
  },
  {
   "name": "purpose_standing_or_parking_move",
   "expected": "compliant",
   "narrative": "The same car on the same taxicab stand, moving through it at 2 m/s with its doors closed."
  }
 ],
 "literals": [],
 "param_proposals": [
  {
   "name": "p.halt_speed_tolerance",
   "unit": "m/s",
   "value": 0.1,
   "convention": "standstill detection: the largest sampled speed of a standing vehicle, the noise floor of the speed measurement",
   "source": "speed resolution of vehicle data recorders and tracked-object velocity noise"
  },
  {
   "name": "p.queue_standstill_gap",
   "unit": "m",
   "value": 4.0,
   "convention": "largest gap between the bodies of a halted vehicle and the road user directly in its path ahead at which the vehicle is held in place by it: the standstill spacing of queued vehicles",
   "source": "standstill spacing of queued vehicles in car-following models and queue observations"
  },
  {
   "name": "p.door_open_passenger_time",
   "unit": "s",
   "value": 60.0,
   "convention": "time a passenger needs to board or alight through a vehicle door with belongings, about a minute",
   "source": "curbside passenger dwell-time observations"
  },
  {
   "name": "p.taxistand_approach_reach",
   "unit": "m",
   "value": 12.0,
   "convention": "largest gap between the bodies of a taxicab and a vehicle halted on a taxicab stand ahead of it at which the cab is waiting to enter the stand or about to enter it: two curbside cab spaces of a stand",
   "source": "curbside taxicab stand design: about six metres of curb per cab space"
  }
 ],
 "gaps": [],
 "gap_resolutions": [],
 "planned_on": {},
 "planned_on_concepts": {
  "drv.interaction.in_path_ahead": {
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

### Definition sources (posted text the harness took from the corpus, whole, with the definitions that apply to it: a `definition` reference of the record borrows words from it; its own duties are not judged here)

#### `DEF-LVMC-11-60-050` — Taxistands—Use required
_LVMC 11.60.050_

It is unlawful for any person to park a vehicle, as herein defined, for the purpose of seeking or awaiting employment in any place upon the streets in the City, other than at stands designated therefor, as herein provided, and marked by appropriate signs and curb painting by the Traffic Engineer.

Posted definitions that apply to its words:

- `DEF-NRS-484A-155` — “Park” or “parking” means the standing of a vehicle, whether occupied or not, otherwise than temporarily for the purpose of and while actually engaged in loading or unloading of merchandise or passengers.
- `DEF-NRS-484A-250` — “Stand” or “standing” means the halting of a vehicle, whether occupied or not, otherwise than for the purpose of and while actually engaged in receiving or discharging passengers.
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
- `DEF-NRS-484A-265` — “Street” means the entire width between the boundary lines of every highway inside the territorial limits of a city when any part of such highway is open to the use of the public for purposes of vehicular traffic.


- rule: `/scratch/fsw/portfolios/av/projects/av_alpamayo_reasoning/users/wcong/WorldModelSpec/.worktrees/full221-v4/WorldModelSpec/pipeline/traffic-spec-agent/library/TrafficSpec/Rules/LVMC_11/LVMC_11_60_080.lean` — `namespace TrafficSpec.Rules.LVMC_11_60_080`, `def rule : Rule`
- witness: `/scratch/fsw/portfolios/av/projects/av_alpamayo_reasoning/users/wcong/WorldModelSpec/.worktrees/full221-v4/WorldModelSpec/pipeline/traffic-spec-agent/library/TrafficSpecWitness/LVMC_11/LVMC_11_60_080.lean` — `namespace TrafficSpecWitness.LVMC_11_60_080`, `def scenarios : List Scenario`
- imports: the rule file imports `TrafficSpec.Core.Language.Rule` only; the witness file imports `TrafficSpec.Rules.LVMC_11.LVMC_11_60_080` and `TrafficSpec.Core.Evidence.Builders`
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
| `drv.interaction.in_path_ahead` | formula | Road user b lies in road user a's path ahead at the observation: b is in front of a along a's heading and within the width a's body sweeps moving straight on, so that a cannot move straight ahead without coming up to b. Observed as: the bearing of b from a in a's frame (rel.bearing, m) has a positive longitudinal component, and the magnitude of its lateral component is at most half the sum of a's width and b's width (kin.extent, read as full widths). It is a state at the observation: false where b lies beside a, behind a, or farther to the side than that half sum; unknown where the bearing or either width is unobserved. Not denoted: how far ahead b lies or the gap between the bodies, whether either moves or in which direction, the lane or region either occupies, whether a's path bends, or whether the bodies touch. |  | a:track, b:track |  | kin.extent, rel.bearing | no concept |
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
def ru_taxicab (s : Scene) (x : TrackId) : Option Bool := hasClass s x .taxicab
def ru_aggregate (s : Scene) (x : TrackId) (members : List RoadUserClass) : Option Bool :=  -- (body continues in Vocab/Atoms.lean)
def kin_time (s : Scene) : Timestamp := s.t
def kin_speed (s : Scene) (x : TrackId) : Option Q := (s.user x).bind (·.kin.speed)
def kin_extent (s : Scene) (x : TrackId) : Option (Q × Q × Q) := (s.user x).bind (·.kin.extent)
def isKind (s : Scene) (r : RegionId) (k : StructureKind) : Option Bool :=  -- (body continues in Vocab/Atoms.lean)
def st_travel_region (s : Scene) (r : RegionId) : Option Bool := isKind s r .travelRegion
def st_curb_zone (s : Scene) (r : RegionId) : Option Bool := isKind s r .curbZone
def st_curb_zone_kind (s : Scene) (r : RegionId) : Option CurbZoneKind := (s.structure? r).bind (·.curbKind)
def st_curb_zone_colour (s : Scene) (r : RegionId) : Option CurbColour := (s.structure? r).bind (·.curbColour)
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
def dev_stop_sign (s : Scene) (d : DeviceId) : Option Bool := devKind s d .stopSign
def dev_railway_signal_or_gate (s : Scene) (d : DeviceId) : Option Bool := devKind s d .railwaySignalOrGate
def dev_railway_signal_or_gate_lights (s : Scene) (d : DeviceId) : Option RailLights := (s.device d).bind (·.railLights)
def dev_railway_signal_or_gate_gate (s : Scene) (d : DeviceId) : Option GateState := (s.device d).bind (·.gate)
def dev_railway_signal_or_gate_bell (s : Scene) (d : DeviceId) : Option Bool := (s.device d).bind (·.bell)
def dev_human_direction (s : Scene) (d : DeviceId) : Option Bool := devKind s d .humanDirection
def dev_human_direction_role (s : Scene) (d : DeviceId) : Option HumanRole := (s.device d).bind (·.humanRole)
def dev_human_direction_indication (s : Scene) (d : DeviceId) : Option HumanIndication := (s.device d).bind (·.humanIndication)
def dev_governs (s : Scene) (d : DeviceId) (r : RegionId) : Option Bool :=  -- (body continues in Vocab/Atoms.lean)
def dev_governs_regions (s : Scene) (d : DeviceId) : Option (List RegionId) :=  -- (body continues in Vocab/Atoms.lean)
def devicesOfKind (s : Scene) (k : DeviceKind) : List DeviceId :=  -- (body continues in Vocab/Atoms.lean)
def deviceCandidates (s : Scene) (k : DeviceKind) : List DeviceId :=  -- (body continues in Vocab/Atoms.lean)
def sig_door_open (s : Scene) (x : TrackId) : Option (List DoorSide) := (s.user x).bind (·.sig.doorsOpen)
def sig_door_open_side (s : Scene) (x : TrackId) (side : DoorSide) : Option Bool := (sig_door_open s x).map (·.contains side)
def rel_surface_gap (s : Scene) (a b : TrackId) : Option (Q × Q) :=  -- (body continues in Vocab/Atoms.lean)
def rel_surface_gap_longitudinal (s : Scene) (a b : TrackId) : Option Q := (rel_surface_gap s a b).map (·.1)
def rel_surface_gap_lateral (s : Scene) (a b : TrackId) : Option Q := (rel_surface_gap s a b).map (·.2)
def rel_surface_gap_distance (s : Scene) (a b : TrackId) : Option Q := (rel_surface_gap s a b).map Geom.norm
def rel_bearing (s : Scene) (a b : TrackId) : Option Vec :=  -- (body continues in Vocab/Atoms.lean)
def rel_bearing_right (s : Scene) (a b : TrackId) : Option Bool := (rel_bearing s a b).map fun v => Q.lt v.2 Q.zero
def rel_bearing_left (s : Scene) (a b : TrackId) : Option Bool := (rel_bearing s a b).map fun v => Q.gt v.2 Q.zero
def rel_bearing_ahead (s : Scene) (a b : TrackId) : Option Bool := (rel_bearing s a b).map fun v => Q.gt v.1 Q.zero
def rel_bearing_behind (s : Scene) (a b : TrackId) : Option Bool := (rel_bearing s a b).map fun v => Q.lt v.1 Q.zero
```

(The accessor and primitive tables are cut to what the record claims and what its concepts read; every other name is off limits for this task, and the whole tables are in the files named.)

### Primitives (`Vocab/Primitives.lean`): Lean signature (the parameters after the tracks are the formula's `params`, in order), contract, formula arity
```lean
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
| `dev.governs` | relation: the travel regions whose traffic the device controls — a lane, reserved lane, turn lane, centre turn lane, bicycle lane or path, roadway, one-way roadway or shoulder — or an intersection, read as control of the junction itself and of nothing else (no closure to the lanes that enter it); never a highway, a controlled-access region or a region no vehicle travels in. Unknown where the source does not observe what a device governs. A source may list only the carriers a device governs and never the intersection, so control of an intersection is read through a governed carrier that enters it (`st.lane_enters`); a rule reads a device's governance of the intersection itself only beside that reading, never in its place **Not a stand-in for:** a position — the region a device governs is not where a halt is required |
| `dev.human_direction` | a person directing traffic and the direction given; **role** ∈ {police_officer, flagger, school_crossing_guard, railroad_flagger, fire_official}, a `fire_official` being the fire department official in command at the scene of a fire; **indication** ∈ {stop, proceed, slow, turn(dir)} **Not a stand-in for:** a permission or a consent the role may give — what was directed is the **indication**, and a role is never read as another (a fire official is no police officer) |
| `dev.railway_signal_or_gate` | the devices at a level crossing; **lights** ∈ {flashing, dark}; **gate** ∈ {up, lowering, down, raising, none}; **bell** attribute |
| `dev.stop_sign` | regulatory sign requiring a full halt |
| `dev.traffic_signal` | a signal head; **state** ∈ {circular_green, circular_yellow, circular_red, green_arrow(dir), yellow_arrow(dir), red_arrow(dir), flashing_yellow_arrow(dir), flashing_red, flashing_yellow, dark, unknown} with dir ∈ {left, right, straight, u_turn}; several states may be displayed at once; **uncovered** attribute for an installed head whose faces are not covered; **mounting** ∈ {roadside, overhead}: where the head is mounted relative to the roadway it serves — on a post or structure at the side of the roadway, or over the roadway — as the source records it, unknown where the source does not record it |
| `drv.interaction.in_path_ahead` | Road user b lies in road user a's path ahead at the observation: b is in front of a along a's heading and within the width a's body sweeps moving straight on, so that a cannot move straight ahead without coming up to b. Observed as: the bearing of b from a in a's frame (rel.bearing, m) has a positive longitudinal component, and the magnitude of its lateral component is at most half the sum of a's width and b's width (kin.extent, read as full widths). It is a state at the observation: false where b lies beside a, behind a, or farther to the side than that half sum; unknown where the bearing or either width is unobserved. Not denoted: how far ahead b lies or the gap between the bodies, whether either moves or in which direction, the lane or region either occupies, whether a's path bends, or whether the bodies touch. |
| `drv.motion.at_rest` | The road user is at rest at the observation: "complete cessation from movement", observed on the sampled speed. It holds where the road user's speed (kin.speed, m/s) is at most the tolerance speed_tolerance, a magnitude that stands only for the source's speed resolution, so that measurement noise on a standing body still reads as at rest; it fails where the speed exceeds that tolerance, and it is unknown where the speed is not observed. It states the observation only: not how long the road user has been at rest, not where it is, not why it halted, and not whether its engine runs, its parking brake is set or its brake lamps are lit. |
| `kin.extent` | the body's size along its axes about the reference point: a trace writes the half-length, half-width and half-height; a formula reads the full length, width and height, twice each |
| `kin.speed` | magnitude of velocity |
| `kin.time` | instant of observation of a scene |
| `rel.bearing` | direction of b from a in a's frame (for "on the right of", "immediately to the rear") |
| `rel.occupies` | a road user's footprint overlaps a lane / region (roadway, shoulder, sidewalk, intersection, crosswalk, stop line, safety zone, bicycle lane, median, alley, curb zone, controlled-access lane, structure) |
| `rel.surface_gap` | distance between the nearest points of two bodies, each body's footprint read with its own heading and extent: zero when they touch or overlap, never negative; its longitudinal and lateral components are the lengths of the vector between those nearest points along and across the subject's heading, and a read without a component is the distance; a supplied gap with a negative component reads unknown, never as its magnitude, as zero or as contact |
| `ru.aggregate` | membership of a legal aggregate: the atom's literal argument is an aggregate id, `<definition id>::<term>` for the posted definition that applies, or `<law id>:<span>::<term>` for a definition the law itself makes, and the run's reading classifies every road-user class under that id by the definition's words as included, excluded (the definition leaves it out), covered (the definition admits its members only as members of named included classes, which a road user carries beside it, so its own label adds no membership evidence) or unresolved; true when the user carries an included class, unknown when no included class holds and the user carries an unresolved class or an included or unresolved class it might carry is unobserved, false otherwise: a covered or excluded class decides nothing **Not a stand-in for:** a named road-user class for which the applicable definitions and the run's representation decisions permit its own class atom — that class's own atom; an admitted aggregate stays an aggregate even when it contains only one class; a relational role such as who drives or controls a vehicle — never membership; nor a role defined by an observable manoeuvre, such as overtaking — that role is a derived concept |
| `ru.taxicab` | a taxicab. Legal classification: the source lists this class for a road user only where it confirms that the road user is a taxicab under NRS 484A.270, and lists it for every road user it so confirms, marking the class unobserved where it cannot decide (the pipeline trusts that classification and checks no evidence of the conditions that definition states) |
| `sig.door_open` | a door open; **side** ∈ {traffic, curb} |
| `st.curb_zone` | a signed or marked length of curb; **kind** ∈ {passenger_loading, freight_loading, tour_bus_loading, restricted_parking, bus_stop, taxicab_stand, fire_lane, no_stopping, no_parking}; **colour** ∈ {red, yellow, white, blue, gray, none} where the curb itself is painted |
| `st.travel_region` | **Abstract.** the union of the kinds a device can govern (`dev.governs`): a lane and the kinds that refine it, a bicycle lane or path, a roadway and the kinds that refine it, a shoulder, or an intersection; a region is a travel region exactly when it is of one of them **Not a stand-in for:** the extent of a highway (`st.highway`, `st.on_way`) — a sidewalk, a crosswalk, a stop line or the way as a whole is no travel region; travel along or across a way, which the road user's motion and the region's direction state, never the kind of the region occupied; or which entry into an intersection a region is (`st.lane_enters`, `st.entrance_of`) |

| parameter | value | unit | convention |
|---|---|---|---|
| `p.door_open_passenger_time` | 60.0 | s | time a passenger needs to board or alight through a vehicle door with belongings, about a minute |
| `p.halt_speed_tolerance` | 0.1 | m/s | standstill detection: the largest sampled speed of a standing vehicle, the noise floor of the speed measurement |
| `p.queue_standstill_gap` | 4.0 | m | largest gap between the bodies of a halted vehicle and the road user directly in its path ahead at which the vehicle is held in place by it: the standstill spacing of queued vehicles |
| `p.taxistand_approach_reach` | 12.0 | m | largest gap between the bodies of a taxicab and a vehicle halted on a taxicab stand ahead of it at which the cab is waiting to enter the stand or about to enter it: two curbside cab spaces of a stand |

Admitted aggregates the node claims (a witness's road user is a member when it carries an included class; one carrying only an unresolved class makes the atom unknown):

- `DEF-NRS-484A-020::authorized_emergency_vehicle`: included ru.emergency_vehicle; unresolved (none)
- `DEF-NRS-484A-320::vehicle`: included ru.bus, ru.commercial_motor_vehicle, ru.emergency_vehicle, ru.fire_apparatus, ru.limousine, ru.moped, ru.motor_vehicle, ru.motorcycle, ru.official_vehicle, ru.school_bus, ru.taxicab, ru.tour_or_shuttle_bus, ru.tow_car, ru.trailer, ru.transit_bus, ru.trimobile, ru.truck, ru.vehicle_combination; unresolved (none)

The catalogue is `results/full221-1206-2226/reading.json` (read-only). Values enter a witness's geometry only: a `forbid` scene breaks the bound by a clear margin, a `permit` scene keeps it by one.

Acquisition standard: profile `carla_scene_graph`. Every `headingSince` and `durationWithin` step bound in a rule is exactly `.param "p.heading_since_step_carla_scene_graph"`, the operator's reviewed parameter: name it as it is, never propose it or a value for it. It is the longest interval integrated as one sample, not evidence that no observation is missing.

(no node accepted yet in this library; the skeletons below are the pattern, the Core surface the vocabulary)

```lean
-- library/TrafficSpec/Rules/LVMC_11/LVMC_11_60_080.lean (as written by the harness)
/-
  LVMC_11_60_080 — LVMC-11-60-080

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    u1 (exception): Except for authorized emergency vehicles
    u2 (obligation): it is unlawful to stop, stand or park
    u3 (subject): a vehicle of any description
    u4 (condition): for any purpose or period of time
    u5 (condition): at any area designated as a taxistand
    u6 (reference): in accordance with the provisions of Section 11.60.050 et seq. [DEF-LVMC-11-60-050]
    u7 (exception): provided, however, that any such other vehicle may temporarily stop thereat
    u8 (condition): subject to the provisions of this Code
    u9 (exception): only for the purpose of and while actually and
    u10 (standard): expeditiously
    u11 (exception): engaged in unloading passengers
    u12 (standard): when such stopping does not interfere
    u13 (condition): with any cab lawfully entitled to occupy such stand
    u14 (condition): waiting to enter or about to enter upon such stand

  Elements (span → atoms, derived):
    u1: atoms ['ru.aggregate=DEF-NRS-484A-020::authorized_emergency_vehicle'], derived []
    u2: atoms ['rel.surface_gap', 'dev.governs', 'dev.human_direction', 'dev.stop_sign', 'dev.traffic_signal', 'dev.railway_signal_or_gate', 'st.travel_region', 'rel.occupies'], derived ['drv.motion.at_rest', 'drv.interaction.in_path_ahead']
    u3: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    u5: atoms ['rel.occupies', 'st.curb_zone'], derived [], borrowing ['u6']
    u7: atoms [], derived ['drv.motion.at_rest']
    u9: atoms ['sig.door_open'], derived []
    u11: atoms ['sig.door_open'], derived []
    u13: atoms ['ru.taxicab', 'rel.occupies', 'st.curb_zone'], derived []
    u14: atoms ['rel.occupies', 'st.curb_zone'], derived ['drv.interaction.in_path_ahead']

  Borrowed words (span → source: the words; no rule is composed, the elements naming the span carry them):
    u6: DEF-LVMC-11-60-050: at stands designated therefor, as herein provided, and marked by appropriate signs and curb painting by the Traffic Engineer

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.LVMC_11_60_080

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pDoorOpenPassengerTime : Term := .param "p.door_open_passenger_time"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pQueueStandstillGap : Term := .param "p.queue_standstill_gap"
def pTaxistandApproachReach : Term := .param "p.taxistand_approach_reach"

def zeroMetres : Term := .lit Q.zero .metre

-- TODO(code): class formulas, applicability and obligation — from the node's elements,
-- operationalizations and compositions, using only the claimed names. `.tt` is the placeholder.

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .tt  -- TODO

/-- Applicability: u1 (exception, lifts_duty: negated): Except for authorized emergency vehicles; u4 (condition): for any purpose or period of time; u5 (condition): at any area designated as a taxistand; u8 (condition): subject to the provisions of this Code; u13 (condition): with any cab lawfully entitled to occupy such stand; u14 (condition): waiting to enter or about to enter upon such stand -/
def applicability : Formula := .tt  -- TODO

/-- Obligation: u2 (obligation): it is unlawful to stop, stand or park; u7 (exception, meets_duty: beside the duty): provided, however, that any such other vehicle may temporarily stop thereat; u9 (exception, meets_duty: beside the duty): only for the purpose of and while actually and; u10 (standard): expeditiously; u11 (exception, meets_duty: beside the duty): engaged in unloading passengers; u12 (standard): when such stopping does not interfere -/
def obligation : Formula := .tt  -- TODO

def rule : Rule :=
  { id := "LVMC_11_60_080"
    laws := ["LVMC-11-60-080"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations :=
      [ { standard := "expeditiously (and temporarily) engaged in unloading"
          concepts := ["drv.motion.at_rest", "kin.time", "sig.door_open"]
          params := ["p.door_open_passenger_time"]
          convention := "The unloading is expeditious where the time (kin.time) since the vehicle's halt on the taxistand last began (drv.motion.at_rest with its footprint on the stand) is at most the time a passenger needs to alight through a door with belongings; a longer halt is no longer expeditious unloading."
          surrogate := false }
      , { standard := "does not interfere with a cab waiting or about to enter"
          concepts := ["drv.interaction.in_path_ahead", "rel.surface_gap", "ru.taxicab"]
          params := ["p.taxistand_approach_reach"]
          convention := "The halt interferes where some taxicab outside the stand has the halted vehicle in its path ahead and the gap between their bodies is at most the reach of a short queue of cabs at a curbside stand; no such cab, no interference."
          surrogate := false } ]
    residues := ["'for any purpose or period of time' widens the prohibition to every halt whatever its purpose or length; it imposes no condition, so the duty is the same whether or not the words hold.", "'subject to the provisions of this Code' leaves the other provisions in force over the permitted stop; whether the stop complies with them is judged by those provisions, and this provision's verdict on the stop is the same either way."]  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.LVMC_11_60_080

```

```lean
-- library/TrafficSpecWitness/LVMC_11/LVMC_11_60_080.lean (as written by the harness)
/-
  Witnesses for LVMC_11_60_080.

  TODO(code): describe the geometry once built — the carriageway, the bodies, the instants; every
  figure here is the witness's own and appears nowhere in the rule.
-/
import TrafficSpec.Rules.LVMC_11.LVMC_11_60_080
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.LVMC_11_60_080

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

/-- `forbid` (violated): A passenger car, no taxicab and no emergency vehicle, is at rest with its doors closed and its footprint on a taxicab_stand curb zone; nothing lies in its path ahead and no device or officer governs its lane. -/
def forbidTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ ]  -- TODO users: Build.user <track> [<classes>] (x, y) <heading> <speed> (halfLen, halfWid, halfHt)
      [ ]  -- TODO structures: Build.rect / Build.lane / Build.point …
      [ ]  -- devices

/-- `permit` (compliant): The same car halts on the taxicab stand with its curb-side door open while a passenger alights, for twenty seconds, no taxicab near; it then drives away. -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ ]  -- TODO users: Build.user <track> [<classes>] (x, y) <heading> <speed> (halfLen, halfWid, halfHt)
      [ ]  -- TODO structures: Build.rect / Build.lane / Build.point …
      [ ]  -- devices

/-- `idle` (not_applicable): The car is at rest on a lane far from any taxicab stand. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ ]  -- TODO users: Build.user <track> [<classes>] (x, y) <heading> <speed> (halfLen, halfWid, halfHt)
      [ ]  -- TODO structures: Build.rect / Build.lane / Build.point …
      [ ]  -- devices

/-- `blind` (unknown): The car's footprint is on the taxicab stand with its doors closed, but its speed is not observed. -/
def blindTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ ]  -- TODO users: Build.user <track> [<classes>] (x, y) <heading> <speed> (halfLen, halfWid, halfHt)
      [ ]  -- TODO structures: Build.rect / Build.lane / Build.point …
      [ ]  -- devices

/-- `branch_1` (violated): The car halts on the stand with its door open for twenty seconds while a taxicab, outside the stand, waits at rest directly behind it five metres back. -/
def branch_1Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ ]  -- TODO users: Build.user <track> [<classes>] (x, y) <heading> <speed> (halfLen, halfWid, halfHt)
      [ ]  -- TODO structures: Build.rect / Build.lane / Build.point …
      [ ]  -- devices

/-- `branch_2` (violated): The car halts on the stand with its door open for three minutes, no taxicab near. -/
def branch_2Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ ]  -- TODO users: Build.user <track> [<classes>] (x, y) <heading> <speed> (halfLen, halfWid, halfHt)
      [ ]  -- TODO structures: Build.rect / Build.lane / Build.point …
      [ ]  -- devices

/-- `branch_3` (compliant): The car is at rest on the stand because a vehicle at rest lies directly in its path ahead two metres away. -/
def branch_3Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ ]  -- TODO users: Build.user <track> [<classes>] (x, y) <heading> <speed> (halfLen, halfWid, halfHt)
      [ ]  -- TODO structures: Build.rect / Build.lane / Build.point …
      [ ]  -- devices

/-- `branch_4` (not_applicable): An authorized emergency vehicle is at rest on the taxicab stand with its doors closed. -/
def branch_4Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ ]  -- TODO users: Build.user <track> [<classes>] (x, y) <heading> <speed> (halfLen, halfWid, halfHt)
      [ ]  -- TODO structures: Build.rect / Build.lane / Build.point …
      [ ]  -- devices

/-- `branch_5` (not_applicable): A taxicab stands on the taxicab stand with its doors closed. -/
def branch_5Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ ]  -- TODO users: Build.user <track> [<classes>] (x, y) <heading> <speed> (halfLen, halfWid, halfHt)
      [ ]  -- TODO structures: Build.rect / Build.lane / Build.point …
      [ ]  -- devices

/-- `purpose_standing_or_parking_halt` (violated): A passenger car with its footprint on a taxicab stand, at rest with its doors closed, nothing ahead and no device governing it. -/
def purpose_standing_or_parking_haltTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ ]  -- TODO users: Build.user <track> [<classes>] (x, y) <heading> <speed> (halfLen, halfWid, halfHt)
      [ ]  -- TODO structures: Build.rect / Build.lane / Build.point …
      [ ]  -- devices

/-- `purpose_standing_or_parking_move` (compliant): The same car on the same taxicab stand, moving through it at 2 m/s with its doors closed. -/
def purpose_standing_or_parking_moveTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ ]  -- TODO users: Build.user <track> [<classes>] (x, y) <heading> <speed> (halfLen, halfWid, halfHt)
      [ ]  -- TODO structures: Build.rect / Build.lane / Build.point …
      [ ]  -- devices

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "LVMC_11_60_080"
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
  , witness "branch_1" branch_1Trace .violated
  , witness "branch_2" branch_2Trace .violated
  , witness "branch_3" branch_3Trace .compliant
  , witness "branch_4" branch_4Trace .notApplicable
  , witness "branch_5" branch_5Trace .notApplicable
  , witness "purpose_standing_or_parking_halt" purpose_standing_or_parking_haltTrace .violated
  , witness "purpose_standing_or_parking_move" purpose_standing_or_parking_moveTrace .compliant ]

end TrafficSpecWitness.LVMC_11_60_080

```

Run exactly this command, nothing more and nothing else:

```
python -m harness gate --run_id full221-1206-2226 --node_id LVMC_11_60_080
```

It prints the verdict and its details. The verdicts on your files: SCOPE_VIOLATION, BUILD_FAIL, UNSOUND, CHECK_FAIL, UNANCHORED_VARIABLE, DECLARATION_MISMATCH, SCOPE_NARROWED, UNEXPRESSED, UNCLAIMED_ATOM, UNUSED_CLAIM, BARE_LITERAL, WITNESS_FAIL, VACUOUS, PARAM_MISMATCH, GATE_TIMEOUT, OK. `INFRA` is not one: the toolchain or the run did not let the gate judge your files. Budget: 6 runs; the harness re-runs the gate itself after you stop, on the files as they are then.


## Access

- You **edit** `/scratch/fsw/portfolios/av/projects/av_alpamayo_reasoning/users/wcong/WorldModelSpec/.worktrees/full221-v4/WorldModelSpec/pipeline/traffic-spec-agent/library/TrafficSpec/Rules/LVMC_11/LVMC_11_60_080.lean` and `/scratch/fsw/portfolios/av/projects/av_alpamayo_reasoning/users/wcong/WorldModelSpec/.worktrees/full221-v4/WorldModelSpec/pipeline/traffic-spec-agent/library/TrafficSpecWitness/LVMC_11/LVMC_11_60_080.lean` with the Edit and Write tools, and write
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

1. **Two files.** Edit `/scratch/fsw/portfolios/av/projects/av_alpamayo_reasoning/users/wcong/WorldModelSpec/.worktrees/full221-v4/WorldModelSpec/pipeline/traffic-spec-agent/library/TrafficSpec/Rules/LVMC_11/LVMC_11_60_080.lean` and `/scratch/fsw/portfolios/av/projects/av_alpamayo_reasoning/users/wcong/WorldModelSpec/.worktrees/full221-v4/WorldModelSpec/pipeline/traffic-spec-agent/library/TrafficSpecWitness/LVMC_11/LVMC_11_60_080.lean` only; their paths and the namespace
   `TrafficSpec.Rules.LVMC_11_60_080` are derived from the node id and are not yours to choose. Declare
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

Working directory: `/scratch/fsw/portfolios/av/projects/av_alpamayo_reasoning/users/wcong/WorldModelSpec/.worktrees/full221-v4/WorldModelSpec/pipeline/traffic-spec-agent/results/full221-1206-2226/iter-001/code/LVMC_11_60_080`. Write `task_result.md` there.
