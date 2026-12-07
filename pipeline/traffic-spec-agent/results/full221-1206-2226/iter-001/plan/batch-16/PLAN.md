# Batch 16: plan

This batch has 12 nodes for 8 laws. There are no law-local aggregates (`aggregates.jsonl` is empty) and no new concept records. Every node uses only concepts that are already catalogued or were proposed earlier in this iteration. The validator accepts all 12 nodes.

## Nodes

**NRS_484B_223_4a.** Applies when the vehicle's footprint is on a lane of kind `st.turn_lane` (side right) and neither side neighbour of the same direction (`st.lane_adjacency`) is also a right turn lane. That second check is how "single" is read. The obligation span is "must: (a) Be driven" and the place is "in the right turn lane". The words "only for the purpose of making a right turn" describe the subject's own plan to turn, so they are carried by a new declared intention, `int.right_turn`, on the turn lane. It sits on a `meets_duty` exception: the node is compliant where the intention is declared true, violated where it is declared false, and unknown where it is absent.
- *Why not conduct:* reading the purpose from conduct (a later right turn) would need a look-ahead. The ontology sends a subject's turning intention to a declared intention.
- *Reversal signal:* if the operator rules that "purpose" here must be read from conduct, the exception becomes a turn concept read on leaving the lane.

**NRS_484B_223_4b.** The obligation span is the whole of "must: (b) While being driven in the right turn lane, not travel through an intersection". It can't be split, because "must" sits before the condition. The node is judged when the vehicle leaves an intersection x (`drv.position.leaves_region`), where it entered x from the single right turn lane l and l enters x (`st.lane_enters`). The vehicle travelled through x if the magnitude of its heading change since entry (`drv.motion.heading_change_since_entry`) is below `p.turn_heading_min`.
- *Reversal signal:* a labelled recording where a left turn from the right turn lane is judged a violation of (b) rather than (a). That would make "through" mean "not a right turn".

**NRS_484B_227_1_o1 and NRS_484B_227_1_o2.** The line has two obligations: "must be driven only upon the right-hand roadway", and "must not be driven over, across or within any dividing space … or make any left turn, semicircular turn or U-turn".
- *Divided highway:* read from its definition (DEF-NRS-484A-070) as a highway with a `st.median_or_divider` and two distinct roadways on it (`st.on_way`).
- *o1 (right-hand roadway):* read as never moving against the designated direction of a lane or roadway of that highway that the vehicle occupies (`drv.motion.moves_against_carrier`). On a divided highway, the right-hand roadway is the one whose direction is the vehicle's.
- *o2 (dividing section and turns):* read as either the footprint on the median, or, while moving, a heading turned left of the carrier's direction beyond `p.following_heading_tolerance` or opposed to it.
  - The turn is measured against the road's own direction, not as a heading change over a window, so a bend of the highway is not a turn. No turn concept was proposed for this, because the comparison is a one-observation state.
- *Exception:* "except through an opening … or at a crossover or intersection" (`meets_duty`) is carried in both nodes. A vehicle at an opening or intersection crosses or joins the other roadway there.
- *Reversal signals:*
  - A reviewer ruling that the exception qualifies only the "must not" clause would drop it from o1.
  - A manoeuvre concept for turns, if one gets accepted, would replace the heading comparison.

**NRS_484B_250_4_o1.** The stop at an inoperative signal. Applies when the vehicle enters x through a carrier c, and every traffic signal head governing x or c is `dev.inoperative` (at least one exists), read at the entry.
- *Search and place:* the duty is a rule-4c approach search, following the ontology's approach convention. The place is the stop line, else the crosswalk, else the entrance end of c. The search runs back from the entry and ends at the approach start or at the previous entry; the recording's start does not end it. The obligation spells out what makes the duty owed through every carrier, and when missing evidence makes it unknown.
- *Point with a view:* "the point nearest the intersection where the driver has a view of approaching traffic on the through highway" is read as the entrance end of c. An inoperative signal designates no through highway, so the words fix the place only.
- *History boundary:* the scenario expects violated, because the recording shows the entry without a halt. The validator refuses an unknown witness that masks no atom.
- *Reversal signal:* if the gate rules a recording that starts inside the stopping zone is unknown, it would need a masked atom, which no such trace has.

**NRS_484B_250_4_o2.** The yield after the stop. Same trigger and condition as o1, plus "After making such a stop". That is carried in full as the act the words require: a halt (`drv.motion.at_rest`) on the approach carrier before the entry. It is not reduced to compliance with o1, and it is not dropped.
- *Obligation and standard:* the obligation is the entry ("the driver shall proceed"). The standard span "cautiously, yielding to vehicles which have previously completed a stop or are within the intersection" is operationalized two ways:
  - vehicles within x, by the closest-approach conflict test;
  - vehicles that "previously completed a stop", by all-way-stop first-come-first-served order: a vehicle at rest at another entrance, within `p.stop_point_tolerance` of x, whose current halt began before the subject's (comparing `Term.sinceRise` of `drv.motion.at_rest`).
- *Reversal signal:* an operator convention that the yield owed after a stop is to any conflicting vehicle, regardless of halt order.

**NRS_484B_250_1 and NRS_484B_250_2.** Both are judged at the subject's entry into an intersection. Both split "shall yield" (obligation) from "the right-of-way" (standard). This differs from the earlier batch's whole-phrase mapping to `drv.position.enters_region` (rule 7): DEF-NRS-484A-210 puts a standard ("the danger of a crash") into the word, and that standard needs its own operationalization (`prim.closest_approach_within` and `_distance`, with the conflict parameters).
- *250-1:* the vehicle owed precedence is one already in x whose entry carrier lies on no highway the subject's carrier lies on.
- *250-2:* "at approximately the same time" is a standard, bounded by the new `p.simultaneous_arrival_window`. "on the right" is read by `rel.bearing`.
- *Subsection 5:* gives two exceptions (`lifts_duty`):
  - "controlled by official traffic-control devices": a signal head (whatever it displays), stop sign or yield sign governing x or a carrier entering it. The words "controlled by" limit the devices read.
  - Opposite directions with a left turn: directions read through the approach carriers. The subject's intention is `int.left_turn`. The other vehicle's intention is read from its signal, and its turn under way from `drv.motion.heading_change_since_entry`.
- *Cross-reference:* "Except as otherwise provided in subsection 4 [NRS-484B-250-4]" is settled node by node, as `no_effect` with reason `disjoint` for both NRS_484B_250_4 nodes. Subsection 4 applies only at an intersection with an installed signal, which these nodes' own exception excludes. The cross-reference keeps subsection 4's own duties there; it does not carry subsections 1 and 2 to dark-signal intersections.
- *Reversal signal:* an operator reading that subsections 1 and 2 also apply at dark-signal intersections. That would turn the entries into `unless` compositions reading `rule`.

**NRS_484B_253_o1.** The left-turn yield. Applies when the vehicle is within x, `int.left_turn` is declared at x, and the vehicle is moving. It is violated where an opposite-direction vehicle that is within x, or is an "immediate hazard" (time to arrival within `p.yield_critical_gap`), conflicts with it by the closest-approach test.
- The permission "but such driver, having so yielded and having given a signal when and as required, may make such left turn" is not another node's obligation, so it cannot be marked `sibling`. It is carried as `meets_duty` exceptions with a `permits` case, `left_turn_after_yielding`.
- "when and as required" is a compliance composition with NRS_484B_413_2.
- *Reversal signal:* a gate check showing that the permits case is wider than the duty.

**NRS_484B_253_o2.** The opposing traffic's yield to the turning vehicle, judged at the subject's entry. The turning vehicle v is quantified, not a binder, and must meet all of these:
- it was already within x before the subject entered (this is how "having so yielded" is read);
- it showed a left signal;
- it complies with NRS_484B_413_2 (map `s ↦ v`);
- it is moving and turning left (`kin.yaw_rate` above `p.yaw_rate_resolution`).

o1 is not composed: o1 reads its subject's declared intention, and Core refuses an intention read through a composition that maps the subject elsewhere.
- *Reversal signal:* a review ruling that "having so yielded" must be the o1 yield test applied to v.

**NRS_484B_257_1_o1 and NRS_484B_257_1_o2.** The exception "Except when traffic is being controlled by a police officer or a traffic-control signal" (`lifts_duty`) is in both nodes. It is read as `dev.human_direction` with role `police_officer` governing x or the approach carrier, or `drv.control.stop_go_signal_operating` for x. The "traffic" aggregate is claimed there.
- *o1:* the approach search of rule 4c.
  - At a stop sign, the halt is due.
  - At a yield sign, the halt is due only where a vehicle on the through highway (`drv.road.priority_way_at`) conflicts with the subject at its entry. This follows NRS_484A_450_3's reading.
  - The node declares the `device_instruction` purpose and plans its on/off witnesses.
- *o2:* the yield while the subject is moving within x.
  - The condition "After having stopped or, in the event of a yield sign, slowed or stopped" is carried in full. Slowing is a deceleration clear of zero, using the new `p.deceleration_resolution`.
  - It yields to vehicles that entered x from the through highway, or are an immediate hazard on it (`p.yield_critical_gap`), using the right-of-way conflict test.
- *Reversal signal:* a labelled yield-sign case where slowing without halting is judged a violation despite no conflict.

## For the operator

- **New parameters** (proposed with values, awaiting review):
  - `p.simultaneous_arrival_window`: 2.0 s, follow-up headway, used by NRS_484B_250_2.
  - `p.deceleration_resolution`: 0.3 m/s², acceleration noise floor, used by NRS_484B_257_1_o2.
  - All other parameters are re-proposals of this iteration's earlier values, unchanged.
- **New declared intention:** `int.right_turn` (NRS_484B_223_4a), the mirror of `int.left_turn`.
- **The two readings that most decide verdicts:**
  1. NRS-484B-250(5)'s "Except as otherwise provided in subsection 4" is read as keeping subsection 4's own duties, so `no_effect` / `disjoint` for subsections 1 and 2.
  2. "Intersections controlled by official traffic-control devices" covers installed signal heads whatever they display, plus stop and yield signs.
- **History-boundary witnesses** for NRS_484B_250_4_o1 and NRS_484B_257_1_o1 expect `violated`. The validator admits an unknown witness only when it masks an atom. If Core's approach search instead reports unknown when the recording begins inside the stopping zone, these two witnesses need the convention stated.
- **"the point nearest the intersection where the driver has a view of approaching traffic"** (in NRS-484B-250-4 and NRS-484B-257-1) is read as the intersection edge of the approach carrier. The view itself is not checked against `st.sight_distance`.
