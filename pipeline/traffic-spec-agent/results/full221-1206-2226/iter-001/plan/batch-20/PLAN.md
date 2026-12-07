# Plan — batch 20 (NRS 484B.290, 484B.287(1)(a)–(e), 484B.350(1)(a)–(b))

No new concept, aggregate, assumption, intention, fact or gap. Every concept called was proposed
earlier in this iteration and is reused by its id: `drv.motion.at_rest`,
`drv.motion.moves_along_carrier`, `drv.motion.moves_across_carrier`,
`drv.position.enters_region`, `drv.interaction.in_path_ahead`,
`drv.control.stop_go_signal_operating` and `drv.road.yield_controlled_carrier`. One new parameter
is proposed, `p.pedestrian_encounter_reach`. Every other parameter is proposed again exactly as
the earlier batches proposed it. `aggregates.jsonl` is empty.

## NRS-484B-290 — three nodes

**Decision.** The second sentence sets three obligations joined by "and": "shall yield the
right-of-way", "come to a full stop, if necessary" and "take precautions before proceeding".
They become `NRS_484B_290_o1`, `_o2` and `_o3`, and each segments the whole line. The first
sentence gives the blind person the right-of-way and has no duty of its own. Its words are carried
as conditions on the protected party:
- "A person who is blind … white tipped with red" maps to
  `ru.pedestrian_with_white_cane_or_guide_animal`, under the ontology's reading of the marks of a
  blind pedestrian.
- "has the right-of-way when entering or when on a highway, street or road" maps to
  `rel.occupies` + `st.highway`. Street and road are both highways by definition.
- "of this State" is a residue of scope `none`.

**Two binders.** The protected person is a binder `p` next to the vehicle `s`. The duty is owed
to that person and does not exist without them. A second binder is also needed so that
NRS 484B.287 can tie its exception to the same pedestrian (see below). This departs from the
precedent `LVMC_11_30_140_B`, which quantifies over the blind person.

**Shared applicability.** All three nodes read "approaches or encounters" the same way:
- **Approaches:** `prim.closest_approach_within` with `p.pedestrian_crossing_conflict_horizon`.
- **Encounters:** the gap between the bodies (`rel.surface_gap`) is below
  `p.pedestrian_encounter_reach`. This keeps the duty engaged when both road users stand still.

**What each node requires.**
- **o1:** the vehicle is at rest, or its approach does not bring the two centres within
  `p.pedestrian_crossing_conflict_clearance`. This is the danger of a crash in the right-of-way
  definition, read the same way as the index entry "(a) Yield the right-of-way."
- **o2:** a full stop is owed when "necessary". This standard is operationalized as the person
  lying in the vehicle's path ahead (`drv.interaction.in_path_ahead`) within the encounter reach.
  That is a halt-requiring case, `blind_pedestrian_in_path_ahead`. It depends only on positions,
  so its halt, drive and creep witnesses share one situation.
- **o3:** this node is a **surrogate**, because "precautions" is itself the duty. It requires no
  contact with the person. It also requires that, at the moment the vehicle moves off from rest,
  the person is not in its path within the reach and there is no predicted conflict.

**Reversal signal.**
- If labels treat a vehicle passing close beside a blind pedestrian (not in its path) as failing
  to stop "if necessary", widen o2's necessity to the conflict test of o1.
- If the reviewer rejects `p` as a binder, move it into a quantifier. The 287 exceptions would
  then need a named case instead.

## NRS-484B-287-1a and 1b — pedestrian yields to vehicles

**Elements.**
- "crossing a highway": the pedestrian is on a roadway that lies on the highway, and is moving
  along none of the lanes it overlaps. This reuses the index mapping of LVMC_11_30_070_B and adds
  `st.highway`/`st.on_way` for the word "highway". It is not the bare "occupies roadway" of
  LVMC_11_30_060_A, because a pedestrian walking along the roadway is not crossing it.
- 1a's crosswalk condition reuses `rel.occupies` + `st.crosswalk`.
- 1b's tunnel or overpass condition reuses `rel.occupies` + `st.pedestrian_grade_separation`.
  "has been provided" is read as a `status` observable reading.
- "shall yield" maps to `drv.motion.at_rest`, as in the index.
- "the right-of-way" is a standard. It is operationalized through the closest-approach primitives
  with the pedestrian conflict horizon and clearance.

**Case.** Each node declares the halt-requiring case `conflict_with_vehicle_on_highway`.

**Reversal signal.** If labels count a pedestrian walking along the lane as "crossing", drop the
moves-along condition.

## NRS-484B-287-1c — no crossing between controlled intersections

**Elements.**
- "Between adjacent intersections" uses the ontology's adjacency reading, the same mapping as
  LVMC_11_30_070_A. It adds one thing: a pedestrian on an *unmarked* crosswalk is at an
  intersection, not between two. Without this, the marked-only exception would make
  intersection crossings unlawful.
- "Official traffic-control devices in operation" is read as the devices that control the
  intersection:
  - a signal in its stop-and-go cycle (`drv.control.stop_go_signal_operating`);
  - a stop sign, a yield sign or a flashing-red signal on an entering carrier
    (`drv.road.yield_controlled_carrier`);
  - a flashing-yellow signal head.

  The NRS words say "devices" where the LVMC says "signals", so this list is wider than
  LVMC_11_30_070_A's.
- The obligation "shall not cross at any place" reuses the index mapping.
- "except in a marked crosswalk" is a `meets_duty` exception, read on the crosswalk's `marked`
  attribute.

**Reversal signal.** If labels count an intersection with only warning or regulatory signs as
controlled, widen the device list.

## NRS-484B-287-1d and 1e — diagonal crossing

**"Diagonally".** A pedestrian moves through an intersection on a course that, for every lane
entering it, is neither along that lane nor at right angles to it. This is written with
`moves_along_carrier` and `moves_across_carrier` and the two existing pedestrian angle
tolerances. No new concept is introduced.

**Authorization by devices.** This is read as the pedestrian being inside a marked crosswalk,
since the marking is the device that lays out a diagonal crossing. It is a `status` observable
reading, and in 1d it is a `meets_duty` exception.

**1e obligation.** "In accordance with the devices pertaining to such crossing movements" is read
at the moment the pedestrian enters the diagonal crosswalk (`drv.position.enters_region`). At that
moment, every pedestrian head directing that crosswalk (`dev.governs_crossing`) must show walk, and
every traffic head directing it must show circular_green. This reading is disclosed as a narrowing.

1e re-maps the authorization words with the same atoms instead of composing a case from 1d, so
1e does not have to wait on 1d. Each line's trigger reads its own words.

**Reversal signal.** If labels expect `lawful` compliance with all pedestrian device rules,
replace the 1e obligation with a rule-set operator once those rules are in the library.

## The exception "Except as provided in NRS 484B.290" (all five 287 nodes)

Each node of NRS-484B-290 is handled separately on the reference span:
- **`NRS_484B_290_o1`** is composed `as: exception`, `reads: rule`, with map `{p: s, s: v}`.
  Its whole applicability is the situation where the blind pedestrian holds the right-of-way over
  an approaching driver. There it gives the same right the other way, and the pedestrian's duty to
  yield, or to keep to crossing places, is lifted.
- **`_o2` and `_o3`** are `no_effect`, `disjoint`. Their applicability is o1's word for word, and
  wherever o1 applies this node does not.

**Known limitation.** A blind pedestrian alone, with no vehicle approaching or near, does not
engage o1, so 1c–1e still judge them. Their verdicts in an empty scene are therefore stricter than
the statute's exception.

**Reversal signal.** If this is labelled as wrong, the operator could approve a permission node
for the first sentence of 290. 287 would then read that node's `permits` case instead.

## NRS-484B-350-1a — stop for the school crossing guard

**Elements.**
- "direction or traffic-control signal of a school crossing guard" maps to `dev.human_direction`
  with role `school_crossing_guard` and indication `stop`, governing a travel region the vehicle
  occupies. The guard's hand-held sign is the manually operated signal that DEF-NRS-484A-290
  includes.
- The supplementary definition is carried by the same role value.
- "stop" is the required stop of DEF-NRS-484A-255, which `drv.motion.at_rest` carries.

**Timing.** The words give no place or time for the stop. The duty therefore engages only once
the stop direction has lasted through `p.immediate_stop_window`, and this is disclosed as a
reading.

**Case and purpose.** The node declares the halt case `guard_directs_stop` and the purpose
`device_instruction`.

**Reversal signal.** If labels want the halt before the guard's crosswalk rather than wherever
the direction governs the vehicle, re-plan this as an approach duty (rule 4c), which would require
a recorded entrance mark.

## NRS-484B-350-1b — do not proceed until the highway is clear

**Referent.** Item (b) does not repeat the stop of (a), but "proceed" and "the school crossing
guard" refer to it. The node carries that referent in full: the vehicle halted while a guard's
stop direction governed its region, and it has stayed in guard-governed regions since (`since`).
It is not composed from `NRS_484B_350_1a`, because the words require that the halt happened, not
compliance with (a).

**Obligation.** The vehicle stays at rest while any pedestrian overlaps the highway that region
lies on. This includes the guard, where the source tracks the guard as a pedestrian.
- "the highway" keeps its defined whole width, sidewalks included, as rule 0c requires.
- "all persons" is read as persons on foot.

**Case.** The node declares the halt case `persons_on_highway_after_guard_stop`.

**Reversal signal.** If labels let the vehicle go while persons remain on the sidewalk, the
operator may approve narrowing "the highway" to its roadway.

## For the operator

- **Sidewalks in 350(1)(b).** Under rule 0c, "the highway" in NRS 484B.350(1)(b) includes
  sidewalks, so a pedestrian on the sidewalk keeps the vehicle at rest. Decide whether a roadway
  reading is approved for this word in this law.
- **Blind pedestrian with no vehicle near.** The exception in NRS 484B.287(1) is carried through
  the driver's duty in NRS_484B_290_o1, so a blind pedestrian with no vehicle near is still judged
  by 287(1)(c)–(e). A corpus convention would close this: either a permission node for a line
  that also sets duties, or reading a right-of-way grant as a `permits` case.
- **New parameter `p.pedestrian_encounter_reach`.** It is proposed to bound both "encounters" and
  the "if necessary" of the full stop in NRS 484B.290.
