# Plan — batch 04

No law-local aggregates (`aggregates.jsonl` is empty). No gaps. No new concepts: the proposed
`drv.interaction.draws_ahead_from_behind` (from an earlier batch of this iteration) is reused by id.

## NRS_484B_300_1 — obedience to devices

**Decision.** One node. "to disobey" is the obligation span. Its element ties a device's
instruction to the travel regions the device governs and the subject occupies. The words "the
instructions of any official traffic-control device placed in accordance with …" are carried by the
rule-set operator `lawful(purpose device_instruction, s)`: they name no rule, but the body of rules
that state a governing device's instruction. The node declares no purpose itself, so it does not sit
inside the scope it reads. The subject ("any driver") is the admitted vehicle aggregate. The
justification quotes the driver definition ("drives or is in actual physical control of a
vehicle"), and the agency reading is disclosed. "unless at the time otherwise directed by a police
officer" is a `lifts_duty` exception: a police officer's direction governing the subject's region.
"Otherwise" is read as the officer directing at all. Where the officer's indication agrees with the
device, lifting the device duty changes no conduct required of the subject.

**The reference "Except as otherwise provided in NRS 484B.307" is decided node by node:**
- Three cases provide otherwise and are composed as `exception` reading the case:
  - (8)(c) `turn_on_red_after_stop`
  - (8)(d) `proceed_on_unchanging_red`
  - (9)(b) `proceed_on_unchanging_red_arrow`
- The pedestrian nodes (2)(b), (4)(b), (8)(b) and (9)(c) are `no_effect` disjoint: a pedestrian is no vehicle.
- Every other 307 node is `no_effect` cumulative. Each states a device instruction itself, which this node reads, and relieves none.
- (12)(a) is a permission and cannot be violated. Its `_broken` witness uses the nearest trace, which leaves its case.
- NRS-484B-307-11 has no node in the library, so nothing is disposed for it.

**Reversal signal.** The gate refuses an obligation read wholly through `lawful`, or a later library
shows a 307 case that relieves the red/arrow duty beyond the three composed.

## NRS_484B_363_4 — no overtaking in a school zone

**Decision.** One node.
- **Obligation.** "overtake and pass" maps to `drv.interaction.draws_ahead_from_behind` (s draws ahead of b).
- **The other vehicle.** b is quantified, not a binder: of the vehicle aggregate, moving (not `drv.motion.at_rest`) and heading the same way (`rel.same_direction`).
- **The zone.** The zone and the exceptions reuse the mapping of NRS_484B_363_3 / 363_4. The zone is the travel region a school or school_crossing zone sign governs.
- **Exceptions (a), (b) and the class-hours clause of (c)** are the catalogued assumptions `asm.school_session_day`, `asm.school_operation_half_hour_period` and `asm.pupils_in_class_hours`.
- **Beacon exceptions.** "Operational" beacon is a status reading through the beacon's presence. (c) is beacons governing the zone, all not flashing. (d) is no beacon governing the zone, and `prim.conditions_hold` false for the designating sign.
- **Supplementary (9)** defines exactly what `dev.speed_limit_beacon` denotes.

**Different mapping from the index.** The earlier record mapped the obligation to
`drv.interaction.passes_from_behind`. That concept is now fenced, so the successor event concept
replaces it.

**Reversal signal.** The gate refuses a non-act event concept without `occasion`, or
`draws_ahead_from_behind` is not accepted.

## NRS_484B_450_1g — no halting within 30 feet of a roadside signal

**Decision.** One node, purpose `standing_or_parking`.
- **Obligation.** "stop" takes DEF-NRS-484A-260 (the "when prohibited" definition, so any halting). Standing and parking are kinds of halt, so the duty is: not at rest.
- **Exceptions.** Each is `meets_duty`, and each reuses the sibling NRS 484B.450 mappings:
  - Conflict with other traffic: path-ahead queue gap or closest approach, per the ontology's conflict reading.
  - "in compliance with law": `required_by(halt, s)`.
  - Police officer: a stop direction governing the subject's region.
  - Device: halted at the stopping place under a stop sign or a red/flashing-red head, or a railway signal or gate active.
- **Place.** The index mapping is reused. The approach carrier is governed by the head (or enters an intersection the head governs). The head's position is ahead along the carrier's direction, and the along-direction distance less half the body length is within the literal 30 ft.

**Different mapping from the index.** "located at the side of a highway" now maps to `dev.mounting`
(roadside) plus the carrier lying on a highway. The earlier record used `dev.traffic_signal`, which
does not carry mounting. The new atom matches the reading of LVMC_11_52_130_A13.

**Reversal signal.** A labelled recording where a far-side head makes the "approach" distance
measured to the head wrong.

## NRS_484B_560_7b_o1 / _o2 — devices and police at a railroad crossing

**Decision.** Two nodes, because the two objects of "fail to obey" are two duties.
- **o1** carries "(b) To fail to obey" with a device-governance element. "an official traffic-control device" carries `lawful(purpose device_instruction, s)`.
- **o2** carries "or the directions of a police officer" as its obligation; the shared verb is the sibling span. Obeying is read for the stop indication only: at rest once the stop direction has held for `p.immediate_stop_window`. This is the same pattern as NRS_484B_350_1a. Proceed, slow and turn impose no check (disclosed narrowing). o2 declares the `requires` case `officer_directs_stop` with its halt, drive and creep witnesses.
- **"at a railroad crossing"** is a crossing of kind railroad (DEF-NRS-484A-200 excludes streetcars). The subject is on the crossing, or its body is within the catalogued `p.crossing_queue_reach`.

**Reversal signal.** A labelled case where an officer's proceed indication is disobeyed at a
crossing. That would require a motion check for proceed.

## NRS_486_351_2 — no lane sharing by motorcycles, mopeds, trimobiles

**Decision.** One node.
- **Subject.** The three admitted DEF-NRS-486 aggregates.
- **Obligation.** For every other vehicle sharing a lane with the subject: no `drv.interaction.draws_ahead_from_behind`, and no `drv.interaction.abreast` (lateral gap bound `p.in_lane_abreast_lateral_gap`).
- **The exception, subsection (3).** Both road users are motorcycles or mopeds. `fact.consent_to_travel_abreast` is declared in both directions (the consent "of the drivers"). No third road user on that lane is abreast of either, so the rank is at most the literal two.
- **"Except as provided in subsection 3,"** is a residue of scope none. It only announces the appended subsection, whose spans carry the exception.

**Different mapping from the index.** `passes_from_behind` is replaced by
`draws_ahead_from_behind`, because the former is fenced.

**Reversal signal.** A labelled recording of filtering beside a stationary car in one lane being
judged lawful.

## For the operator

- NRS 484B.300(1) and NRS 484B.560(7)(b) o1 read `lawful` with scope `device_instruction`. Their verdicts are only as complete as the set of rules declaring that purpose, and are unknown where the scope is declared incomplete.
- NRS 484B.300(1) composes the 307(8)(c), (8)(d) and (9)(b) cases as whole-duty exceptions. During such a turn or proceed, other device instructions are not checked by this node; they still bind through their own rules.
- NRS-484B-307-11 is cited by NRS 484B.300(1) but has no node; if one is planned later, this node's reference must dispose of it.
