# Plan — batch 23 (NRS 484B.307 subsections 4(b), 5(a), 6(a), 7(a), 8(a)–8(d))

Twelve nodes and one new concept, `drv.position.halted_short_of_entrance_mark`. The validator accepts all of them. `aggregates.jsonl` is empty because no law-local aggregate was needed.

**drv.position.halted_short_of_entrance_mark (concept).**
- **Decision:** A new formula concept. It says that the subject is at rest at the stopping place of its approach through carrier c into intersection x. The stopping place is either a stop line or crosswalk that the source records as marking c's entrance, or, where none is recorded, the edge of x. The place must lie ahead along c's designated direction, and the subject must be within `stop_point_tolerance` of it.
- **Reason:** Paragraphs (a), (c) and (d) of subsection 8 all need the same act, "stop before the crosswalk / sign or marking / intersection". Paragraphs (c) and (d) need the act itself, not "compliance with (a)". Paragraph (d)'s riders (bicycles, scooters) are not in (a)'s vehicle aggregate, so a compliance composition would be vacuously true for them.
- **Would reverse it:** an accepted library concept that already denotes a halt at an entrance mark through `st.entrance_of`.

**NRS_484B_307_4b and NRS_484B_307_8b (pedestrians facing a green turn arrow alone / a steady red alone).**
- **Decision:** The pedestrian must not newly enter a crosswalk that the facing head directs (`dev.governs_crossing`). The duty is lifted when a pedestrian signal head directing the same crosswalk shows walk, or flashing don't-walk with a countdown.
- **How the NRS 484B.283(1)(d) reference is handled:** The six nodes of that reference are disposed of by `no_effect` entries:
  - 1d1 and 1d2 are `disjoint`, because they apply only where this duty is lifted.
  - 1d3_o1/o2 and 1d4_o1/o2 are `cumulative`, because they forbid the same entry.
  - The permitting indications are carried in atoms on the exception span.
- **Reason:**
  - A `definition` reference was refused because the words require 283's rule to apply.
  - Composing 1d1 as an exception does not fit, because its binders pair a vehicle with the pedestrian.
  - "Enter the highway" is read as entering the crosswalk the head directs (a `reading` narrowing). The highway includes the sidewalk the pedestrian stands on, and only at a directed crossing does the pedestrian face a head.
- **Would reverse it:**
  - A 283 node with a pedestrian-only permission case. That would become an `exception` composition with `reads: "case"`.
  - Or a ruling that a mid-block roadway entry is also "entering the highway".

**NRS_484B_307_5a_o1 (green straight-through arrow alone: no turn).**
- **Decision:** Judged when the subject leaves x after entering from a carrier whose governing head showed the straight arrow alone at entry. Compliant only if the absolute heading change since entry stays below `p.turn_heading_min`.
- **Reason:** A turn can only be recognised once it is complete. Reading the signal at entry ties the duty to the arrow the vehicle actually faced.
- **Would reverse it:** a library concept for "movement made through an intersection" that classifies straight, left, right and U-turn directly.

**NRS_484B_307_5a_o2 (green straight arrow: yield to vehicles and pedestrians lawfully within).**
- **Decision:**
  - "Yield" is read through DEF-NRS-484A-210: a conflicting closest approach, with vehicle or pedestrian horizon and clearance.
  - Yielding is met when the subject is at rest or decelerating by at least `p.conflict_response_deceleration`.
  - "Lawfully" is `lawful`, with scope purpose `device_instruction`, on the quantified other road user.
- **Reason:** This follows the accepted reading of 2(a). Device instructions are the rules that make a road user's presence in the intersection lawful.
- **Would reverse it:** a rule in the library reading a declared intention under `device_instruction`, which would make `lawful` over another road user a defect.

**NRS_484B_307_6a (steady yellow alone: do not enter on the red that follows).**
- **Decision:** Applies when the governing head shows red, the red directly followed a yellow-alone display, and the subject was on c while that yellow showed. Violated when the subject enters x during the red.
- **Reason:** The warning clause fixes which red is meant. The warning itself requires no conduct.
- **Would reverse it:** a reading that 6(a) also governs entry during the yellow itself.

**NRS_484B_307_7a_o1 / o2 / o3 (flashing yellow turn arrow).**
- **o1, decision:** Two checks.
  - At leave: the movement matches the arrow's direction, or a movement allowed by another indication shown at the same entry.
  - At entry: "cautiously" means no conflicting closest approach (an operationalization under the traffic-conflict convention, not a surrogate).
- **o1, reason:** Each requirement is checked where it is observable.
- **o2 and o3, decision:** The two yield duties are split by their objects: pedestrians in the intersection or an adjacent crosswalk, and other traffic in the intersection. Each uses `lawful` as in 5a_o2.
- **o2 and o3, reason:** The objects, places and conflict parameters differ.
- **Would reverse it:** a ruling that caution also bounds entry speed.

**NRS_484B_307_8a_o1 (steady red alone: stop before the crosswalk, line or intersection).**
- **Decision:** An event-anchored search.
  - **Event:** each entry into a crosswalk marking c, or into x, made under red alone.
  - **Search window:** runs back to the approach start (the last observation on c outside the stopping zone upstream) or to the previous identical event. Nothing else ends it.
  - **Places:** tried in the order the words give them (a `reading` narrowing).
  - **Multiple carriers:** the duty is owed through every carrier the subject occupies.
  - **Recording starts mid-approach:** the search decides from what the recording holds.
- **Reason:** A stop at the stop line, followed by entering the crosswalk and then x, must count once. A rolling entry must not.
- **Would reverse it:** an accepted rule for the same act with a different history bound.

**NRS_484B_307_8a_o2 (remain stopped or standing until the green).**
- **Decision:** Applies after the halt on the current red, until a green is shown. The subject must be at rest.
- **Exceptions:** paragraphs (c) and (d) are composed as `exception` compositions reading the cases `turn_on_red_after_stop` (of 8c) and `proceed_on_unchanging_red` (of 8d).
- **Witnesses:** halt, drive and creep scenarios.
- **Reason:** The words "except as otherwise provided in paragraphs (c) and (d)" name exactly those permissions.
- **Would reverse it:** a ruling that "standing" also covers a parked vehicle that never made the paragraph (a) stop.

**NRS_484B_307_8c (turn on red after stopping; yield).**
- **Decision:** Applies to a subject on red alone that has halted at its stopping place since the red began, and then takes one of two alternatives:
  - **(A)** a right turn from the rightmost lane, where every other highway at x is two-directional (DEF-NRS-484B-073: undivided, with opposed carriers) or one-way to the right;
  - **(B)** a left turn from lane ordinal 1 of a one-way road, where every intersecting highway is one-way to the left.

  "For a right/left turn" is read through the turn made (an `observable_reading`, purpose). The subject yields to pedestrians and other traffic that are moving under a proceed indication of the signal at x. The node carries the permits case `turn_on_red_after_stop`.
- **Reason:**
  - A case may not read a rule-set operator, so "proceeding as directed by the signal" is read from device atoms, not from `lawful`.
  - No intention is declared anywhere in the batch.
- **Would reverse it:** an accepted library practice of carrying the turn purpose as a declared intention.

**NRS_484B_307_8d (motorcycles, mopeds, trimobiles, bicycles, e-bicycles and e-scooters may proceed on an unchanging red).**
- **Decision:** A permission node with the case `proceed_on_unchanging_red`. Its conditions are:
  - the subject halted at its stopping place;
  - the governing head stayed red-alone the whole time;
  - green onsets on the intersecting way's heads reached the literal count;
  - no `no_left_turn` / `no_right_turn` sign whose conditions hold forbids the turn made;
  - the subject yields as in 8c.

  The cause of the signal not changing (malfunction or failure to detect) is a `residue` with scope none. It is read through the outcome it explains, the unchanging red.
- **Reason:** The cause cannot be observed. The ontology reads such words through the indication held.
- **Would reverse it:** a source that records detector state.

## For the operator

- **8d, cycle counting:** A "complete cycle" is counted as one onset of a green indication on heads that govern carriers of the intersecting way. The validator refused that as a narrowing on a condition span, so it now sits in the element justification and the applicability. If your signal sources record phase or cycle boundaries, a direct cycle count would be more faithful.
- **8c, intersecting highways:** Where more than one highway other than the subject's meets at x, the node requires *every* one of them to meet the two-directional / one-way condition. The validator refused that as a narrowing, so it is carried in the applicability.
- **4b and 8b, NRS 484B.283(1)(d):** The six nodes are disposed of as `no_effect`. Mappings: 1d1 maps `p→s` (its other binder is a vehicle), and 1d2, 1d3_o1/o2 and 1d4_o1/o2 map `s→s`. The reasons are `disjoint` for 1d1 and 1d2 and `cumulative` for the rest. Please check the binder mappings against those nodes.
- **4b and 8b, scope of "enter the highway":** These nodes judge only crosswalk entries at a crossing that a traffic signal head directs, per the record of `dev.governs_crossing`. A scene whose source records no head-to-crosswalk direction gives `unknown` or `not_applicable`, never `violated`.
- **8d, trimobile class:** `ru.trimobile` is used because no posted definition applies. The other five classes are admitted aggregates.
- **Purpose-witness setup:** In every node, the `purpose_device_instruction_off` witness is built as "the head governs only the neighbouring lane (or directs no crosswalk)". It flips only the device relation and keeps the conduct the same.
