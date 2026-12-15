"""Classification of every corpus line into one of four views (CORPUS_AUDIT_2026-09-19.md §3–§4).

Precedence: EXCLUDED > UNOBSERVABLE > unresolvable > tier S/Q > tier C.
  excluded.jsonl     lines that do not judge a driving situation (apparel, equipment legality, a permission,
                     a rider's own body configuration on their own machine)
  unobservable.jsonl lines whose every duty is one no planned source can observe; kept apart from
                     excluded.jsonl because the reason is the source, not the law, and it reverses
                     the moment a source supplies the signal
  unresolvable.jsonl every line that carries an `unresolved` reference (references.UNRESOLVED), whether the
                     mark is the trigger itself (BLOCKING, reason stated) or a peripheral reference (kinds stated);
                     decided 2026-09-20. Also kept out of laws_full.jsonl.
  judgement.jsonl    tier S (the obligation is only a standard) and tier Q (a concrete rule with a judgement element)
  concrete.jsonl     tier C, no judgement element
`JDG_WORDS` is the vocabulary the audit swept for; `FALSE_POSITIVE` names lines where a matched word is
not a standard (a 'safety zone', 'appropriate signs', the 'purpose' of a turn evidenced by the turn).
"""
import re

JDG_WORDS = re.compile(r"\b(reasonabl\w*|prudent|safe(?:ly|ty)?|practicable|immediate hazard|hazardous|hazard\b|due care|due regard|caution\w*|careful\w*|careless\w*|imprudent|necessary|necessity|impede\w*|interfer\w*|clearly visible|clear (?:and unobstructed )?view|obstruct\w*|knows, or reasonably should know|intentionally|wilful\w*|willful\w*|wanton|sufficient\w*|appropriate|proper(?:ly)?|unreasonabl\w*|danger\w*|expeditious\w*|unusual|unsafe|full time and attention|possible|endanger\w*|purpose)\b", re.I)

EXCLUDED = {
 # rider and passenger apparel
 'NRS-486-231-2': "helmet and eye protection: judges what a person wears, not how a road user moves; no planned source observes it",
 'LVMC-11-38-130': "protective footwear: apparel, not conduct",
 'LVMC-11-40-185-C': "helmets on minors: apparel, and needs age estimation",
 # equipment legality while driving
 'NRS-484A-480-5': "alternately flashing headlamps: what the vehicle is fitted with, not how it is driven",
 'NRS-484A-480-6': "red lamp visible from the front: equipment legality",
 'NRS-484A-480-7': "blue lamp: equipment legality",
 'NRS-484D-545-1': "slow-moving-vehicle emblem: equipment display",
 'NRS-484D-515-1': "tire chains where posted: equipment fitted, not conduct",
 'NRS-484D-185-1': "flashing amber warning light: equipment legality, and its only condition is a judgement ('unusual traffic hazard')",
 'NRS-484B-783-1': "bicycle lamps and reflectors at night: equipment fitted",
 'LVMC-11-40-190': "bicycle, electric bicycle and electric scooter lamps and reflectors at night: equipment fitted",
 'LVMC-11-38-120-A': "the headlamp and tail lamp a motorcycle or motor scooter carries, with their colour and visibility: equipment fitted, not conduct; the duty to have them burning is LVMC-11-38-120-B, which cites this text as a provision",
 'NRS-484D-165-1': "the front and rear lamps every vehicle is equipped with, their colour, visibility and location: equipment fitted, not conduct; the duty to display them lighted on a vehicle parked or stopped at night is NRS-484D-165-3, which cites this text as a provision",
 # where a parked cycle or scooter stands: no road user's movement is judged (decided 2026-11-17)
 'LVMC-11-40-170': "where a bicycle, electric bicycle or electric scooter may be parked (against the curb, in a sidewalk rack, against a building): not a driving situation judged for a vehicle driver",
 # a choice of route: no single drive shows whether another route was possible (decided 2026-11-17)
 'NRS-484B-627-1c': "the whole duty is a choice of route on a controlled-access highway ('use alternate routes whenever possible'), which one recording of a drive cannot show",
 # a permission, not an obligation
 'NRS-484B-700-1': "privileges of a responding emergency vehicle: a permission that switches other rules off; an applicability record, not a rule to monitor",
 # how a rider sits on their own machine: the whole duty is the rider's body configuration, which is
 # neither conduct a driving plan can perform nor a fact one turns on (decided 2026-09-29)
 'NRS-484B-770-1': "riding on or astride the seat of a bicycle: the rider's own posture, not conduct a driving plan performs or reacts to",
 'NRS-486-191-1': "riding on the permanent seat of a motorcycle or moped: the rider's own posture",
 'NRS-486-211': "at least one hand on the handlebar: the rider's own posture",
 'NRS-484B-780': "carrying a package that prevents a hand on the handlebars: the rider's own posture",
 'LVMC-11-38-040': "holding to a moving vehicle to be propelled: the rider's own posture",
 'LVMC-11-40-150': "attaching oneself or the machine to a vehicle: the rider's own posture",
 'LVMC-11-40-185-B': "stunts, wheelies and riding on handlebars: the rider's own posture",
 'NRS-484B-770-2': "carrying more persons than a cycle is designed for: how many ride the machine and where they sit, not conduct a driving plan performs or reacts to",
 'NRS-486-181-1': "carrying a passenger on a motorcycle not designed for one: as above",
 'LVMC-11-38-010': "riding on the permanent seat of a motorcycle, and a passenger only on a firmly attached seat: the rider's own posture",
 'LVMC-11-38-020': "carrying a passenger on a two- or three-wheeled motor vehicle without a double seat or sidecar: how many ride the machine and where they sit",
 'LVMC-11-40-090': "riding astride the seat of a bicycle, electric bicycle or electric scooter, and no more persons than it is designed for: the rider's own posture",
 'LVMC-11-40-160': "carrying a package that prevents a hand on the handlebars: the rider's own posture",
 'NRS-484B-773': "attaching oneself or the machine to a vehicle: the rider's own posture",
 # outside the operational design domain, ordinary urban Las Vegas driving: the law is triggered by
 # a rare actor or event, or needs a road the valley does not have; evidence in
 # LONGTAIL_ENCOUNTER_RATES_2026-10-12.md (decided 2026-10-13)
 'NRS-484B-703-1': "outside the ODD: triggered by a funeral procession",
 'NRS-484B-707-1': "outside the ODD: triggered by a funeral procession",
 'NRS-484B-707-2': "outside the ODD: triggered by a funeral procession",
 'LVMC-11-22-150-A': "outside the ODD: triggered by an ice-cream truck with its signal arm out",
 'LVMC-11-22-150-B': "outside the ODD: triggered by an ice-cream truck with its signal arm out",
 'LVMC-11-12-090': "outside the ODD: triggered by a horse ridden or drawing a vehicle",
 'NRS-484B-787-2a': "outside the ODD: a personal delivery device's duty; deployment confined to the UNLV area",
 'NRS-484B-787-2b': "outside the ODD: a personal delivery device's duty; deployment confined to the UNLV area",
 'NRS-484B-787-2c': "outside the ODD: a personal delivery device's duty; deployment confined to the UNLV area",
 'NRS-484B-790-2a': "outside the ODD: a mobile carrying device's duty; no deployment found in the valley",
 'NRS-484B-790-2b': "outside the ODD: a mobile carrying device's duty; no deployment found in the valley",
 'NRS-484B-790-2c': "outside the ODD: a mobile carrying device's duty; no deployment found in the valley",
 'NRS-484B-637-2b': "outside the ODD: a low-speed vehicle's duty; golf carts only in approved developments",
 'NRS-484B-553-1': "outside the ODD: triggered by a train approaching a grade crossing",
 'NRS-484B-553-2': "outside the ODD: triggered by a crossing gate closed or moving",
 'NRS-484B-560-6': "outside the ODD: triggered by tracks not clear of a train",
 'LVMC-11-30-080': "outside the ODD: triggered by a crossing gate closed or moving",
 'NRS-484B-120': "outside the ODD: canyons and mountain highways, a road the valley does not have",
 'NRS-484B-630-1': "outside the ODD: a two-lane rural highway with turnouts, a road the valley does not have",
 # ego scope: the system under test is a vehicle driver; a law binding only a skateboard or moped
 # rider judges a road user whose conduct is not under test (decided 2026-10-13)
 'LVMC-11-22-130-A': "ego scope: binds a rider of a coaster, skates, scooter or skateboard",
 'LVMC-11-22-130-B': "ego scope: binds a rider of a coaster, skates, scooter or skateboard",
 'LVMC-11-22-130-C': "ego scope: binds a rider of a coaster, skates, scooter or skateboard",
 'NRS-486-351-4': "ego scope: binds a moped rider",
 # conduct of any person outside the driving task; the line leaves whole rather than by a scope edit (decided 2026-12-08)
 'LVMC-11-16-090-A': "aiding or abetting a speed contest or exhibition is conduct of any person, not of a road user driving; the operator drops the whole line, its duty to engage in no speed contest with it",
 # a niche restriction that never binds the vehicle driver this corpus judges (decided 2026-12-08)
 'LVMC-11-22-120-B': "its only duty obeys a sign restricting motor-driven cycles, bicycles and other nonmotorized traffic: the motor-driven-cycle restriction has no sign code (the operator rejected that gap as niche), and the rest restricts only road users who are not drivers, so it never applies to the vehicle driver; the operator drops the whole line as niche",
 'LVMC-11-52-180-C': "its only duty limits a vehicle parked in an alley to thirty minutes in any one-hour period, a sliding cumulative parking time in an alley; the operator drops the whole line as niche",
}

# Words removed from a corpus line because they name an item outside the operational design domain,
# or, by a separate operator decision for one line, a penalty sentence or a distinction the operator
# leaves out rather than add an atom for it, that the rest of the line does not need; the line stays. Each edit is (the words removed, the reason),
# or a list of them removed in order, applied by make_laws.py and recorded on the line as `scope_edit` in laws_meta.jsonl; the corpus
# README lists them. The unedited text stays in sources/ and in git (commit 300f115) (decided 2026-10-13).
SCOPE_EDITS = {
 'LVMC-11-22-100': ("horse or ", "a ridden horse is outside the ODD; the duty to drive no vehicle over newly laid pavement stays"),
 'NRS-484B-117-1': ("Except as otherwise provided in subsection 2, ", "the exception of subsection 2 (three-wheeled electric vehicles operated as an emergency vehicle, by a law-enforcement officer or by a security guard) is a rare actor outside the ODD; subsection 2 is no longer appended and the duty of subsection 1 not to drive on a sidewalk stays"),
 'LVMC-11-12-080-A': (" The provisions of this Section shall not apply to funeral processions.", "a funeral procession is outside the ODD; the following duty stays"),
 'LVMC-11-12-080-B': (" The provisions of this Section shall not apply to funeral processions.", "a funeral procession is outside the ODD; the duty to leave space for an overtaking vehicle stays"),
 'LVMC-11-22-120-B': (", horse-drawn vehicles", "a horse-drawn vehicle is outside the ODD; the duty to obey the posted restriction on motor-driven cycles, bicycles and other nonmotorized traffic stays"),
 'NRS-484B-290': (" A person who violates this section is guilty of a civil infraction punishable pursuant to NRS 484A.703 to 484A.705, inclusive.", "a separate operator decision for this line, not a general rule of removing penalty sentences: NRS 484B.283(1) and 484B.287(1) cite NRS 484B.290, so its driving duty must stay in the corpus, and the sentence's citation of the penalties of NRS 484A.703 to 484A.705 (no corpus line) would be an unresolved penalty reference that sends the line to unresolvable.jsonl; the section is one undivided paragraph, so this sentence alone is removed and the duty stays whole. Lines with such a penalty reference otherwise stay unresolvable (NRS-484B-327-2, NRS-484B-550-1) (decided 2026-11-18)"),
 'LVMC-11-16-020': (" Such prima facie limit also shall apply when in any school zone which is adjacent to the grounds of any school that are not separated from the street or highway by a fence, gate or any other physical barrier, while such grounds are in use by children.", "the school zone beside school grounds that no fence, gate or barrier separates from the street, while children use them, would need the grounds as a region with their barriers and their use, which the operator chose not to add (decided 2026-12-08); the fifteen-mile-per-hour limit in a school zone during school hours and on the grounds or parking lots at all times stays"),
 'LVMC-11-30-130': (" or any confused or incapacitated person", "a confused or incapacitated person would need a road-user class for a pedestrian's mental or physical state, which the operator chose not to add (decided 2026-12-08); due care to avoid colliding with any pedestrian, the warning by horn and proper precaution upon observing a child on the roadway stay"),
 'LVMC-11-52-110': (", locking the ignition, removing the key", "a locked ignition and a removed key would need an atom for the ignition lock, which the operator chose not to add (decided 2026-12-08); stopping the engine, effectively setting the brake and, on a grade, turning the front wheels to the curb or side of the highway stay"),
 'LVMC-11-40-080': (", except where such person dismounts from the bicycle, electric bicycle, or electric scooter to make any such turn, in which event such person shall then obey the regulations applicable to pedestrians", "a rider who dismounts to make the turn no longer operates the bicycle, electric bicycle or electric scooter the duty binds, so the exception adds little, and telling a mounted rider from a dismounted one would need an atom the operator chose not to add (decided 2026-12-10); the duty of a person operating one of them to obey a sign prohibiting a right turn, left turn or U-turn stays"),
 'LVMC-11-52-305-A': ("recreational vehicle, ", "a recreational vehicle has no road-user class and no planned source classifies one, so the operator leaves the class out (decided 2026-12-10), as for the ridden horse and the horse-drawn vehicle; the restriction on a commercial vehicle, a trailer and a combination of vehicle and trailer of the stated length or weight, and its exceptions, stay"),
 'NRS-484B-327-2': [("marked, ", "a marking that closes a highway has no atom and no planned source records one (decided 2026-12-13); the highway signed or barricaded as closed stays"),
                     (" A person who violates any provision of this subsection may be subject to any additional penalty set forth in NRS 484B.130 or 484B.135.", "a penalty sentence citing penalties that are no corpus line, as for NRS 484B.290 (decided 2026-12-13); the duty not to pass over a closed highway stays")],
 'NRS-484D-220-1': (" meeting the requirements of NRS 484D.110", "the headlamp count and mounting height a vehicle is equipped with: equipment legality, not conduct, as the lines EXCLUDED for equipment legality (decided 2026-12-13); the duty to display a lighted headlamp stays"),
 'NRS-486-251-1': (" as respectively required pursuant to NRS 486.011 to 486.381, inclusive", "the lamps a motorcycle or moped is equipped with: equipment legality, not conduct, as the lines EXCLUDED for equipment legality (decided 2026-12-13); the duty to display lighted lamps at the stated times stays"),
}
# The definition of "traffic incident" (NRS 484B.607(3)) is appended to each of the four lines of 484B.607(1); the
# same edits apply to each (decided 2026-12-13). The listed cases that the ontology carries stay.
_EQUIPMENT_REASON = "a permit or equipment standard of the lamps another vehicle carries: equipment legality, not conduct, as the lines EXCLUDED for equipment legality; the approaching driver sees the lamp's colour and mode (decided 2026-12-13)"
_TRAFFIC_INCIDENT_EDITS = [
 (" any vehicle, person, condition or other traffic hazard which is located on or near a roadway and which poses a danger to the flow of traffic or to a person involved in, responding to or assisting with the traffic hazard. The term includes, without limitation",
  "the general clause, a hazard that 'poses a danger', is a judgement no atom decides, and 'without limitation' leaves the list open; the listed cases stay"),
 (" meeting the requirements of NRS 484B.748", _EQUIPMENT_REASON),
 (" meeting the requirements of NRS 484D.475", _EQUIPMENT_REASON),
 ("(c) An authorized vehicle used by the Department of Transportation which is stopped or moving at a speed slower than the normal flow of traffic and which is making use of flashing amber warning lights meeting the requirements of subsection 1 of NRS 484D.185 or lamps that emit nonflashing blue light meeting the requirements of NRS 484D.200; (d) A vehicle, owned or operated by a person who contracts with the Department of Transportation to provide aid to motorists or to mitigate traffic incidents, which is stopped or moving at a speed slower than the normal flow of traffic and making use of lamps that emit nonflashing blue light meeting the requirements of NRS 484D.200; ",
  "vehicles told apart by their owner or a contract (the Department of Transportation and its contractors), which no atom observes; their flashing-amber case stays under (h)"),
 (" meeting the requirements of NRS 484D.195", _EQUIPMENT_REASON),
 ("(f) An authorized vehicle of a local governmental agency which is stopped or moving at a speed slower than the normal flow of traffic and is making use of flashing amber warning lights meeting the requirements of NRS 484D.185 or lamps that emit nonflashing blue light meeting the requirements of NRS 484D.200; (g) A vehicle, owned or operated by a person who contracts with a local governmental agency to provide aid to motorists or to mitigate traffic incidents, which is stopped or moving at a speed slower than the normal flow of traffic and making use of lamps that emit nonflashing blue light meeting the requirements of NRS 484D.200; ",
  "vehicles told apart by their owner or a contract (a local governmental agency and its contractors), which no atom observes; their flashing-amber case stays under (h)"),
 (" meeting the requirements of NRS 484D.185", _EQUIPMENT_REASON),
 ("(i) A crash scene; ", "the scene of a crash has no atom; a stalled vehicle and debris stay"),
 ("; or (l) A person who is out of his or her vehicle attending to a repair of the vehicle", "a person out of a vehicle to repair it is a purpose and a rare case"),
 ("; (k) Debris on the roadway", "debris lying on the roadway, as against beside it, needs an overlap of two regions that no atom carries; the operator leaves the item out (decided 2026-12-15)"),
]
for _i in ('NRS-484B-607-1a', 'NRS-484B-607-1b', 'NRS-484B-607-1c', 'NRS-484B-607-1d'):
    SCOPE_EDITS[_i] = _TRAFFIC_INCIDENT_EDITS

# Lines whose EVERY duty rests on a signal no planned source observes, so no verdict about them can
# be founded. Neither source carries sound: CARLA has no audio and no horn on carla.Vehicle (its
# VehicleLightState.Special1/Special2 are light flags reserved for sirens), and the real-video logs
# ship cameras and lidar and no microphone. A line that merely CONTAINS such a duty beside an
# observable one stays in the corpus and carries a residue instead.
UNOBSERVABLE = {
 'NRS-484B-270-5b': "the whole duty is an audible warning with the horn; no planned source carries sound",
 'NRS-484B-280-1b': "the whole duty is an audible warning with the horn; no planned source carries sound",
 'NRS-484D-400-2': "both limbs are the horn -- sounding it when necessary and not otherwise; no planned source carries sound",
 'NRS-484D-285-1': "the conduct judged is use of a compression brake, whose statutory test is that it is audible",
 'LVMC-11-22-055': "the conduct judged is use of an engine compression brake, a noise; its exception is a muffler meeting noise emission standards",
 'LVMC-11-28-050': "both duties are the horn -- sounding it when necessary and not otherwise, and carrying one audible at two hundred feet; no planned source carries sound",
 'LVMC-11-28-060': "every duty is a siren, whistle or bell fitted to a vehicle (equipment, not conduct) or sounded, which is audible; no planned source carries sound (decided 2026-12-08)",
 'NRS-484D-400-5': "every duty is a siren, whistle or bell fitted to an authorized emergency vehicle (equipment, not conduct) or the siren sounded, which is audible, and its warning lamps are a permission; no planned source carries sound. It leaves with its partner LVMC-11-28-060, which states the same obligation (decided 2026-12-08)",
}

# unresolved marks that block the trigger or the obligation itself (not a peripheral exception or a penalty)
BLOCKING = {
 'NRS-484B-307-11': "no criterion for which signal provisions apply at a mid-block signal",
 'NRS-484B-790-3': "no criterion for which pedestrian duties a mobile carrying device inherits",
 'NRS-484B-360-2': "the trip's purpose ('properly a part of a school program') is the trigger",
 'LVMC-11-16-050': "whether the park limit is in force is an administrative determination per park",
 'LVMC-11-41-020': "the permitted streets are a schedule with no sign; the region is the whole rule",
 'LVMC-11-52-030-E': "lawful use of a blue-curb space turns on a permit or plate that is not reliably observable",
 'LVMC-11-60-030-B1': "the exception turns on the purpose of the trip (celebrity tour, nonprofit function)",
 'LVMC-11-68-030': "the Pedestrian Mall boundary is an ordinance exhibit map; the region is the whole rule",
}

# Tier S: the obligation is nothing but a standard of care
TIER_S = set("""NRS-484B-113-1 NRS-484B-127-3 NRS-484B-210-2 NRS-484B-270-1 NRS-484B-270-5a NRS-484B-270-5b NRS-484B-270-7a
NRS-484B-270-7b NRS-484B-280-1a NRS-484B-280-1b NRS-484B-280-1c NRS-484B-293 NRS-484B-310-2 NRS-484B-403-1 NRS-484B-410
NRS-484B-413-1 NRS-484B-600-1a NRS-484B-600-1b NRS-484B-603-1 NRS-484B-607-1b NRS-484B-607-1c NRS-484B-267-2b NRS-484B-267-2c
NRS-484B-623-1 NRS-484B-627-2 NRS-484B-653-1a NRS-484B-707-1 NRS-484B-787-2c NRS-484B-790-2c NRS-484D-400-2
NRS-484B-127-1 LVMC-11-12-090 LVMC-11-22-010 LVMC-11-22-020 LVMC-11-22-150-A LVMC-11-40-130 LVMC-11-40-185-B""".split())

# lines where every matched word is not a judgement standard -> tier C
FALSE_POSITIVE = set("""NRS-484B-110 NRS-484B-223-3a NRS-484B-223-4a NRS-484B-500 NRS-484B-620-2 NRS-484B-703-1 NRS-484B-633-2
NRS-484D-215-1 NRS-484D-215-2 LVMC-11-12-060 LVMC-11-38-040 LVMC-11-22-120-B LVMC-11-27-010-A LVMC-11-18-020
LVMC-11-40-180-B LVMC-11-22-150-B LVMC-11-48-050 LVMC-11-18-030-B LVMC-11-16-110""".split())

def tier(row):
    i = row['id']
    if i in TIER_S: return 'S'
    if i in FALSE_POSITIVE: return 'C'
    return 'Q' if JDG_WORDS.search(row['text']) else 'C'

def bucket(row):
    i = row['id']
    if i in EXCLUDED: return 'excluded'
    if i in UNOBSERVABLE: return 'unobservable'
    if i in BLOCKING: return 'unresolvable'
    return 'judgement' if tier(row) in ('S', 'Q') else 'concrete'
