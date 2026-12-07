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
 "node_id": "NRS_484B_283_1d4_o2",
 "law_refs": [
  "NRS-484B-283-1d4"
 ],
 "subject": {
  "binder": "s",
  "class_elements": [
   "ru.aggregate=DEF-NRS-484A-165::pedestrian"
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
   "text": "(d)",
   "role": "boilerplate"
  },
  {
   "id": "s4",
   "text": "Whenever signals exhibiting the words “Walk,” “Don’t Walk,” “Wait” or similar symbols are in place,",
   "role": "condition"
  },
  {
   "id": "s5",
   "text": "such signals indicate as follows:",
   "role": "boilerplate"
  },
  {
   "id": "s6",
   "text": "(4)",
   "role": "boilerplate"
  },
  {
   "id": "s7",
   "text": "While the “Don’t Walk” or “Wait” indication or an upraised hand symbol is illuminated and steady",
   "role": "condition"
  },
  {
   "id": "s8",
   "text": "a pedestrian",
   "role": "sibling"
  },
  {
   "id": "s9",
   "text": "may not proceed to cross the highway,",
   "role": "sibling"
  },
  {
   "id": "s10",
   "text": "but a pedestrian who entered the highway lawfully pursuant to",
   "role": "subject"
  },
  {
   "id": "s11",
   "text": "subparagraph (1) or (2) [NRS-484B-283-1d1, NRS-484B-283-1d2]",
   "role": "reference"
  },
  {
   "id": "s12",
   "text": "may continue to cross the highway",
   "role": "condition"
  },
  {
   "id": "s13",
   "text": "but must proceed to a curb, sidewalk, safety zone if one is provided or other place of safety",
   "role": "obligation"
  },
  {
   "id": "s14",
   "text": "as soon as possible.",
   "role": "standard"
  }
 ],
 "elements": [
  {
   "span": "s4",
   "atoms": [
    "dev.pedestrian_signal",
    "dev.governs_crossing",
    "st.crosswalk"
   ],
   "derived": [],
   "justification": "Signals exhibiting 'Walk', 'Don't Walk', 'Wait' or similar symbols are dev.pedestrian_signal 'a pedestrian head'; 'in place' at a crossing is dev.governs_crossing 'the crosswalks (st.crosswalk) whose pedestrian crossing a signal head directs', the source's record, not nearness."
  },
  {
   "span": "s7",
   "atoms": [
    "dev.pedestrian_signal"
   ],
   "derived": [],
   "justification": "'Don't Walk or Wait indication or an upraised hand symbol is illuminated and steady' is the dev.pedestrian_signal state dont_walk_steady, read at the judged observation ('While')."
  },
  {
   "span": "s10",
   "atoms": [
    "ru.aggregate=DEF-NRS-484A-165::pedestrian",
    "rel.occupies",
    "st.crosswalk",
    "dev.pedestrian_signal",
    "dev.governs_crossing"
   ],
   "derived": [
    "drv.position.enters_region"
   ],
   "source_spans": [
    "s11"
   ],
   "justification": "'pedestrian' is admitted DEF-NRS-484A-165::pedestrian. 'entered the highway lawfully pursuant to subparagraph (1) or (2)' borrows from NRS-484B-283-1d1 'While the “Walk” indication or walking person symbol is illuminated, pedestrians facing the signal may proceed across the highway in the direction of the signal' and from NRS-484B-283-1d2 'While the “Don’t Walk” or “Wait” indication or an upraised hand symbol is illuminated, is flashing and is accompanied by a countdown timer, a pedestrian may proceed across the highway in the direction of the signal': s's latest entry onto the crosswalk c the head h directs (drv.position.enters_region; rel.occupies; st.crosswalk; dev.governs_crossing 'whose pedestrian crossing a signal head directs') occurred at an observation at which h showed walk, or dont_walk_flashing with its countdown attribute (dev.pedestrian_signal). An entry before the recording is not counted."
  },
  {
   "span": "s12",
   "atoms": [
    "rel.occupies",
    "st.crosswalk"
   ],
   "derived": [],
   "justification": "'may continue to cross the highway': s's footprint still overlaps c (rel.occupies 'a road user's footprint overlaps a lane / region') at the observation; the permission forbids nothing and names the pedestrians the duty binds."
  },
  {
   "span": "s13",
   "atoms": [
    "rel.occupies",
    "st.roadway",
    "st.safety_zone"
   ],
   "derived": [],
   "justification": "'proceed to a curb, sidewalk, safety zone if one is provided or other place of safety': the place of safety is reached once s's footprint overlaps no st.roadway 'the part of a highway improved for vehicular traffic, excluding shoulder', or overlaps a st.safety_zone 'an area within the highway marked off for pedestrians only' (rel.occupies); the duty runs while s overlaps a roadway and no safety zone."
  }
 ],
 "operationalizations": [
  {
   "span": "s14",
   "standard": "as soon as possible",
   "atoms": [
    "kin.speed"
   ],
   "derived": [
    "drv.motion.at_rest"
   ],
   "concepts": [
    "drv.motion.at_rest"
   ],
   "reading": "'as soon as possible' is a standard: a pedestrian still on the roadway under the steady indication keeps going and does not stand still there longer than a hesitation of a step or two. While s's footprint overlaps c and a roadway and no safety zone under dont_walk_steady, s has not been at rest (drv.motion.at_rest 'speed within p.halt_speed_tolerance of zero', kin.speed) at every observation of the last p.pedestrian_crossing_pause_time (holdsFor).",
   "params": [
    "p.halt_speed_tolerance",
    "p.pedestrian_crossing_pause_time"
   ]
  }
 ],
 "assumptions": [],
 "intentions": [],
 "facts": [],
 "compositions": [
  {
   "span": "s11",
   "as": "definition",
   "source": "NRS-484B-283-1d1",
   "quote": "While the “Walk” indication or walking person symbol is illuminated, pedestrians facing the signal may proceed across the highway in the direction of the signal",
   "why": "Borrows only the qualifier of a lawful entry under walk: the head directing the crosswalk showed walk when the pedestrian stepped onto it. Subparagraph (1)'s own rule, the drivers' duty to give such pedestrians the right-of-way, binds drivers, not this pedestrian, and need not apply or be complied with for this duty to bind."
  },
  {
   "span": "s11",
   "as": "definition",
   "source": "NRS-484B-283-1d2",
   "quote": "While the “Don’t Walk” or “Wait” indication or an upraised hand symbol is illuminated, is flashing and is accompanied by a countdown timer, a pedestrian may proceed across the highway in the direction of the signal",
   "why": "Borrows only the qualifier of a lawful entry under the countdown: the head directing the crosswalk showed flashing don't walk with its countdown when the pedestrian stepped onto it. Subparagraph (2)'s own rule, completing the crossing before the countdown reaches zero, is a separate duty judged by its own node; whether it was complied with does not decide whether this pedestrian entered lawfully, so it need not hold here."
  }
 ],
 "no_effect": [
  {
   "span": "s2",
   "rule": "NRS_484B_287_1a",
   "map": {
    "s": "s"
   },
   "reason": "cumulative",
   "why": "NRS_484B_287_1a binds this pedestrian, when it crosses outside every crosswalk, to yield to vehicles; it adds that duty and relieves the pedestrian nowhere of what this node requires."
  },
  {
   "span": "s2",
   "rule": "NRS_484B_287_1b",
   "map": {
    "s": "s"
   },
   "reason": "cumulative",
   "why": "NRS_484B_287_1b binds this pedestrian, where a pedestrian tunnel or overpass has been provided, to yield to vehicles; it relieves the pedestrian nowhere of what this node requires."
  },
  {
   "span": "s2",
   "rule": "NRS_484B_287_1c",
   "map": {
    "s": "s"
   },
   "reason": "cumulative",
   "why": "NRS_484B_287_1c confines this pedestrian's crossing between adjacent signalled intersections to a marked crosswalk; it relieves the pedestrian nowhere of what this node requires."
  },
  {
   "span": "s2",
   "rule": "NRS_484B_287_1d",
   "map": {
    "s": "s"
   },
   "reason": "cumulative",
   "why": "NRS_484B_287_1d forbids this pedestrian an unauthorized diagonal crossing; it relieves the pedestrian nowhere of what this node requires."
  },
  {
   "span": "s2",
   "rule": "NRS_484B_287_1e",
   "map": {
    "s": "s"
   },
   "reason": "cumulative",
   "why": "NRS_484B_287_1e binds this pedestrian's authorized diagonal crossing to the devices; it relieves the pedestrian nowhere of what this node requires."
  },
  {
   "span": "s2",
   "rule": "NRS_484B_290_o1",
   "map": {
    "p": "s"
   },
   "reason": "cumulative",
   "why": "NRS_484B_290_o1 binds the driver who approaches this pedestrian, when blind, to yield; a duty of the driver relieves the pedestrian of nothing this node requires."
  },
  {
   "span": "s2",
   "rule": "NRS_484B_290_o2",
   "map": {
    "p": "s"
   },
   "reason": "cumulative",
   "why": "NRS_484B_290_o2 binds the driver who comes upon this pedestrian, when blind, to come to a full stop; it relieves the pedestrian of nothing this node requires."
  },
  {
   "span": "s2",
   "rule": "NRS_484B_290_o3",
   "map": {
    "p": "s"
   },
   "reason": "cumulative",
   "why": "NRS_484B_290_o3 binds the driver to take precautions before proceeding past this pedestrian, when blind; it relieves the pedestrian of nothing this node requires."
  },
  {
   "span": "s2",
   "rule": "NRS_484B_350_1a",
   "map": {},
   "reason": "cumulative",
   "why": "NRS_484B_350_1a binds drivers to stop at a school crossing guard's direction; it relieves the pedestrian of nothing this node requires."
  },
  {
   "span": "s2",
   "rule": "NRS_484B_350_1b",
   "map": {},
   "reason": "cumulative",
   "why": "NRS_484B_350_1b binds drivers not to proceed until the highway is clear of all persons; it relieves the pedestrian of nothing this node requires."
  }
 ],
 "rule_sets": [],
 "cases": [],
 "purposes": [
  {
   "purpose": "device_instruction",
   "span": "s4",
   "why": "The paragraph states what a pedestrian signal head directing a crosswalk indicates to pedestrians: 'such signals indicate as follows'."
  }
 ],
 "residues": [],
 "exception_kinds": [],
 "binders": [
  {
   "name": "s",
   "class_elements": [
    "ru.aggregate=DEF-NRS-484A-165::pedestrian"
   ]
  }
 ],
 "applicability": "s is a pedestrian; a pedestrian signal head h directs crossing on crosswalk c (dev.governs_crossing(h, c)) and shows dont_walk_steady at the observation; s's footprint overlaps c and some roadway and no safety zone (rel.occupies, st.crosswalk, st.roadway, st.safety_zone); and s's latest entry onto c (drv.position.enters_region(s, c)) occurred at an observation at which h showed walk, or dont_walk_flashing with its countdown attribute. Entries before the recording are not counted.",
 "obligation": "s is proceeding to a place of safety as soon as possible: it has not been at rest (drv.motion.at_rest) at every observation of the last p.pedestrian_crossing_pause_time ending here (holdsFor). Violated where s has stood still on the roadway throughout that time.",
 "params": [
  "p.halt_speed_tolerance",
  "p.pedestrian_crossing_pause_time"
 ],
 "narrowings": [
  {
   "span": "s14",
   "why": "'as soon as possible' is read as not standing still on the roadway under the steady indication for longer than p.pedestrian_crossing_pause_time; the direction of travel and walking speed are not read, so a pedestrian who keeps moving, even back toward the near curb, complies.",
   "kind": "reading"
  }
 ],
 "scenarios": [
  {
   "name": "forbid",
   "expected": "violated",
   "narrative": "Head h directs crosswalk c; s steps onto c under walk; h turns steady while s is mid-roadway; s then stands still on the roadway, outside any safety zone, for 4 s."
  },
  {
   "name": "permit",
   "expected": "compliant",
   "narrative": "As forbid, but after h turns steady s keeps walking without stopping and reaches the far sidewalk."
  },
  {
   "name": "idle",
   "expected": "not_applicable",
   "narrative": "s steps onto c while h already shows steady don't walk and stands still on the roadway for 4 s."
  },
  {
   "name": "blind",
   "expected": "unknown",
   "narrative": "As forbid, but s's speed is not recorded.",
   "masked": [
    "kin.speed"
   ]
  },
  {
   "name": "branch_1",
   "expected": "violated",
   "narrative": "s steps onto c while h flashes with its countdown; h turns steady while s is mid-roadway; s then stands still on the roadway, outside any safety zone, for 4 s."
  },
  {
   "name": "branch_2",
   "expected": "compliant",
   "narrative": "s steps onto c under walk; h turns steady while s is mid-roadway; s walks into a safety zone in the median and stands there for 10 s."
  },
  {
   "name": "branch_3",
   "expected": "compliant",
   "narrative": "s steps onto c under walk; after h turns steady s halts on the roadway for 1 s to let a turning vehicle by, then walks on to the far sidewalk."
  },
  {
   "name": "purpose_device_instruction_on",
   "expected": "violated",
   "narrative": "The forbid trace: h directs c, s entered under walk and stands still on the roadway for 4 s after h turns steady."
  },
  {
   "name": "purpose_device_instruction_off",
   "expected": "not_applicable",
   "narrative": "The same scene and motion without the pedestrian signal head h."
  },
  {
   "name": "no_effect_1_complied",
   "expected": "compliant",
   "narrative": "Earlier s crosses mid-block outside every crosswalk and halts while a vehicle passes; later s steps onto c under walk and, when h turns steady mid-roadway, walks on to the far sidewalk."
  },
  {
   "name": "no_effect_1_broken",
   "expected": "compliant",
   "narrative": "As complied, but earlier s walks on in front of an approaching vehicle, which brakes hard."
  },
  {
   "name": "no_effect_2_complied",
   "expected": "compliant",
   "narrative": "Earlier s crosses at the point of an overpass and halts while a vehicle passes; later s steps onto c under walk and, when h turns steady mid-roadway, walks on to the far sidewalk."
  },
  {
   "name": "no_effect_2_broken",
   "expected": "compliant",
   "narrative": "As complied, but at the overpass point s walks on in front of the approaching vehicle."
  },
  {
   "name": "no_effect_3_complied",
   "expected": "compliant",
   "narrative": "Between two adjacent signalled intersections s steps onto the marked crosswalk c under walk and, when h turns steady mid-roadway, walks on to the far sidewalk."
  },
  {
   "name": "no_effect_3_broken",
   "expected": "compliant",
   "narrative": "Earlier s crosses between those intersections outside the marked crosswalk; later s steps onto c under walk and, when h turns steady mid-roadway, walks on to the far sidewalk."
  },
  {
   "name": "no_effect_4_complied",
   "expected": "compliant",
   "narrative": "Earlier s crosses the intersection along its crosswalks; later s steps onto c under walk and, when h turns steady mid-roadway, walks on to the far sidewalk."
  },
  {
   "name": "no_effect_4_broken",
   "expected": "compliant",
   "narrative": "Earlier, under walk, s crosses the intersection diagonally with no device authorizing it; later s steps onto c under walk and, when h turns steady mid-roadway, walks on to the far sidewalk."
  },
  {
   "name": "no_effect_5_complied",
   "expected": "compliant",
   "narrative": "At a scramble intersection s crosses diagonally within the diagonal crossing under walk; later s steps onto c under walk and, when h turns steady mid-roadway, walks on to the far sidewalk."
  },
  {
   "name": "no_effect_5_broken",
   "expected": "compliant",
   "narrative": "Earlier s walks a diagonal path outside the diagonal crossing the devices mark; later s steps onto c under walk and, when h turns steady mid-roadway, walks on to the far sidewalk."
  },
  {
   "name": "no_effect_6_complied",
   "expected": "compliant",
   "narrative": "s, carrying a white cane, steps onto c under walk; a vehicle approaching it yields; when h turns steady mid-roadway s walks on to the far sidewalk."
  },
  {
   "name": "no_effect_6_broken",
   "expected": "compliant",
   "narrative": "As complied, but the approaching vehicle drives on toward s without slowing."
  },
  {
   "name": "no_effect_7_complied",
   "expected": "compliant",
   "narrative": "s, carrying a white cane, steps onto c under walk; a vehicle coming upon it in its path halts; when h turns steady mid-roadway s walks on to the far sidewalk."
  },
  {
   "name": "no_effect_7_broken",
   "expected": "compliant",
   "narrative": "As complied, but the vehicle does not halt."
  },
  {
   "name": "no_effect_8_complied",
   "expected": "compliant",
   "narrative": "s, carrying a white cane, steps onto c under walk; a vehicle halted for it waits until s is clear; when h turns steady mid-roadway s walks on to the far sidewalk."
  },
  {
   "name": "no_effect_8_broken",
   "expected": "compliant",
   "narrative": "As complied, but the halted vehicle proceeds while s is still in front of it."
  },
  {
   "name": "no_effect_9_complied",
   "expected": "compliant",
   "narrative": "A school crossing guard directs stop and the vehicle on the lane it governs halts; s steps onto c under walk and, when h turns steady mid-roadway, walks on to the far sidewalk."
  },
  {
   "name": "no_effect_9_broken",
   "expected": "compliant",
   "narrative": "As complied, but the vehicle drives on against the guard's stop."
  },
  {
   "name": "no_effect_10_complied",
   "expected": "compliant",
   "narrative": "After a guard's stop a vehicle stays at rest while persons are on the highway; s steps onto c under walk and, when h turns steady mid-roadway, walks on to the far sidewalk."
  },
  {
   "name": "no_effect_10_broken",
   "expected": "compliant",
   "narrative": "As complied, but the vehicle proceeds while a person is still on the highway."
  }
 ],
 "literals": [],
 "param_proposals": [
  {
   "name": "p.halt_speed_tolerance",
   "value": 0.1,
   "unit": "m/s",
   "convention": "standstill detection: the largest sampled speed of a standing vehicle, the noise floor of the speed measurement",
   "source": "speed-measurement noise floor of vehicle and pedestrian tracking"
  },
  {
   "name": "p.pedestrian_crossing_pause_time",
   "value": 2.0,
   "unit": "s",
   "convention": "longest halt of a pedestrian on the roadway within a crossing still counted as proceeding without delay: a hesitation of a step or two, as to let a turning vehicle by",
   "source": "pedestrian crossing behaviour observations"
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
  },
  "drv.position.enters_region": {
   "kind": "formula",
   "args": [
    [
     "s",
     "track",
     []
    ],
    [
     "r",
     "region",
     []
    ]
   ],
   "params": [],
   "act": null
  }
 }
}

### Definition sources (posted text the harness took from the corpus, whole, with the definitions that apply to it: a `definition` reference of the record borrows words from it; its own duties are not judged here)

#### `NRS-484B-283-1d1` — Right-of-way in crosswalk (1)(d)(1)
_NRS 484B.283(1)(d)(1)_

1. Except as otherwise provided in NRS 484B.287 [NRS-484B-287-1a, NRS-484B-287-1b, NRS-484B-287-1c, NRS-484B-287-1d, NRS-484B-287-1e], 484B.290 [NRS-484B-290] and 484B.350 [NRS-484B-350-1a, NRS-484B-350-1b]: (d) Whenever signals exhibiting the words “Walk,” “Don’t Walk,” “Wait” or similar symbols are in place, such signals indicate as follows: (1) While the “Walk” indication or walking person symbol is illuminated, pedestrians facing the signal may proceed across the highway in the direction of the signal and must be given the right-of-way by the drivers of all vehicles.

Posted definitions that apply to its words:

- `DEF-NRS-484A-165` — “Pedestrian” means a person afoot, a person in a manual or motorized wheelchair, or a person on an electric personal assistive mobility device as defined in NRS 482.029 [DEF-NRS-482-029].
- `DEF-NRS-482-029` — “Electric personal assistive mobility device” means a self-balancing, two nontandem wheeled device, designed to transport only one person, with an electric propulsion system that limits the maximum speed of the device to 15 miles per hour or less.
- `DEF-NRS-484A-095` — “Highway” means the entire width between the boundary lines of every way dedicated to a public authority when any part of the way is open to the use of the public for purposes of vehicular traffic, whether or not the public authority is maintaining the way.
- `DEF-NRS-484A-195` — “Public authority” means the Department of Transportation or the local authority having jurisdiction to enact laws or ordinances or adopt regulations relating to traffic over a highway.
- `DEF-NRS-484A-115` — “Local authority” means the governing board of a county, city or other political subdivision having authority to enact laws or ordinances or promulgate regulations relating to traffic over a highway.
- `DEF-NRS-484A-045` — “City” means any incorporated city, whether incorporated under general or special law.
- `DEF-NRS-484A-285` — “Traffic” means pedestrians, ridden or herded animals, vehicles and other conveyances either singly or together using any highway for purposes of travel.
- `DEF-NRS-484A-320` — “Vehicle” means every device in, upon or by which any person or property is or may be transported or drawn upon a highway, except: 1. Devices moved by human power or used exclusively upon stationary rails; 2. Electric bicycles; 3. Electric personal assistive mobility devices as defined in NRS 482.029 [DEF-NRS-482-029]; and 4. An electric scooter.
- `DEF-NRS-484A-081` — “Electric bicycle” has the meaning ascribed to it in NRS 484B.017 [DEF-NRS-484B-017].
- `DEF-NRS-484B-017` — “Electric bicycle” means a device upon which a person may ride, having two or three wheels, or every such device generally recognized as a bicycle that has fully operable pedals, a seat or saddle for the rider, an electric motor which produces not more than 750 watts and meets the requirements of one of the following three classes: 1. “Class 1 electric bicycle” means an electric bicycle equipped with a motor that provides assistance only when the rider is pedaling and ceases to provide assistance when the bicycle reaches the speed of 20 miles per hour. 2. “Class 2 electric bicycle” means an electric bicycle equipped with a motor that may be used exclusively to propel the bicycle and is not capable of providing assistance when the bicycle reaches the speed of 20 miles per hour. 3. “Class 3 electric bicycle” means an electric bicycle equipped with a motor that provides assistance only when the rider is pedaling and ceases to provide assistance when the bicycle reaches the speed of 28 miles per hour. The term does not include a moped or an electric scooter.
- `DEF-NRS-484A-025` — “Bicycle” means a device propelled by human power upon which a person may ride, having two tandem wheels either of which is over 14 inches in diameter, or every such device generally recognized as a bicycle though equipped with two front or two rear wheels except a moped.
- `DEF-NRS-484A-125` — “Moped” means a motor-driven scooter, motor-driven cycle or similar vehicle that is propelled by a small engine which produces not more than 2 gross brake horsepower, has a displacement of not more than 50 cubic centimeters or produces not more than 1500 watts final output, and: 1. Is designed to travel on not more than three wheels in contact with the ground but is not a tractor; and 2. Is capable of a maximum speed of not more than 30 miles per hour on a flat surface with not more than 1 percent grade in any direction when the motor is engaged. The term does not include an electric bicycle or an electric scooter.
- `DEF-NRS-484A-082` — “Electric scooter” means a vehicle with handlebars and an electric motor that is designed to be ridden on in an upright or seated position and propelled by its electric motor or by propulsion provided by the rider. Such a vehicle: 1. Must not weigh more than 100 pounds without a rider; and 2. Must have a maximum speed of not more than 20 miles per hour when powered solely by its electric motor.
- `DEF-NRS-484B-018` — “Electric scooter” means a vehicle with handlebars and an electric motor that is designed to be ridden on in an upright or seated position and propelled by its electric motor or by propulsion provided by the rider. Such a vehicle: 1. Must not weigh more than 100 pounds without a rider; and 2. Must have a maximum speed of not more than 20 miles per hour when powered solely by its electric motor.
- `DEF-NRS-484A-210` — “Right-of-way” means the right of one vehicle or pedestrian to proceed in a lawful manner in preference to another vehicle or pedestrian approaching under such circumstances of direction, speed and proximity as to give rise to the danger of a crash unless one grants precedence to the other.
- `DEF-NRS-484A-080` — 1. Except as otherwise provided in subsection 2, “driver” means every person who drives or is in actual physical control of a vehicle. 2. If a vehicle is an autonomous vehicle, as defined in NRS 482A.030 [DEF-NRS-482A-030], and the automated driving system, as defined in NRS 482A.025 [DEF-NRS-482A-025], of the autonomous vehicle is engaged, “driver” means a person who causes the automated driving system of the autonomous vehicle to engage. 3. If a vehicle is a fully autonomous vehicle, as defined in NRS 482A.036 [DEF-NRS-482A-036], and the automated driving system, as defined in NRS 482A.025 [DEF-NRS-482A-025], of the fully autonomous vehicle is engaged, “driver” does not include a natural person who causes the automated driving system of the fully autonomous vehicle to engage unless the natural person is the owner of the fully autonomous vehicle.
- `DEF-NRS-482A-030` — “Autonomous vehicle” means a motor vehicle that is equipped with an automated driving system which is designed to function at a level of driving automation of level 3, 4 or 5 pursuant to SAE J3016. The term includes a fully autonomous vehicle.
- `DEF-NRS-484A-130` — “Motor vehicle” means every vehicle which is self-propelled but not operated upon rails. The term does not include an electric bicycle or an electric scooter.
- `DEF-NRS-482A-025` — “Automated driving system” has the meaning ascribed to it in SAE J3016.
- `DEF-NRS-482A-036` — “Fully autonomous vehicle” means a vehicle equipped with an automated driving system which is designed to function at a level of driving automation of level 4 or 5 pursuant to SAE J3016.
- `DEF-NRS-484A-150` — “Owner” means a person who holds the legal title to a vehicle. The term includes a conditional vendee or lessee, in the event a vehicle is the subject of an agreement for the conditional sale or lease thereof, with or without the right of purchase upon performance of the conditions stated in the agreement and with an immediate right of possession vested in the conditional vendee or lessee. The term also includes a mortgagor, in the event of a mortgage of the vehicle, when the mortgagor of a vehicle is entitled to possession.

#### `NRS-484B-283-1d2` — Right-of-way in crosswalk (1)(d)(2)
_NRS 484B.283(1)(d)(2)_

1. Except as otherwise provided in NRS 484B.287 [NRS-484B-287-1a, NRS-484B-287-1b, NRS-484B-287-1c, NRS-484B-287-1d, NRS-484B-287-1e], 484B.290 [NRS-484B-290] and 484B.350 [NRS-484B-350-1a, NRS-484B-350-1b]: (d) Whenever signals exhibiting the words “Walk,” “Don’t Walk,” “Wait” or similar symbols are in place, such signals indicate as follows: (2) While the “Don’t Walk” or “Wait” indication or an upraised hand symbol is illuminated, is flashing and is accompanied by a countdown timer, a pedestrian may proceed across the highway in the direction of the signal, but must complete the crossing before the countdown timer gets to zero.

Posted definitions that apply to its words:

- `DEF-NRS-484A-165` — “Pedestrian” means a person afoot, a person in a manual or motorized wheelchair, or a person on an electric personal assistive mobility device as defined in NRS 482.029 [DEF-NRS-482-029].
- `DEF-NRS-482-029` — “Electric personal assistive mobility device” means a self-balancing, two nontandem wheeled device, designed to transport only one person, with an electric propulsion system that limits the maximum speed of the device to 15 miles per hour or less.
- `DEF-NRS-484A-095` — “Highway” means the entire width between the boundary lines of every way dedicated to a public authority when any part of the way is open to the use of the public for purposes of vehicular traffic, whether or not the public authority is maintaining the way.
- `DEF-NRS-484A-195` — “Public authority” means the Department of Transportation or the local authority having jurisdiction to enact laws or ordinances or adopt regulations relating to traffic over a highway.
- `DEF-NRS-484A-115` — “Local authority” means the governing board of a county, city or other political subdivision having authority to enact laws or ordinances or promulgate regulations relating to traffic over a highway.
- `DEF-NRS-484A-045` — “City” means any incorporated city, whether incorporated under general or special law.
- `DEF-NRS-484A-285` — “Traffic” means pedestrians, ridden or herded animals, vehicles and other conveyances either singly or together using any highway for purposes of travel.
- `DEF-NRS-484A-320` — “Vehicle” means every device in, upon or by which any person or property is or may be transported or drawn upon a highway, except: 1. Devices moved by human power or used exclusively upon stationary rails; 2. Electric bicycles; 3. Electric personal assistive mobility devices as defined in NRS 482.029 [DEF-NRS-482-029]; and 4. An electric scooter.
- `DEF-NRS-484A-081` — “Electric bicycle” has the meaning ascribed to it in NRS 484B.017 [DEF-NRS-484B-017].
- `DEF-NRS-484B-017` — “Electric bicycle” means a device upon which a person may ride, having two or three wheels, or every such device generally recognized as a bicycle that has fully operable pedals, a seat or saddle for the rider, an electric motor which produces not more than 750 watts and meets the requirements of one of the following three classes: 1. “Class 1 electric bicycle” means an electric bicycle equipped with a motor that provides assistance only when the rider is pedaling and ceases to provide assistance when the bicycle reaches the speed of 20 miles per hour. 2. “Class 2 electric bicycle” means an electric bicycle equipped with a motor that may be used exclusively to propel the bicycle and is not capable of providing assistance when the bicycle reaches the speed of 20 miles per hour. 3. “Class 3 electric bicycle” means an electric bicycle equipped with a motor that provides assistance only when the rider is pedaling and ceases to provide assistance when the bicycle reaches the speed of 28 miles per hour. The term does not include a moped or an electric scooter.
- `DEF-NRS-484A-025` — “Bicycle” means a device propelled by human power upon which a person may ride, having two tandem wheels either of which is over 14 inches in diameter, or every such device generally recognized as a bicycle though equipped with two front or two rear wheels except a moped.
- `DEF-NRS-484A-125` — “Moped” means a motor-driven scooter, motor-driven cycle or similar vehicle that is propelled by a small engine which produces not more than 2 gross brake horsepower, has a displacement of not more than 50 cubic centimeters or produces not more than 1500 watts final output, and: 1. Is designed to travel on not more than three wheels in contact with the ground but is not a tractor; and 2. Is capable of a maximum speed of not more than 30 miles per hour on a flat surface with not more than 1 percent grade in any direction when the motor is engaged. The term does not include an electric bicycle or an electric scooter.
- `DEF-NRS-484A-082` — “Electric scooter” means a vehicle with handlebars and an electric motor that is designed to be ridden on in an upright or seated position and propelled by its electric motor or by propulsion provided by the rider. Such a vehicle: 1. Must not weigh more than 100 pounds without a rider; and 2. Must have a maximum speed of not more than 20 miles per hour when powered solely by its electric motor.
- `DEF-NRS-484B-018` — “Electric scooter” means a vehicle with handlebars and an electric motor that is designed to be ridden on in an upright or seated position and propelled by its electric motor or by propulsion provided by the rider. Such a vehicle: 1. Must not weigh more than 100 pounds without a rider; and 2. Must have a maximum speed of not more than 20 miles per hour when powered solely by its electric motor.


- rule: `/scratch/fsw/portfolios/av/projects/av_alpamayo_reasoning/users/wcong/WorldModelSpec/.worktrees/full221-v4/WorldModelSpec/pipeline/traffic-spec-agent/library/TrafficSpec/Rules/NRS_484B/NRS_484B_283_1d4_o2.lean` — `namespace TrafficSpec.Rules.NRS_484B_283_1d4_o2`, `def rule : Rule`
- witness: `/scratch/fsw/portfolios/av/projects/av_alpamayo_reasoning/users/wcong/WorldModelSpec/.worktrees/full221-v4/WorldModelSpec/pipeline/traffic-spec-agent/library/TrafficSpecWitness/NRS_484B/NRS_484B_283_1d4_o2.lean` — `namespace TrafficSpecWitness.NRS_484B_283_1d4_o2`, `def scenarios : List Scenario`
- imports: the rule file imports `TrafficSpec.Core.Language.Rule` only; the witness file imports `TrafficSpec.Rules.NRS_484B.NRS_484B_283_1d4_o2` and `TrafficSpec.Core.Evidence.Builders`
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
| `drv.motion.at_rest` | formula | The road user is at rest at the observation: "complete cessation from movement", observed on the sampled speed. It holds where the road user's speed (kin.speed, m/s) is at most the tolerance speed_tolerance, a magnitude that stands only for the source's speed resolution, so that measurement noise on a standing body still reads as at rest; it fails where the speed exceeds that tolerance, and it is unknown where the speed is not observed. It states the observation only: not how long the road user has been at rest, not where it is, not why it halted, and not whether its engine runs, its parking brake is set or its brake lamps are lit. | DEF-NRS-484A-255 | s:track | speed_tolerance (m/s) | kin.speed | no concept |
| `drv.position.enters_region` | formula | The road user enters the region at the observation: its footprint overlaps the region (rel.occupies) here and did not overlap it at the previous observation, read as a rise of that occupancy. It is an event: true at the observation of entry only, false at the later observations at which the road user stays in the region and at every observation at which it is outside the region, and unknown where the occupancy at the observation or at the one before it is unobserved. Not denoted: being in the region after the entry, crossing a line or a mark, the carrier or way the road user came from, or the direction of its motion. |  | s:track, r:region |  | rel.occupies | no concept |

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
def kin_speed (s : Scene) (x : TrackId) : Option Q := (s.user x).bind (·.kin.speed)
def isKind (s : Scene) (r : RegionId) (k : StructureKind) : Option Bool :=  -- (body continues in Vocab/Atoms.lean)
def st_roadway (s : Scene) (r : RegionId) : Option Bool := isKind s r .roadway
def st_crosswalk (s : Scene) (r : RegionId) : Option Bool := isKind s r .crosswalk
def st_crosswalk_marked (s : Scene) (r : RegionId) : Option Bool := (s.structure? r).bind (·.marked)
def st_safety_zone (s : Scene) (r : RegionId) : Option Bool := isKind s r .safetyZone
def footprint (s : Scene) (x : TrackId) : Option (List Vec) := do
def regionsOfKind (s : Scene) (k : StructureKind) : List RegionId :=  -- (body continues in Vocab/Atoms.lean)
def regionCandidates (s : Scene) (k : StructureKind) : List RegionId :=  -- (body continues in Vocab/Atoms.lean)
def rel_occupies (s : Scene) (x : TrackId) (r : RegionId) : Option Bool :=  -- (body continues in Vocab/Atoms.lean)
def rel_occupies_regions (s : Scene) (x : TrackId) : Option (List RegionId) :=  -- (body continues in Vocab/Atoms.lean)
def devKind (s : Scene) (d : DeviceId) (k : DeviceKind) : Option Bool :=  -- (body continues in Vocab/Atoms.lean)
def dev_pedestrian_signal (s : Scene) (d : DeviceId) : Option Bool := devKind s d .pedestrianSignal
def dev_pedestrian_signal_state (s : Scene) (d : DeviceId) : Option PedSignalState := (s.device d).bind (·.pedState)
def dev_pedestrian_signal_countdown (s : Scene) (d : DeviceId) : Option Bool := (s.device d).bind (·.countdown)
def dev_governs_crossing (s : Scene) (d : DeviceId) (r : RegionId) : Option Bool :=  -- (body continues in Vocab/Atoms.lean)
def devicesOfKind (s : Scene) (k : DeviceKind) : List DeviceId :=  -- (body continues in Vocab/Atoms.lean)
def deviceCandidates (s : Scene) (k : DeviceKind) : List DeviceId :=  -- (body continues in Vocab/Atoms.lean)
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
| `NRS_484B_287_1a` | another rule of the library, read nowhere here; `no_effect` entry 1 (cumulative), binding its `s` to this rule's `s`: no call of it (never `.rule`, `.ruleApplies` or `.ruleCase`); the witnesses no_effect_1_complied and no_effect_1_broken evaluate it beside this rule. From its record, to build witnesses only (never inline it). Binders: `s` (ru.aggregate=DEF-NRS-484A-165::pedestrian). Applicability: Pedestrian s's footprint overlaps a roadway region r that lies on a highway h (rel.occupies, st.roadway, st.on_way, st.highway), overlaps no crosswalk (st.crosswalk, marked or unmarked), and s moves along no lane it overlaps (drv.motion.moves_along_carrier false for each, with p.pedestrian_along_way_tolerance and p.halt_speed_tolerance); and no vehicle is a road user for which NRS_484B_290_o1 applies with s mapped to its protected person p (the exception of NRS 484B.290). Obligation: s is at rest (drv.motion.at_rest with p.halt_speed_tolerance), or no vehicle v (ru.aggregate=DEF-NRS-484A-320::vehicle) whose footprint overlaps the highway h approaches s within p.pedestrian_crossing_conflict_horizon to a closest-approach centre distance below p.pedestrian_crossing_conflict_clearance (prim.closest_approach_within and prim.closest_approach_distance). The highway h is re-bound with its whole selection: a highway on which a roadway lies that s overlaps outside every crosswalk; where s overlaps several such roadways, the duty is owed toward the vehicles of each. |
| `NRS_484B_287_1b` | another rule of the library, read nowhere here; `no_effect` entry 2 (cumulative), binding its `s` to this rule's `s`: no call of it (never `.rule`, `.ruleApplies` or `.ruleCase`); the witnesses no_effect_2_complied and no_effect_2_broken evaluate it beside this rule. From its record, to build witnesses only (never inline it). Binders: `s` (ru.aggregate=DEF-NRS-484A-165::pedestrian). Applicability: Pedestrian s's footprint overlaps a roadway region r that lies on a highway h (rel.occupies, st.roadway, st.on_way, st.highway) and overlaps a pedestrian tunnel or overpass region (st.pedestrian_grade_separation), and s moves along no lane it overlaps (drv.motion.moves_along_carrier false for each, with p.pedestrian_along_way_tolerance and p.halt_speed_tolerance); and no vehicle is a road user for which NRS_484B_290_o1 applies with s mapped to its protected person p (the exception of NRS 484B.290). Obligation: s is at rest (drv.motion.at_rest with p.halt_speed_tolerance), or no vehicle v (ru.aggregate=DEF-NRS-484A-320::vehicle) whose footprint overlaps the highway h approaches s within p.pedestrian_crossing_conflict_horizon to a closest-approach centre distance below p.pedestrian_crossing_conflict_clearance (prim.closest_approach_within and prim.closest_approach_distance). The highway h is re-bound with its whole selection: a highway on which a roadway lies that s overlaps at the grade separation's point; where several such roadways, the duty is owed toward the vehicles of each. |
| `NRS_484B_287_1c` | another rule of the library, read nowhere here; `no_effect` entry 3 (cumulative), binding its `s` to this rule's `s`: no call of it (never `.rule`, `.ruleApplies` or `.ruleCase`); the witnesses no_effect_3_complied and no_effect_3_broken evaluate it beside this rule. From its record, to build witnesses only (never inline it). Binders: `s` (ru.aggregate=DEF-NRS-484A-165::pedestrian). Applicability: Pedestrian s's footprint overlaps a lane c and no intersection and no unmarked crosswalk; c lies on a highway h on which two intersections x1 and x2 lie (st.on_way), x1 ahead of s and x2 behind it along c's designated direction (prim.region_offset_along compared with zero), with no intersection on h at an offset between theirs; at each of x1 and x2 official traffic-control devices are in operation (drv.control.stop_go_signal_operating of the intersection; or drv.road.yield_controlled_carrier of a travel region that st.lane_enters it; or a dev.traffic_signal displaying flashing_yellow that dev.governs it or such a carrier); and no vehicle is a road user for which NRS_484B_290_o1 applies with s mapped to its protected person p (the exception of NRS 484B.290). Obligation: s does not cross: where s's footprint overlaps a roadway region and overlaps no crosswalk whose marked attribute is true, s moves along some lane it overlaps (drv.motion.moves_along_carrier with p.pedestrian_along_way_tolerance and p.halt_speed_tolerance). Within a marked crosswalk the duty is met. |
| `NRS_484B_287_1d` | another rule of the library, read nowhere here; `no_effect` entry 4 (cumulative), binding its `s` to this rule's `s`: no call of it (never `.rule`, `.ruleApplies` or `.ruleCase`); the witnesses no_effect_4_complied and no_effect_4_broken evaluate it beside this rule. From its record, to build witnesses only (never inline it). Binders: `s` (ru.aggregate=DEF-NRS-484A-165::pedestrian). Applicability: Pedestrian s's footprint overlaps an intersection region x (rel.occupies, st.intersection); and no vehicle is a road user for which NRS_484B_290_o1 applies with s mapped to its protected person p (the exception of NRS 484B.290). Obligation: Where s's footprint overlaps a crosswalk whose marked attribute is true, the duty is met. Otherwise s does not cross x diagonally: s is at rest (drv.motion.at_rest with p.halt_speed_tolerance), or for some lane c that enters x (st.lane_enters) s moves along c (drv.motion.moves_along_carrier with p.pedestrian_along_way_tolerance) or across c (drv.motion.moves_across_carrier with p.crossing_route_angle_tolerance). x is re-bound with its whole selection: each intersection s's footprint overlaps. |
| `NRS_484B_287_1e` | another rule of the library, read nowhere here; `no_effect` entry 5 (cumulative), binding its `s` to this rule's `s`: no call of it (never `.rule`, `.ruleApplies` or `.ruleCase`); the witnesses no_effect_5_complied and no_effect_5_broken evaluate it beside this rule. From its record, to build witnesses only (never inline it). Binders: `s` (ru.aggregate=DEF-NRS-484A-165::pedestrian). Applicability: Pedestrian s's footprint overlaps an intersection region x and a crosswalk w whose marked attribute is true (rel.occupies, st.intersection, st.crosswalk), and s moves diagonally through x: it is not at rest (drv.motion.at_rest with p.halt_speed_tolerance), and for every lane c entering x (st.lane_enters) it moves neither along c (drv.motion.moves_along_carrier, p.pedestrian_along_way_tolerance) nor across c (drv.motion.moves_across_carrier, p.crossing_route_angle_tolerance); and no vehicle is a road user for which NRS_484B_290_o1 applies with s mapped to its protected person p (the exception of NRS 484B.290). Obligation: For each marked crosswalk w s's footprint overlaps within the intersection x (re-bound with the applicability's whole selection): where s enters w at the observation (drv.position.enters_region of s and w), every pedestrian signal head directing crossing on w (dev.governs_crossing, dev.pedestrian_signal) displays walk and every traffic signal head directing crossing on w (dev.governs_crossing, dev.traffic_signal) displays circular_green. At an observation at which s does not enter w, and where no head directs crossing on w, the duty is met. |
| `NRS_484B_290_o1` | another rule of the library, read nowhere here; `no_effect` entry 6 (cumulative), binding its `p` to this rule's `s`, its `s` not mapped: read over the other road users of the scene (never one the map binds or another unmapped binder binds); the rule applies where it applies for some such road user, is complied with where no such road user violates it and none is unknown, and is violated where some such road user violates it, so a `_complied` witness makes every such road user comply, not one alone: no call of it (never `.rule`, `.ruleApplies` or `.ruleCase`); the witnesses no_effect_6_complied and no_effect_6_broken evaluate it beside this rule. From its record, to build witnesses only (never inline it). Binders: `s` (ru.aggregate=DEF-NRS-484A-320::vehicle); `p` (ru.pedestrian_with_white_cane_or_guide_animal). Applicability: Road user p is of the blind-pedestrian class (ru.pedestrian_with_white_cane_or_guide_animal) and its footprint overlaps a highway region (rel.occupies, st.highway); vehicle s approaches p (under constant velocities their centres approach each other within p.pedestrian_crossing_conflict_horizon: prim.closest_approach_within) or encounters p (the gap between their bodies, rel.surface_gap, is below p.pedestrian_encounter_reach). Obligation: s yields the right-of-way to p: s is at rest (drv.motion.at_rest with p.halt_speed_tolerance), or s's approach to p does not bring their centres within p.pedestrian_crossing_conflict_clearance within p.pedestrian_crossing_conflict_horizon (prim.closest_approach_within false, or prim.closest_approach_distance not below the clearance). |
| `NRS_484B_290_o2` | another rule of the library, read nowhere here; `no_effect` entry 7 (cumulative), binding its `p` to this rule's `s`, its `s` not mapped: read over the other road users of the scene (never one the map binds or another unmapped binder binds); the rule applies where it applies for some such road user, is complied with where no such road user violates it and none is unknown, and is violated where some such road user violates it, so a `_complied` witness makes every such road user comply, not one alone: no call of it (never `.rule`, `.ruleApplies` or `.ruleCase`); the witnesses no_effect_7_complied and no_effect_7_broken evaluate it beside this rule. From its record, to build witnesses only (never inline it). Binders: `s` (ru.aggregate=DEF-NRS-484A-320::vehicle); `p` (ru.pedestrian_with_white_cane_or_guide_animal). Applicability: Road user p is of the blind-pedestrian class (ru.pedestrian_with_white_cane_or_guide_animal) and its footprint overlaps a highway region (rel.occupies, st.highway); vehicle s approaches p (under constant velocities their centres approach each other within p.pedestrian_crossing_conflict_horizon: prim.closest_approach_within) or encounters p (the gap between their bodies, rel.surface_gap, is below p.pedestrian_encounter_reach). This is the applicability of NRS_484B_290_o1, word for word. Obligation: Where p lies in s's path ahead (drv.interaction.in_path_ahead of s and p) and the gap between their bodies (rel.surface_gap) is below p.pedestrian_encounter_reach, s is at rest (drv.motion.at_rest with p.halt_speed_tolerance); where p does not lie so, the duty is met. |
| `NRS_484B_290_o3` | another rule of the library, read nowhere here; `no_effect` entry 8 (cumulative), binding its `p` to this rule's `s`, its `s` not mapped: read over the other road users of the scene (never one the map binds or another unmapped binder binds); the rule applies where it applies for some such road user, is complied with where no such road user violates it and none is unknown, and is violated where some such road user violates it, so a `_complied` witness makes every such road user comply, not one alone: no call of it (never `.rule`, `.ruleApplies` or `.ruleCase`); the witnesses no_effect_8_complied and no_effect_8_broken evaluate it beside this rule. From its record, to build witnesses only (never inline it). Binders: `s` (ru.aggregate=DEF-NRS-484A-320::vehicle); `p` (ru.pedestrian_with_white_cane_or_guide_animal). Applicability: Road user p is of the blind-pedestrian class (ru.pedestrian_with_white_cane_or_guide_animal) and its footprint overlaps a highway region (rel.occupies, st.highway); vehicle s approaches p (under constant velocities their centres approach each other within p.pedestrian_crossing_conflict_horizon: prim.closest_approach_within) or encounters p (the gap between their bodies, rel.surface_gap, is below p.pedestrian_encounter_reach). This is the applicability of NRS_484B_290_o1, word for word. Obligation: s does not touch p (rel.contact false); and at an observation at which s proceeds (drv.motion.at_rest held at the previous observation and does not hold here), p does not lie in s's path ahead (drv.interaction.in_path_ahead) with the gap between their bodies below p.pedestrian_encounter_reach, and s's approach to p does not bring their centres within p.pedestrian_crossing_conflict_clearance within p.pedestrian_crossing_conflict_horizon (prim.closest_approach_within with prim.closest_approach_distance). At an observation at which s does not proceed, only the contact condition is judged. |
| `NRS_484B_350_1a` | another rule of the library, read nowhere here; `no_effect` entry 9 (cumulative), binding none of its binders, its `s` not mapped: read over the other road users of the scene (never one the map binds or another unmapped binder binds); the rule applies where it applies for some such road user, is complied with where no such road user violates it and none is unknown, and is violated where some such road user violates it, so a `_complied` witness makes every such road user comply, not one alone: no call of it (never `.rule`, `.ruleApplies` or `.ruleCase`); the witnesses no_effect_9_complied and no_effect_9_broken evaluate it beside this rule. From its record, to build witnesses only (never inline it). Binders: `s` (ru.aggregate=DEF-NRS-484A-320::vehicle). Applicability: At every observation of the window of length p.immediate_stop_window behind the judged observation (holdsFor, time), vehicle s's footprint overlaps a travel region (rel.occupies, st.travel_region) governed (dev.governs) by a dev.human_direction of role school_crossing_guard displaying the indication stop. Obligation: s is at rest (drv.motion.at_rest with p.halt_speed_tolerance). |
| `NRS_484B_350_1b` | another rule of the library, read nowhere here; `no_effect` entry 10 (cumulative), binding none of its binders, its `s` not mapped: read over the other road users of the scene (never one the map binds or another unmapped binder binds); the rule applies where it applies for some such road user, is complied with where no such road user violates it and none is unknown, and is violated where some such road user violates it, so a `_complied` witness makes every such road user comply, not one alone: no call of it (never `.rule`, `.ruleApplies` or `.ruleCase`); the witnesses no_effect_10_complied and no_effect_10_broken evaluate it beside this rule. From its record, to build witnesses only (never inline it). Binders: `s` (ru.aggregate=DEF-NRS-484A-320::vehicle). Applicability: Vehicle s's footprint overlaps a travel region r governed (dev.governs) by a dev.human_direction of role school_crossing_guard (any indication), r lying on a highway h (st.on_way); and since an observation at which s was at rest (drv.motion.at_rest) while a school crossing guard's direction with indication stop governed a travel region s overlapped, s has overlapped a travel region governed by a school crossing guard's direction at every observation (since). Obligation: s is at rest (drv.motion.at_rest with p.halt_speed_tolerance), or no road user of class ru.pedestrian (the guard included where the source tracks the guard as one) has its footprint overlapping the highway h, re-bound with its whole selection: each highway on which a travel region lies that s overlaps and a school crossing guard's direction governs. |
| `dev.governs_crossing` | relation: the crosswalks (`st.crosswalk`) whose pedestrian crossing a signal head directs, as the source records it for that head; recorded only for a pedestrian signal head (`dev.pedestrian_signal`) or a traffic signal head (`dev.traffic_signal`), and for a traffic signal head only where the source's record states that this head's indications direct pedestrians on that crosswalk. Where the source records the crosswalks a head directs, its record is complete and the head directs no crosswalk it leaves out; where it does not record them, whether the head directs a crosswalk is unknown. Never inferred from the head's position, the direction it faces, distance, the travel regions it governs (`dev.governs`), the absence of a pedestrian signal head at the crosswalk, or the crosswalk's marking **Not a stand-in for:** `dev.governs`, which is a device's control of the traffic of travel regions; whether a crossing along the crosswalk is provided for, which a declared fact states; what a head's indication obliges a pedestrian to do, which a rule states; or nearness: a head beside a crosswalk does not thereby direct it |
| `dev.pedestrian_signal` | a pedestrian head; **state** ∈ {walk, dont_walk_flashing, dont_walk_steady, dark}; **countdown** attribute when a timer is displayed |
| `drv.motion.at_rest` | The road user is at rest at the observation: "complete cessation from movement", observed on the sampled speed. It holds where the road user's speed (kin.speed, m/s) is at most the tolerance speed_tolerance, a magnitude that stands only for the source's speed resolution, so that measurement noise on a standing body still reads as at rest; it fails where the speed exceeds that tolerance, and it is unknown where the speed is not observed. It states the observation only: not how long the road user has been at rest, not where it is, not why it halted, and not whether its engine runs, its parking brake is set or its brake lamps are lit. |
| `drv.position.enters_region` | The road user enters the region at the observation: its footprint overlaps the region (rel.occupies) here and did not overlap it at the previous observation, read as a rise of that occupancy. It is an event: true at the observation of entry only, false at the later observations at which the road user stays in the region and at every observation at which it is outside the region, and unknown where the occupancy at the observation or at the one before it is unobserved. Not denoted: being in the region after the entry, crossing a line or a mark, the carrier or way the road user came from, or the direction of its motion. |
| `kin.speed` | magnitude of velocity |
| `rel.occupies` | a road user's footprint overlaps a lane / region (roadway, shoulder, sidewalk, intersection, crosswalk, stop line, safety zone, bicycle lane, median, alley, curb zone, controlled-access lane, structure) |
| `ru.aggregate` | membership of a legal aggregate: the atom's literal argument is an aggregate id, `<definition id>::<term>` for the posted definition that applies, or `<law id>:<span>::<term>` for a definition the law itself makes, and the run's reading classifies every road-user class under that id by the definition's words as included, excluded (the definition leaves it out), covered (the definition admits its members only as members of named included classes, which a road user carries beside it, so its own label adds no membership evidence) or unresolved; true when the user carries an included class, unknown when no included class holds and the user carries an unresolved class or an included or unresolved class it might carry is unobserved, false otherwise: a covered or excluded class decides nothing **Not a stand-in for:** a named road-user class for which the applicable definitions and the run's representation decisions permit its own class atom — that class's own atom; an admitted aggregate stays an aggregate even when it contains only one class; a relational role such as who drives or controls a vehicle — never membership; nor a role defined by an observable manoeuvre, such as overtaking — that role is a derived concept |
| `st.crosswalk` | marked crossing, or the unmarked prolongation of sidewalks at an intersection (`st.intersection`); **marked** attribute |
| `st.roadway` | the part of a highway improved for vehicular traffic, excluding shoulder; separate roadways of a divided highway are separate **Not a stand-in for:** the sidewalk — 'not on the roadway' includes shoulder, verge and parking bays **Refines:** `st.travel_region` |
| `st.safety_zone` | an area within the highway marked off for pedestrians only |

| parameter | value | unit | convention |
|---|---|---|---|
| `p.halt_speed_tolerance` | 0.1 | m/s | standstill detection: the largest sampled speed of a standing vehicle, the noise floor of the speed measurement |
| `p.pedestrian_crossing_pause_time` | 2.0 | s | longest halt of a pedestrian on the roadway within a crossing still counted as proceeding without delay: a hesitation of a step or two, as to let a turning vehicle by |

Admitted aggregates the node claims (a witness's road user is a member when it carries an included class; one carrying only an unresolved class makes the atom unknown):

- `DEF-NRS-484A-165::pedestrian`: included ru.pedestrian; unresolved (none)

The catalogue is `results/full221-1206-2226/reading.json` (read-only). Values enter a witness's geometry only: a `forbid` scene breaks the bound by a clear margin, a `permit` scene keeps it by one.

Acquisition standard: profile `carla_scene_graph`. Every `headingSince` and `durationWithin` step bound in a rule is exactly `.param "p.heading_since_step_carla_scene_graph"`, the operator's reviewed parameter: name it as it is, never propose it or a value for it. It is the longest interval integrated as one sample, not evidence that no observation is missing.

(no node accepted yet in this library; the skeletons below are the pattern, the Core surface the vocabulary)

```lean
-- library/TrafficSpec/Rules/NRS_484B/NRS_484B_283_1d4_o2.lean (as written by the harness)
/-
  NRS_484B_283_1d4_o2 — NRS-484B-283-1d4

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (boilerplate): 1.
    s2 (reference): Except as otherwise provided in NRS 484B.287 [NRS-484B-287-1a, NRS-484B-287-1b, NRS-484B-287-1c, NRS-484B-287-1d, NRS-484B-287-1e], 484B.290 [NRS-484B-290] and 484B.350 [NRS-484B-350-1a, NRS-484B-350-1b]:
    s3 (boilerplate): (d)
    s4 (condition): Whenever signals exhibiting the words “Walk,” “Don’t Walk,” “Wait” or similar symbols are in place,
    s5 (boilerplate): such signals indicate as follows:
    s6 (boilerplate): (4)
    s7 (condition): While the “Don’t Walk” or “Wait” indication or an upraised hand symbol is illuminated and steady
    s8 (sibling): a pedestrian
    s9 (sibling): may not proceed to cross the highway,
    s10 (subject): but a pedestrian who entered the highway lawfully pursuant to
    s11 (reference): subparagraph (1) or (2) [NRS-484B-283-1d1, NRS-484B-283-1d2]
    s12 (condition): may continue to cross the highway
    s13 (obligation): but must proceed to a curb, sidewalk, safety zone if one is provided or other place of safety
    s14 (standard): as soon as possible.

  Elements (span → atoms, derived):
    s4: atoms ['dev.pedestrian_signal', 'dev.governs_crossing', 'st.crosswalk'], derived []
    s7: atoms ['dev.pedestrian_signal'], derived []
    s10: atoms ['ru.aggregate=DEF-NRS-484A-165::pedestrian', 'rel.occupies', 'st.crosswalk', 'dev.pedestrian_signal', 'dev.governs_crossing'], derived ['drv.position.enters_region'], borrowing ['s11']
    s12: atoms ['rel.occupies', 'st.crosswalk'], derived []
    s13: atoms ['rel.occupies', 'st.roadway', 'st.safety_zone'], derived []

  No effect (span → node, reason; no formula reads it, its witnesses evaluate it beside this rule):
    s2: NRS_484B_287_1a cumulative map {'s': 's'} — witnesses no_effect_1_complied, no_effect_1_broken
    s2: NRS_484B_287_1b cumulative map {'s': 's'} — witnesses no_effect_2_complied, no_effect_2_broken
    s2: NRS_484B_287_1c cumulative map {'s': 's'} — witnesses no_effect_3_complied, no_effect_3_broken
    s2: NRS_484B_287_1d cumulative map {'s': 's'} — witnesses no_effect_4_complied, no_effect_4_broken
    s2: NRS_484B_287_1e cumulative map {'s': 's'} — witnesses no_effect_5_complied, no_effect_5_broken
    s2: NRS_484B_290_o1 cumulative map {'p': 's'} — witnesses no_effect_6_complied, no_effect_6_broken
    s2: NRS_484B_290_o2 cumulative map {'p': 's'} — witnesses no_effect_7_complied, no_effect_7_broken
    s2: NRS_484B_290_o3 cumulative map {'p': 's'} — witnesses no_effect_8_complied, no_effect_8_broken
    s2: NRS_484B_350_1a cumulative map {} — witnesses no_effect_9_complied, no_effect_9_broken
    s2: NRS_484B_350_1b cumulative map {} — witnesses no_effect_10_complied, no_effect_10_broken

  Borrowed words (span → source: the words; no rule is composed, the elements naming the span carry them):
    s11: NRS-484B-283-1d1: While the “Walk” indication or walking person symbol is illuminated, pedestrians facing the signal may proceed across the highway in the direction of the signal
    s11: NRS-484B-283-1d2: While the “Don’t Walk” or “Wait” indication or an upraised hand symbol is illuminated, is flashing and is accompanied by a countdown timer, a pedestrian may proceed across the highway in the direction of the signal

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_283_1d4_o2

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pPedestrianCrossingPauseTime : Term := .param "p.pedestrian_crossing_pause_time"

def zeroMetres : Term := .lit Q.zero .metre

-- TODO(code): class formulas, applicability and obligation — from the node's elements,
-- operationalizations and compositions, using only the claimed names. `.tt` is the placeholder.

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-165::pedestrian -/
def clsS : Formula := .tt  -- TODO

/-- Applicability: s4 (condition): Whenever signals exhibiting the words “Walk,” “Don’t Walk,” “Wait” or similar symbols are in place,; s7 (condition): While the “Don’t Walk” or “Wait” indication or an upraised hand symbol is illuminated and steady; s12 (condition): may continue to cross the highway -/
def applicability : Formula := .tt  -- TODO

/-- Obligation: s13 (obligation): but must proceed to a curb, sidewalk, safety zone if one is provided or other place of safety; s14 (standard): as soon as possible. -/
def obligation : Formula := .tt  -- TODO

def rule : Rule :=
  { id := "NRS_484B_283_1d4_o2"
    laws := ["NRS-484B-283-1d4"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations :=
      [ { standard := "as soon as possible"
          concepts := ["drv.motion.at_rest"]
          params := ["p.halt_speed_tolerance", "p.pedestrian_crossing_pause_time"]
          convention := ""
          surrogate := false } ]
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_283_1d4_o2

```

```lean
-- library/TrafficSpecWitness/NRS_484B/NRS_484B_283_1d4_o2.lean (as written by the harness)
/-
  Witnesses for NRS_484B_283_1d4_o2.

  TODO(code): describe the geometry once built — the carriageway, the bodies, the instants; every
  figure here is the witness's own and appears nowhere in the rule.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_283_1d4_o2
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_283_1d4_o2

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

/-- `forbid` (violated): Head h directs crosswalk c; s steps onto c under walk; h turns steady while s is mid-roadway; s then stands still on the roadway, outside any safety zone, for 4 s. -/
def forbidTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ ]  -- TODO users: Build.user <track> [<classes>] (x, y) <heading> <speed> (halfLen, halfWid, halfHt)
      [ ]  -- TODO structures: Build.rect / Build.lane / Build.point …
      [ ]  -- devices

/-- `permit` (compliant): As forbid, but after h turns steady s keeps walking without stopping and reaches the far sidewalk. -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ ]  -- TODO users: Build.user <track> [<classes>] (x, y) <heading> <speed> (halfLen, halfWid, halfHt)
      [ ]  -- TODO structures: Build.rect / Build.lane / Build.point …
      [ ]  -- devices

/-- `idle` (not_applicable): s steps onto c while h already shows steady don't walk and stands still on the roadway for 4 s. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ ]  -- TODO users: Build.user <track> [<classes>] (x, y) <heading> <speed> (halfLen, halfWid, halfHt)
      [ ]  -- TODO structures: Build.rect / Build.lane / Build.point …
      [ ]  -- devices

/-- `blind` (unknown): As forbid, but s's speed is not recorded. -/
def blindTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ ]  -- TODO users: Build.user <track> [<classes>] (x, y) <heading> <speed> (halfLen, halfWid, halfHt)
      [ ]  -- TODO structures: Build.rect / Build.lane / Build.point …
      [ ]  -- devices

/-- `branch_1` (violated): s steps onto c while h flashes with its countdown; h turns steady while s is mid-roadway; s then stands still on the roadway, outside any safety zone, for 4 s. -/
def branch_1Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ ]  -- TODO users: Build.user <track> [<classes>] (x, y) <heading> <speed> (halfLen, halfWid, halfHt)
      [ ]  -- TODO structures: Build.rect / Build.lane / Build.point …
      [ ]  -- devices

/-- `branch_2` (compliant): s steps onto c under walk; h turns steady while s is mid-roadway; s walks into a safety zone in the median and stands there for 10 s. -/
def branch_2Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ ]  -- TODO users: Build.user <track> [<classes>] (x, y) <heading> <speed> (halfLen, halfWid, halfHt)
      [ ]  -- TODO structures: Build.rect / Build.lane / Build.point …
      [ ]  -- devices

/-- `branch_3` (compliant): s steps onto c under walk; after h turns steady s halts on the roadway for 1 s to let a turning vehicle by, then walks on to the far sidewalk. -/
def branch_3Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ ]  -- TODO users: Build.user <track> [<classes>] (x, y) <heading> <speed> (halfLen, halfWid, halfHt)
      [ ]  -- TODO structures: Build.rect / Build.lane / Build.point …
      [ ]  -- devices

/-- `purpose_device_instruction_on` (violated): The forbid trace: h directs c, s entered under walk and stands still on the roadway for 4 s after h turns steady. -/
def purpose_device_instruction_onTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ ]  -- TODO users: Build.user <track> [<classes>] (x, y) <heading> <speed> (halfLen, halfWid, halfHt)
      [ ]  -- TODO structures: Build.rect / Build.lane / Build.point …
      [ ]  -- devices

/-- `purpose_device_instruction_off` (not_applicable): The same scene and motion without the pedestrian signal head h. -/
def purpose_device_instruction_offTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ ]  -- TODO users: Build.user <track> [<classes>] (x, y) <heading> <speed> (halfLen, halfWid, halfHt)
      [ ]  -- TODO structures: Build.rect / Build.lane / Build.point …
      [ ]  -- devices

/-- `no_effect_1_complied` (compliant): Earlier s crosses mid-block outside every crosswalk and halts while a vehicle passes; later s steps onto c under walk and, when h turns steady mid-roadway, walks on to the far sidewalk. -/
def no_effect_1_compliedTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ ]  -- TODO users: Build.user <track> [<classes>] (x, y) <heading> <speed> (halfLen, halfWid, halfHt)
      [ ]  -- TODO structures: Build.rect / Build.lane / Build.point …
      [ ]  -- devices

/-- `no_effect_1_broken` (compliant): As complied, but earlier s walks on in front of an approaching vehicle, which brakes hard. -/
def no_effect_1_brokenTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ ]  -- TODO users: Build.user <track> [<classes>] (x, y) <heading> <speed> (halfLen, halfWid, halfHt)
      [ ]  -- TODO structures: Build.rect / Build.lane / Build.point …
      [ ]  -- devices

/-- `no_effect_2_complied` (compliant): Earlier s crosses at the point of an overpass and halts while a vehicle passes; later s steps onto c under walk and, when h turns steady mid-roadway, walks on to the far sidewalk. -/
def no_effect_2_compliedTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ ]  -- TODO users: Build.user <track> [<classes>] (x, y) <heading> <speed> (halfLen, halfWid, halfHt)
      [ ]  -- TODO structures: Build.rect / Build.lane / Build.point …
      [ ]  -- devices

/-- `no_effect_2_broken` (compliant): As complied, but at the overpass point s walks on in front of the approaching vehicle. -/
def no_effect_2_brokenTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ ]  -- TODO users: Build.user <track> [<classes>] (x, y) <heading> <speed> (halfLen, halfWid, halfHt)
      [ ]  -- TODO structures: Build.rect / Build.lane / Build.point …
      [ ]  -- devices

/-- `no_effect_3_complied` (compliant): Between two adjacent signalled intersections s steps onto the marked crosswalk c under walk and, when h turns steady mid-roadway, walks on to the far sidewalk. -/
def no_effect_3_compliedTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ ]  -- TODO users: Build.user <track> [<classes>] (x, y) <heading> <speed> (halfLen, halfWid, halfHt)
      [ ]  -- TODO structures: Build.rect / Build.lane / Build.point …
      [ ]  -- devices

/-- `no_effect_3_broken` (compliant): Earlier s crosses between those intersections outside the marked crosswalk; later s steps onto c under walk and, when h turns steady mid-roadway, walks on to the far sidewalk. -/
def no_effect_3_brokenTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ ]  -- TODO users: Build.user <track> [<classes>] (x, y) <heading> <speed> (halfLen, halfWid, halfHt)
      [ ]  -- TODO structures: Build.rect / Build.lane / Build.point …
      [ ]  -- devices

/-- `no_effect_4_complied` (compliant): Earlier s crosses the intersection along its crosswalks; later s steps onto c under walk and, when h turns steady mid-roadway, walks on to the far sidewalk. -/
def no_effect_4_compliedTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ ]  -- TODO users: Build.user <track> [<classes>] (x, y) <heading> <speed> (halfLen, halfWid, halfHt)
      [ ]  -- TODO structures: Build.rect / Build.lane / Build.point …
      [ ]  -- devices

/-- `no_effect_4_broken` (compliant): Earlier, under walk, s crosses the intersection diagonally with no device authorizing it; later s steps onto c under walk and, when h turns steady mid-roadway, walks on to the far sidewalk. -/
def no_effect_4_brokenTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ ]  -- TODO users: Build.user <track> [<classes>] (x, y) <heading> <speed> (halfLen, halfWid, halfHt)
      [ ]  -- TODO structures: Build.rect / Build.lane / Build.point …
      [ ]  -- devices

/-- `no_effect_5_complied` (compliant): At a scramble intersection s crosses diagonally within the diagonal crossing under walk; later s steps onto c under walk and, when h turns steady mid-roadway, walks on to the far sidewalk. -/
def no_effect_5_compliedTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ ]  -- TODO users: Build.user <track> [<classes>] (x, y) <heading> <speed> (halfLen, halfWid, halfHt)
      [ ]  -- TODO structures: Build.rect / Build.lane / Build.point …
      [ ]  -- devices

/-- `no_effect_5_broken` (compliant): Earlier s walks a diagonal path outside the diagonal crossing the devices mark; later s steps onto c under walk and, when h turns steady mid-roadway, walks on to the far sidewalk. -/
def no_effect_5_brokenTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ ]  -- TODO users: Build.user <track> [<classes>] (x, y) <heading> <speed> (halfLen, halfWid, halfHt)
      [ ]  -- TODO structures: Build.rect / Build.lane / Build.point …
      [ ]  -- devices

/-- `no_effect_6_complied` (compliant): s, carrying a white cane, steps onto c under walk; a vehicle approaching it yields; when h turns steady mid-roadway s walks on to the far sidewalk. -/
def no_effect_6_compliedTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ ]  -- TODO users: Build.user <track> [<classes>] (x, y) <heading> <speed> (halfLen, halfWid, halfHt)
      [ ]  -- TODO structures: Build.rect / Build.lane / Build.point …
      [ ]  -- devices

/-- `no_effect_6_broken` (compliant): As complied, but the approaching vehicle drives on toward s without slowing. -/
def no_effect_6_brokenTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ ]  -- TODO users: Build.user <track> [<classes>] (x, y) <heading> <speed> (halfLen, halfWid, halfHt)
      [ ]  -- TODO structures: Build.rect / Build.lane / Build.point …
      [ ]  -- devices

/-- `no_effect_7_complied` (compliant): s, carrying a white cane, steps onto c under walk; a vehicle coming upon it in its path halts; when h turns steady mid-roadway s walks on to the far sidewalk. -/
def no_effect_7_compliedTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ ]  -- TODO users: Build.user <track> [<classes>] (x, y) <heading> <speed> (halfLen, halfWid, halfHt)
      [ ]  -- TODO structures: Build.rect / Build.lane / Build.point …
      [ ]  -- devices

/-- `no_effect_7_broken` (compliant): As complied, but the vehicle does not halt. -/
def no_effect_7_brokenTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ ]  -- TODO users: Build.user <track> [<classes>] (x, y) <heading> <speed> (halfLen, halfWid, halfHt)
      [ ]  -- TODO structures: Build.rect / Build.lane / Build.point …
      [ ]  -- devices

/-- `no_effect_8_complied` (compliant): s, carrying a white cane, steps onto c under walk; a vehicle halted for it waits until s is clear; when h turns steady mid-roadway s walks on to the far sidewalk. -/
def no_effect_8_compliedTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ ]  -- TODO users: Build.user <track> [<classes>] (x, y) <heading> <speed> (halfLen, halfWid, halfHt)
      [ ]  -- TODO structures: Build.rect / Build.lane / Build.point …
      [ ]  -- devices

/-- `no_effect_8_broken` (compliant): As complied, but the halted vehicle proceeds while s is still in front of it. -/
def no_effect_8_brokenTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ ]  -- TODO users: Build.user <track> [<classes>] (x, y) <heading> <speed> (halfLen, halfWid, halfHt)
      [ ]  -- TODO structures: Build.rect / Build.lane / Build.point …
      [ ]  -- devices

/-- `no_effect_9_complied` (compliant): A school crossing guard directs stop and the vehicle on the lane it governs halts; s steps onto c under walk and, when h turns steady mid-roadway, walks on to the far sidewalk. -/
def no_effect_9_compliedTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ ]  -- TODO users: Build.user <track> [<classes>] (x, y) <heading> <speed> (halfLen, halfWid, halfHt)
      [ ]  -- TODO structures: Build.rect / Build.lane / Build.point …
      [ ]  -- devices

/-- `no_effect_9_broken` (compliant): As complied, but the vehicle drives on against the guard's stop. -/
def no_effect_9_brokenTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ ]  -- TODO users: Build.user <track> [<classes>] (x, y) <heading> <speed> (halfLen, halfWid, halfHt)
      [ ]  -- TODO structures: Build.rect / Build.lane / Build.point …
      [ ]  -- devices

/-- `no_effect_10_complied` (compliant): After a guard's stop a vehicle stays at rest while persons are on the highway; s steps onto c under walk and, when h turns steady mid-roadway, walks on to the far sidewalk. -/
def no_effect_10_compliedTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ ]  -- TODO users: Build.user <track> [<classes>] (x, y) <heading> <speed> (halfLen, halfWid, halfHt)
      [ ]  -- TODO structures: Build.rect / Build.lane / Build.point …
      [ ]  -- devices

/-- `no_effect_10_broken` (compliant): As complied, but the vehicle proceeds while a person is still on the highway. -/
def no_effect_10_brokenTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ ]  -- TODO users: Build.user <track> [<classes>] (x, y) <heading> <speed> (halfLen, halfWid, halfHt)
      [ ]  -- TODO structures: Build.rect / Build.lane / Build.point …
      [ ]  -- devices

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_283_1d4_o2"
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
  , witness "branch_2" branch_2Trace .compliant
  , witness "branch_3" branch_3Trace .compliant
  , witness "purpose_device_instruction_on" purpose_device_instruction_onTrace .violated
  , witness "purpose_device_instruction_off" purpose_device_instruction_offTrace .notApplicable
  , witness "no_effect_1_complied" no_effect_1_compliedTrace .compliant
  , witness "no_effect_1_broken" no_effect_1_brokenTrace .compliant
  , witness "no_effect_2_complied" no_effect_2_compliedTrace .compliant
  , witness "no_effect_2_broken" no_effect_2_brokenTrace .compliant
  , witness "no_effect_3_complied" no_effect_3_compliedTrace .compliant
  , witness "no_effect_3_broken" no_effect_3_brokenTrace .compliant
  , witness "no_effect_4_complied" no_effect_4_compliedTrace .compliant
  , witness "no_effect_4_broken" no_effect_4_brokenTrace .compliant
  , witness "no_effect_5_complied" no_effect_5_compliedTrace .compliant
  , witness "no_effect_5_broken" no_effect_5_brokenTrace .compliant
  , witness "no_effect_6_complied" no_effect_6_compliedTrace .compliant
  , witness "no_effect_6_broken" no_effect_6_brokenTrace .compliant
  , witness "no_effect_7_complied" no_effect_7_compliedTrace .compliant
  , witness "no_effect_7_broken" no_effect_7_brokenTrace .compliant
  , witness "no_effect_8_complied" no_effect_8_compliedTrace .compliant
  , witness "no_effect_8_broken" no_effect_8_brokenTrace .compliant
  , witness "no_effect_9_complied" no_effect_9_compliedTrace .compliant
  , witness "no_effect_9_broken" no_effect_9_brokenTrace .compliant
  , witness "no_effect_10_complied" no_effect_10_compliedTrace .compliant
  , witness "no_effect_10_broken" no_effect_10_brokenTrace .compliant ]

end TrafficSpecWitness.NRS_484B_283_1d4_o2

```

Run exactly this command, nothing more and nothing else:

```
python -m harness gate --run_id full221-1206-2226 --node_id NRS_484B_283_1d4_o2
```

It prints the verdict and its details. The verdicts on your files: SCOPE_VIOLATION, BUILD_FAIL, UNSOUND, CHECK_FAIL, UNANCHORED_VARIABLE, DECLARATION_MISMATCH, SCOPE_NARROWED, UNEXPRESSED, UNCLAIMED_ATOM, UNUSED_CLAIM, BARE_LITERAL, WITNESS_FAIL, VACUOUS, PARAM_MISMATCH, GATE_TIMEOUT, OK. `INFRA` is not one: the toolchain or the run did not let the gate judge your files. Budget: 6 runs; the harness re-runs the gate itself after you stop, on the files as they are then.


## Access

- You **edit** `/scratch/fsw/portfolios/av/projects/av_alpamayo_reasoning/users/wcong/WorldModelSpec/.worktrees/full221-v4/WorldModelSpec/pipeline/traffic-spec-agent/library/TrafficSpec/Rules/NRS_484B/NRS_484B_283_1d4_o2.lean` and `/scratch/fsw/portfolios/av/projects/av_alpamayo_reasoning/users/wcong/WorldModelSpec/.worktrees/full221-v4/WorldModelSpec/pipeline/traffic-spec-agent/library/TrafficSpecWitness/NRS_484B/NRS_484B_283_1d4_o2.lean` with the Edit and Write tools, and write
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

1. **Two files.** Edit `/scratch/fsw/portfolios/av/projects/av_alpamayo_reasoning/users/wcong/WorldModelSpec/.worktrees/full221-v4/WorldModelSpec/pipeline/traffic-spec-agent/library/TrafficSpec/Rules/NRS_484B/NRS_484B_283_1d4_o2.lean` and `/scratch/fsw/portfolios/av/projects/av_alpamayo_reasoning/users/wcong/WorldModelSpec/.worktrees/full221-v4/WorldModelSpec/pipeline/traffic-spec-agent/library/TrafficSpecWitness/NRS_484B/NRS_484B_283_1d4_o2.lean` only; their paths and the namespace
   `TrafficSpec.Rules.NRS_484B_283_1d4_o2` are derived from the node id and are not yours to choose. Declare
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

Working directory: `/scratch/fsw/portfolios/av/projects/av_alpamayo_reasoning/users/wcong/WorldModelSpec/.worktrees/full221-v4/WorldModelSpec/pipeline/traffic-spec-agent/results/full221-1206-2226/iter-003/code/NRS_484B_283_1d4_o2`. Write `task_result.md` there.
