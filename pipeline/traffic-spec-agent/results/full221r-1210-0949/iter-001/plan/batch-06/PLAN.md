# Plan — batch 06 (NRS 484B.270(1), 484B.297(1)–(2), 484B.307(2)(a)–(6)(a))

No law-local aggregates (`aggregates.jsonl` is empty). No new concepts, parameters, assumptions, intentions, facts or gaps. Every parameter is in the catalogue.

## Readings shared by several nodes

- **"lawfully" said of another road user** (270-1, 307-2a/3a/4a/5a). `lawful` with scope `every`, applied to a road user other than the subject, would range over library rules that read declared intentions (`int.left_turn`, `int.right_turn`, `int.exit`). Core rejects that as a check defect. So I follow the ontology's provision for this case: lawfulness is read through that road user's place and movement, and is disclosed as `observable_reading`/`status`.
  - Reversal signal: a narrower `lawful` scope whose rules read no intentions.
- **"facing the signal"** (all 307 nodes). The head g "faces" the subject where it governs (`dev.governs`) the carrier the subject approaches the intersection through (`st.lane_enters`). Lanes are taken first; another travel-region kind counts only where the subject occupies no lane entering x. Once the subject is inside the intersection, g is the head that governed its approach at its latest entry. The duty is owed through each such carrier.
- **"yield the right-of-way"** (307 yield nodes). I reuse the NRS_484B_253_o1 mapping. The danger of a crash in DEF-NRS-484A-210 is a closest approach within the conflict horizon to below the conflict clearance. Pedestrian parameters apply when the other road user is a pedestrian; vehicle parameters apply otherwise. The subject yields if it is at rest or decelerating at `p.conflict_response_deceleration`.
- **"adjacent crosswalk"**. A crosswalk is tied to x by relation atoms, never by distance: it must be recorded as marking (`st.entrance_of`) the entrance of a carrier that enters x. A crosswalk across a leg that only leaves x (for example, the exit side of a one-way street) marks no entrance and is not read.
  - Reversal signal: a reviewer shows such crosswalks are common in the corpus maps. That would call for an atom relating a crosswalk to the intersection it serves.

## NRS_484B_270_1 — surrogate

The duty is "shall not intentionally interfere with the movement of a person lawfully riding…". The validator requires one obligation span, so the whole phrase is that span, carried by a surrogate operationalization.

- **Interference** is a conflict with a moving bicycle, e-bike or e-scooter rider r. This reuses NRS_484B_270_7a's mapping: `prim.closest_approach_*` with `p.conflict_horizon` and `p.conflict_clearance`.
- **Intent** cannot be observed. It is bounded by the vehicle not responding: it neither halts nor decelerates at `p.conflict_response_deceleration`.
- **"The driver of"** is an `observable_reading` (agency).
- r is quantified inside the obligation, so with no rider present the duty is met.

Reversal signal: the operator rejects non-response as the surrogate for intent.

## NRS_484B_297_1

The duty: a pedestrian on a lane, or on a roadway or shoulder where it occupies no lane, of highway h, off every sidewalk, with a sidewalk on h within `p.sidewalk_reach`, must not move along that carrier.

- "Upon an adjacent highway" is read as the highway's travel regions. The highway's whole width includes the very sidewalk the law sends the pedestrian to; this is disclosed as a narrowing on the obligation span.
- "Except as otherwise provided in subsection 6" composes NRS_484B_297_6_o1 and _o2 as `exception`, `reads: rule`:
  - Each node's whole applicability is the detour situation in which subsection 6 lets the pedestrian onto the highway.
  - The only case o1 declares, `travel_in_bicycle_lane`, is narrower than that permission. That is why the validator's note about reading o1 as a whole is accepted.
  - I did not use `no_effect` (cumulative) for o2: o2 never applies outside o1's situation, so its witnesses could not make this node applicable.

Reversal signal: subsection 6 gains a case covering the whole detour permission. Then `reads: case` would replace `reads: rule`.

## NRS_484B_297_2

The duty: a pedestrian moving along a lane or shoulder of h, with no sidewalk on h within `p.sidewalk_reach`, must move against the designated direction of each carrier it occupies. This reuses LVMC_11_30_100's mapping, and subsection 6 is composed as in 297-1.

"Facing the approaching traffic" is read through the carrier's direction. No traffic need be present, so I did not claim the traffic aggregate; the validator accepted this.

Reversal signal: the selection role insists that the "traffic" term be claimed.

## NRS_484B_307_2a, _3a, _5a_o2 — yield owed to those within at the onset

The applicability has two cases:
- **(A)** the subject is on an approach carrier whose head shows the indication, or
- **(B)** the subject entered x under that indication and has stayed in x since.

The duty is to yield to others (vehicles and pedestrians; for 3a, pedestrians in an adjacent crosswalk and any traffic in x) that were within their region when g's indication rose and have stayed there since.

- "At the time the signal is exhibited" is read at the onset: the clearing traffic the green finds there. 307-4a omits these words, and that contrast is the reason for this reading.
- Those who enter during the green are protected by 484B.253 and 484B.283.
- A green that rose before the recording began protects no one; history before the recording is not counted.
- Branch scenarios separate an entry before the onset from an entry after it.
- In 2a, "unless another device … prohibits … turns" qualifies only the permission. It is a residue with scope `none`.
- In 3a, the "advised that…" sentence is advisory and recorded as a residue.

Reversal signal: the operator reads "at the time … exhibited" as "while exhibited". Then the past-operator condition is dropped and the duty becomes continuous, like 4a_o2.

## NRS_484B_307_4a_o1 / _o2

- **o1.** "May proceed only in the direction indicated" confines the conduct to that direction, so it is a duty. It is judged at the observation the subject leaves x after entering under a turn arrow alone, on `drv.motion.heading_change_since_entry`: left ≥ `p.turn_heading_min`, right ≤ −`p.turn_heading_min`, U-turn ≥ `p.u_turn_heading_min`.
- **o2.** The yield duty, continuous: to pedestrians in an adjacent crosswalk and to traffic within x at the judged observation.

Reversal signal: a gate asks for an `occasion` on the heading-change judgement.

## NRS_484B_307_5a_o1 / _o2

- **o1.** "Must not turn right or left": once the subject has entered under the straight arrow alone, the magnitude of its heading change since entry stays below `p.turn_heading_min`. This is judged while it is in x and when it leaves.
- **o2.** As described for 2a above.

## NRS_484B_307_6a

A vehicle that has stayed on an approach carrier since the head governing it showed a steady circular yellow alone must not enter x at an observation where that head shows circular_red. The warning words are recorded as a residue. The red is read on the same head.

Reversal signal: the operator wants a red arrow following a yellow arrow covered here rather than under a yellow-arrow provision.

## For the operator

- 270-1 is a surrogate: its verdicts are evidence of conduct, not a legal finding of intent.
- `lawful` cannot be applied to another road user while the library holds intention-reading rules. Every "lawfully" about another road user in this batch is therefore an `observable_reading`.
- No atom ties a crosswalk to the intersection it serves other than through the entrances it marks. A crosswalk across a one-way leg that only leaves x is therefore outside the adjacent-crosswalk reading in 307-2a, 3a, 4a_o2 and 5a_o2.
