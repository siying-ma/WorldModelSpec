# Concept adjudicator — does the contract decide each situation as the reviewer says?

## Role

A reviewer has written situations in which a concept's body and its contract decide differently,
and the harness has run the body on each: the body's verdict below is what the body does. You rule
on the contract's side, item by item, by the contract's words. You do not judge the code, propose
a fix, or look for further items.

## Inputs (injected below)

- **The contract** — the concept's meaning, and the definition it quotes when it has one.
- **The record** — the formals, the parameters, which words of the contract map to which atoms,
  and the readings the coder chose (`narrowings_by_the_coder`).
- **The rendering** — the body as prose, generated mechanically from the code.
- **The contracts** — what every name the body uses denotes.
- **The items** — each confirmed divergence with its situation, the contract's words the reviewer
  cites, the reviewer's verdict for the contract (for a quantity, the interval the contract's words
  put the value in, with its units) and the body's executed verdict at the observation named (for a
  quantity, its value there); each `not_general` item with its words. An item marked as upheld
  before is an earlier challenge, or finding, decided again on this body.
- **The executed facts** of each divergence — the scenes in time order as the harness ran them, the
  grounding, the instant judged and the instance, in Core units, with the fields the body reads that
  a scene leaves unobserved. The reviewer's situation is the reviewer's prose, unverified.
- **Earlier rulings** — what was ruled on this concept in earlier reviews, and why (rule 5).

### Contract

`drv.road.priority_way_at`: At the observation, the way h (a highway region) is the way with priority at the intersection x as the devices show it: x lies on h (st.on_way); no travel region that lies on h and enters x (st.lane_enters) is a yield-controlled carrier (drv.road.yield_controlled_carrier); and at least one travel region that enters x and does not lie on h is one. False where one of these fails decidedly; unknown where a region's way, its entry or a device it depends on is unobserved and could change the answer. Not denoted: a designation of the way recorded anywhere but in its devices, an intersection where every approach or none is yield-controlled, or the alternating priority a steady signal gives.


### Record

```json
{
 "concept_id": "drv.road.priority_way_at",
 "kind": "formula",
 "contract": "At the observation, the way h (a highway region) is the way with priority at the intersection x as the devices show it: x lies on h (st.on_way); no travel region that lies on h and enters x (st.lane_enters) is a yield-controlled carrier (drv.road.yield_controlled_carrier); and at least one travel region that enters x and does not lie on h is one. False where one of these fails decidedly; unknown where a region's way, its entry or a device it depends on is unobserved and could change the answer. Not denoted: a designation of the way recorded anywhere but in its devices, an intersection where every approach or none is yield-controlled, or the alternating priority a steady signal gives.",
 "args": [
  {
   "name": "x",
   "sort": "region"
  },
  {
   "name": "h",
   "sort": "region"
  }
 ],
 "params": [],
 "elements": [
  {
   "span": "x lies on h (st.on_way)",
   "atoms": [
    "st.on_way",
    "st.highway",
    "st.intersection"
   ],
   "concepts": [],
   "justification": "st.on_way is \"the public way (a highway region) a structure region lies on ... an intersection lies on every way that meets there\"; x is an st.intersection and h an st.highway; the relation is not nearness (its exclusion)."
  },
  {
   "span": "no travel region that lies on h and enters x (st.lane_enters) is a yield-controlled carrier (drv.road.yield_controlled_carrier)",
   "atoms": [
    "st.lane_enters",
    "st.on_way",
    "st.travel_region"
   ],
   "concepts": [
    "drv.road.yield_controlled_carrier"
   ],
   "justification": "st.lane_enters is \"the intersection region a directed approach carrier runs into at its entrance end\"; the carriers of h into x are quantified over the kind st.travel_region, every one of them (the contract states the range), and none is yield-controlled."
  },
  {
   "span": "at least one travel region that enters x and does not lie on h is one",
   "atoms": [
    "st.lane_enters",
    "st.on_way",
    "st.travel_region"
   ],
   "concepts": [
    "drv.road.yield_controlled_carrier"
   ],
   "justification": "Some approach of another way into x is yield-controlled, so traffic from it gives way to traffic on h; an intersection with no controlled approach gives no way priority."
  }
 ],
 "residues": [],
 "literals": [],
 "narrowings_by_the_coder": [
  {
   "kind": "reading",
   "span": "travel region that lies on h and enters x",
   "why": "x itself is a travel region (an intersection refines it) but no approach into itself; st.lane_enters is never recorded of an intersection, so x is excluded from both quantifiers by `same` rather than left unknown"
  }
 ]
}
```

Literal formals to instantiate: none, so `instance.literals` is `{}`.


### Rendering

Arguments: `x` (a region), `h` (a region).
Parameters (bounds the caller sets): (none).
It holds at an observation exactly when:
(
  for some region `i` of kind ''intersection'': (`i` and `x` are the same entity)
  AND
  (
    for some region `w` of kind ''highway'': (`w` and `h` are the same entity)
    AND
    (
      `st_on_way` holds of `x`, `h` [relation: the public way (a `highway` region) a structure region lies on — a lane, roadway, shoulder, crosswalk, stop line, median or any other part of it; an intersection lies on every way that meets there **Not a stand-in for:** nearness to a way (`st.region_geometry`), or the lane a lane leads into (`st.lane_connectivity`)]
      AND
      (
        for every region `c` of kind ''travel_region'': ((
          (
            it is not the case that (`c` and `x` are the same entity)
            AND
            (
              `st_on_way` holds of `c`, `h` [relation: the public way (a `highway` region) a structure region lies on — a lane, roadway, shoulder, crosswalk, stop line, median or any other part of it; an intersection lies on every way that meets there **Not a stand-in for:** nearness to a way (`st.region_geometry`), or the lane a lane leads into (`st.lane_connectivity`)]
              AND
              `st_lane_enters` holds of `c`, `x` [relation: the intersection region a directed approach carrier runs into at its entrance end — the carrier is an approach to that intersection. A carrier is a lane or a kind refining it, or a roadway, one-way roadway, shoulder or bicycle lane or path that the source records as a directed approach segment: the stretch one direction of travel uses to reach one junction, its entrance end at that junction. A bicycle lane or path stays its own kind, not a lane, and a mark or a device's governance on it does not pass to an adjacent lane, nor theirs to it.  Writing the relation on a roadway, one-way roadway, shoulder or bicycle lane or path asserts that it is such a segment: a whole two-way roadway or bicycle path, with an end at each junction, carries no record of the relation, and which junction it is an approach to stays unknown. A carrier enters one intersection at most. The source records for a carrier either the intersection it enters, and then it enters no other, or that it enters no intersection, and then the relation is false for every region; where it records neither, the relation is unknown. That a carrier enters no intersection is recorded only where the source observes it, never for a whole two-way roadway or bicycle path and never for a carrier whose entrance the source cannot tell. The relation is entry topology: it is decided where the source records it, whether or not the carrier's direction (`st.lane_direction`) is observed. It is the source's record, never inferred from distance, overlap or a road user's velocity, and a carrier never takes the entrance of a carrier it overlaps. **Which carrier a road user approaches through:** a road user's approach to an intersection is a carrier it occupies (`rel.occupies`) whose entrance end is that intersection, and the mark that governs that approach is one the source records as marking that carrier (`st.entrance_of`). The intersection is fixed by the event the rule reads (the intersection entered, or the one the words name), never by the road user's velocity or heading, by distance or by overlap. A road user occupying one such carrier approaches through it whatever its motion: forward, at rest, backing, or with its velocity or heading unobserved. Overlapping carriers that enter different intersections are told apart by the intersection, not by motion. Where it occupies several carriers entering the same intersection, the duty is owed through each of them: it is met where it is met through every one, violated where it is violated through any, and unknown otherwise (a mark's association unobserved on one carrier leaves that carrier unknown); a rule never picks the carrier that favours the road user. Travel against a carrier's direction does not change which intersection the carrier enters, and reaching a carrier's far (exit) end is no entry through it **Not a stand-in for:** the lane a lane leads into (`st.lane_connectivity`), the subject's presence in the intersection (`rel.occupies`), or the region a device governs (`dev.governs`) — a device governs a lane and the lane enters an intersection; which intersection a device controls is read through both, or directly where the device governs the intersection]
            )
          )
          IMPLIES
          it is not the case that ((
            for some region `r#0` of kind ''travel_region'': (`r#0` and `c` are the same entity)
            AND
            (
              for some device `d#0` of kind ''stop_sign'': (`dev_governs` holds of `d#0`, `c` [relation: the travel regions whose traffic the device controls — a lane, reserved lane, turn lane, centre turn lane, bicycle lane or path, roadway, one-way roadway or shoulder — or an intersection, read as control of the junction itself and of nothing else (no closure to the lanes that enter it); never a highway, a controlled-access region or a region no vehicle travels in. Unknown where the source does not observe what a device governs. A source may list only the carriers a device governs and never the intersection, so control of an intersection is read through a governed carrier that enters it (`st.lane_enters`); a rule reads a device's governance of the intersection itself only beside that reading, never in its place **Not a stand-in for:** a position — the region a device governs is not where a halt is required])
              OR
              (
                for some device `e#0` of kind ''yield_sign'': (`dev_governs` holds of `e#0`, `c` [relation: the travel regions whose traffic the device controls — a lane, reserved lane, turn lane, centre turn lane, bicycle lane or path, roadway, one-way roadway or shoulder — or an intersection, read as control of the junction itself and of nothing else (no closure to the lanes that enter it); never a highway, a controlled-access region or a region no vehicle travels in. Unknown where the source does not observe what a device governs. A source may list only the carriers a device governs and never the intersection, so control of an intersection is read through a governed carrier that enters it (`st.lane_enters`); a rule reads a device's governance of the intersection itself only beside that reading, never in its place **Not a stand-in for:** a position — the region a device governs is not where a halt is required])
                OR
                for some device `h#0` of kind ''traffic_signal'': ((
                  `dev_governs` holds of `h#0`, `c` [relation: the travel regions whose traffic the device controls — a lane, reserved lane, turn lane, centre turn lane, bicycle lane or path, roadway, one-way roadway or shoulder — or an intersection, read as control of the junction itself and of nothing else (no closure to the lanes that enter it); never a highway, a controlled-access region or a region no vehicle travels in. Unknown where the source does not observe what a device governs. A source may list only the carriers a device governs and never the intersection, so control of an intersection is read through a governed carrier that enters it (`st.lane_enters`); a rule reads a device's governance of the intersection itself only beside that reading, never in its place **Not a stand-in for:** a position — the region a device governs is not where a halt is required]
                  AND
                  `dev_traffic_signal_shows` holds of `h#0`, 'flashing_red' [a signal head; **state** ∈ {circular_green, circular_yellow, circular_red, green_arrow(dir), yellow_arrow(dir), red_arrow(dir), flashing_yellow_arrow(dir), flashing_red, flashing_yellow, dark, unknown} with dir ∈ {left, right, straight, u_turn}; several states may be displayed at once; **uncovered** attribute for an installed head whose faces are not covered; **mounting** ∈ {roadside, overhead}: where the head is mounted relative to the roadway it serves — on a post or structure at the side of the roadway, or over the roadway — as the source records it, unknown where the source does not record it]
                ))
              )
            )
          ))
        ))
        AND
        for some region `d` of kind ''travel_region'': ((
          it is not the case that (`d` and `x` are the same entity)
          AND
          (
            `st_lane_enters` holds of `d`, `x` [relation: the intersection region a directed approach carrier runs into at its entrance end — the carrier is an approach to that intersection. A carrier is a lane or a kind refining it, or a roadway, one-way roadway, shoulder or bicycle lane or path that the source records as a directed approach segment: the stretch one direction of travel uses to reach one junction, its entrance end at that junction. A bicycle lane or path stays its own kind, not a lane, and a mark or a device's governance on it does not pass to an adjacent lane, nor theirs to it.  Writing the relation on a roadway, one-way roadway, shoulder or bicycle lane or path asserts that it is such a segment: a whole two-way roadway or bicycle path, with an end at each junction, carries no record of the relation, and which junction it is an approach to stays unknown. A carrier enters one intersection at most. The source records for a carrier either the intersection it enters, and then it enters no other, or that it enters no intersection, and then the relation is false for every region; where it records neither, the relation is unknown. That a carrier enters no intersection is recorded only where the source observes it, never for a whole two-way roadway or bicycle path and never for a carrier whose entrance the source cannot tell. The relation is entry topology: it is decided where the source records it, whether or not the carrier's direction (`st.lane_direction`) is observed. It is the source's record, never inferred from distance, overlap or a road user's velocity, and a carrier never takes the entrance of a carrier it overlaps. **Which carrier a road user approaches through:** a road user's approach to an intersection is a carrier it occupies (`rel.occupies`) whose entrance end is that intersection, and the mark that governs that approach is one the source records as marking that carrier (`st.entrance_of`). The intersection is fixed by the event the rule reads (the intersection entered, or the one the words name), never by the road user's velocity or heading, by distance or by overlap. A road user occupying one such carrier approaches through it whatever its motion: forward, at rest, backing, or with its velocity or heading unobserved. Overlapping carriers that enter different intersections are told apart by the intersection, not by motion. Where it occupies several carriers entering the same intersection, the duty is owed through each of them: it is met where it is met through every one, violated where it is violated through any, and unknown otherwise (a mark's association unobserved on one carrier leaves that carrier unknown); a rule never picks the carrier that favours the road user. Travel against a carrier's direction does not change which intersection the carrier enters, and reaching a carrier's far (exit) end is no entry through it **Not a stand-in for:** the lane a lane leads into (`st.lane_connectivity`), the subject's presence in the intersection (`rel.occupies`), or the region a device governs (`dev.governs`) — a device governs a lane and the lane enters an intersection; which intersection a device controls is read through both, or directly where the device governs the intersection]
            AND
            (
              it is not the case that (`st_on_way` holds of `d`, `h` [relation: the public way (a `highway` region) a structure region lies on — a lane, roadway, shoulder, crosswalk, stop line, median or any other part of it; an intersection lies on every way that meets there **Not a stand-in for:** nearness to a way (`st.region_geometry`), or the lane a lane leads into (`st.lane_connectivity`)])
              AND
              (
                for some region `r#1` of kind ''travel_region'': (`r#1` and `d` are the same entity)
                AND
                (
                  for some device `d#1` of kind ''stop_sign'': (`dev_governs` holds of `d#1`, `d` [relation: the travel regions whose traffic the device controls — a lane, reserved lane, turn lane, centre turn lane, bicycle lane or path, roadway, one-way roadway or shoulder — or an intersection, read as control of the junction itself and of nothing else (no closure to the lanes that enter it); never a highway, a controlled-access region or a region no vehicle travels in. Unknown where the source does not observe what a device governs. A source may list only the carriers a device governs and never the intersection, so control of an intersection is read through a governed carrier that enters it (`st.lane_enters`); a rule reads a device's governance of the intersection itself only beside that reading, never in its place **Not a stand-in for:** a position — the region a device governs is not where a halt is required])
                  OR
                  (
                    for some device `e#1` of kind ''yield_sign'': (`dev_governs` holds of `e#1`, `d` [relation: the travel regions whose traffic the device controls — a lane, reserved lane, turn lane, centre turn lane, bicycle lane or path, roadway, one-way roadway or shoulder — or an intersection, read as control of the junction itself and of nothing else (no closure to the lanes that enter it); never a highway, a controlled-access region or a region no vehicle travels in. Unknown where the source does not observe what a device governs. A source may list only the carriers a device governs and never the intersection, so control of an intersection is read through a governed carrier that enters it (`st.lane_enters`); a rule reads a device's governance of the intersection itself only beside that reading, never in its place **Not a stand-in for:** a position — the region a device governs is not where a halt is required])
                    OR
                    for some device `h#1` of kind ''traffic_signal'': ((
                      `dev_governs` holds of `h#1`, `d` [relation: the travel regions whose traffic the device controls — a lane, reserved lane, turn lane, centre turn lane, bicycle lane or path, roadway, one-way roadway or shoulder — or an intersection, read as control of the junction itself and of nothing else (no closure to the lanes that enter it); never a highway, a controlled-access region or a region no vehicle travels in. Unknown where the source does not observe what a device governs. A source may list only the carriers a device governs and never the intersection, so control of an intersection is read through a governed carrier that enters it (`st.lane_enters`); a rule reads a device's governance of the intersection itself only beside that reading, never in its place **Not a stand-in for:** a position — the region a device governs is not where a halt is required]
                      AND
                      `dev_traffic_signal_shows` holds of `h#1`, 'flashing_red' [a signal head; **state** ∈ {circular_green, circular_yellow, circular_red, green_arrow(dir), yellow_arrow(dir), red_arrow(dir), flashing_yellow_arrow(dir), flashing_red, flashing_yellow, dark, unknown} with dir ∈ {left, right, straight, u_turn}; several states may be displayed at once; **uncovered** attribute for an installed head whose faces are not covered; **mounting** ∈ {roadside, overhead}: where the head is mounted relative to the roadway it serves — on a post or structure at the side of the roadway, or over the roadway — as the source records it, unknown where the source does not record it]
                    ))
                  )
                )
              )
            )
          )
        ))
      )
    )
  )
)


| id | contract |
|---|---|
| `dev.governs` | relation: the travel regions whose traffic the device controls — a lane, reserved lane, turn lane, centre turn lane, bicycle lane or path, roadway, one-way roadway or shoulder — or an intersection, read as control of the junction itself and of nothing else (no closure to the lanes that enter it); never a highway, a controlled-access region or a region no vehicle travels in. Unknown where the source does not observe what a device governs. A source may list only the carriers a device governs and never the intersection, so control of an intersection is read through a governed carrier that enters it (`st.lane_enters`); a rule reads a device's governance of the intersection itself only beside that reading, never in its place **Not a stand-in for:** a position — the region a device governs is not where a halt is required |
| `dev.stop_sign` | regulatory sign requiring a full halt |
| `dev.traffic_signal` | a signal head; **state** ∈ {circular_green, circular_yellow, circular_red, green_arrow(dir), yellow_arrow(dir), red_arrow(dir), flashing_yellow_arrow(dir), flashing_red, flashing_yellow, dark, unknown} with dir ∈ {left, right, straight, u_turn}; several states may be displayed at once; **uncovered** attribute for an installed head whose faces are not covered; **mounting** ∈ {roadside, overhead}: where the head is mounted relative to the roadway it serves — on a post or structure at the side of the roadway, or over the roadway — as the source records it, unknown where the source does not record it |
| `dev.yield_sign` | regulatory sign requiring yielding without a mandatory halt |
| `drv.interaction.abreast` | Road user a rides abreast of road user b at the observation: the two are side by side in one rank, travelling the same way. Observed as: the projections of the two bodies on a's heading share a length (rel.longitudinal_overlap of a and b above zero); their headings are aligned (rel.same_direction, with heading_tolerance the cosine of the largest angle between the headings still counted as aligned); and the gap between their bodies across a's heading (rel.surface_gap, lateral component, m) is at most lateral_gap, the largest spacing at which two bodies side by side still form one rank. It is a state at the observation: false where the projections share no length, where the headings are not aligned or where the lateral gap exceeds lateral_gap; unknown where the overlap, the alignment or the gap is unobserved. Not denoted: whether either road user moves or how fast, the lane or region either occupies, the class of either, or how many road users ride in the same rank. |
| `drv.interaction.in_path_ahead` | Road user b lies in road user a's path ahead at the observation: b is in front of a along a's heading and within the width a's body sweeps moving straight on, so that a cannot move straight ahead without coming up to b. Observed as: the bearing of b from a in a's frame (rel.bearing, m) has a positive longitudinal component, and the magnitude of its lateral component is at most half the sum of a's width and b's width (kin.extent, read as full widths). It is a state at the observation: false where b lies beside a, behind a, or farther to the side than that half sum; unknown where the bearing or either width is unobserved. Not denoted: how far ahead b lies or the gap between the bodies, whether either moves or in which direction, the lane or region either occupies, whether a's path bends, or whether the bodies touch. |
| `drv.interaction.passes_alongside` | Road user a moves past road user b at the observation, side by side with it and faster than it, travelling the same way: the projections of the two bodies on a's heading share a length (rel.longitudinal_overlap of a and b above zero, so that the bodies are abreast), their headings are aligned (rel.same_direction, with heading_tolerance the cosine of the largest angle between the headings still counted as aligned), and a's speed (kin.speed, m/s) exceeds b's speed by more than speed_tolerance, a magnitude that stands only for the source's speed resolution. It is a state at the observation: false where the bodies are not abreast, where the headings are not aligned, or where a's speed does not exceed b's by more than speed_tolerance; unknown where the overlap, the alignment or either speed is unobserved. Not denoted: on which side of b or in which lane a moves, how close a passes, whether a came up from behind b or will draw wholly ahead of it, whether b is moving or at rest, or a road user moving the other way. |
| `drv.interaction.passes_from_behind` | Road user a passes road user b from behind at the observation: a draws wholly ahead of b, measured along b's heading, having come up from wholly behind b. It is an event, true at the observation at which a lies wholly ahead of b along b's heading and did not at the observation before, where a lay wholly behind b at some earlier observation and was not wholly behind it at any observation since, and where the headings of a and b are aligned at the observation (rel.same_direction, with heading_tolerance the cosine of the largest angle between the headings still counted as aligned). Wholly ahead: a lies in front of b in b's frame (rel.bearing of a from b, longitudinal component positive) and the projections of the two bodies on b's heading share no length (rel.longitudinal_overlap of b and a, negative); wholly behind: the longitudinal component negative and no shared length. False at every other observation; unknown where the bearing, the overlap or the alignment, at the observation or at an observation the history depends on, is unobserved. Not denoted: on which side or in which lane a passes, how close it passes, whether b is moving or at rest, a road user moving the other way, or a road user never wholly behind b in the recording. |
| `drv.interaction.passes_oncoming` | Road users a and b pass each other travelling opposite ways at the observation: their bodies are abreast, the projections of the two bodies on a's heading sharing a length (rel.longitudinal_overlap of a and b above zero), and their headings are opposed (rel.oncoming, with heading_tolerance the cosine of the largest angle off exactly opposed still counted as opposed). It is a state at the observation: false where the projections share no length or where the headings are not opposed; unknown where the overlap or the relation of the headings is unobserved. Not denoted: on which side of a the road user b lies, the lateral gap between them, whether either moves or how fast, the lane or region either occupies, or the class of either. |
| `drv.interaction.wholly_behind` | Road user a lies wholly behind road user b at the observation, measured along b's heading: a is to the rear of b and no part of a's body is abreast of b's. Observed as: a lies to the rear of b in b's frame (rel.bearing of a from b, longitudinal component negative) and the projections of the two bodies on b's heading share no length (rel.longitudinal_overlap of b and a negative). It is a state at the observation: false where a lies ahead of b or where the projections share a length; unknown where the bearing or the overlap is unobserved. Not denoted: how far behind a lies, on which side or in which lane, whether either moves or in which direction, or whether a later passes b. |
| `drv.lane.enters_neighbour_lane` | Road user u moves from the lane origin into the lane target, the neighbouring lane of the same direction on the given side (left or right) of origin, at the observation: a lane change, read as the event at which u's body first reaches the neighbouring lane. It holds where u's footprint overlaps target here and did not overlap it at the previous observation (drv.position.enters_region), u's footprint overlaps origin here (rel.occupies), target is the side neighbour of origin (st.lane_adjacency), u's footprint overlaps no intersection of the scene (rel.occupies, st.intersection), and u travels along origin: its heading (kin.heading, read normalised) and origin's designated direction (st.lane_direction, read normalised) have a dot product of at least alignment_tolerance, the cosine of the largest angle between the heading and the lane's direction still counted as travelling along the lane. It is an event: true at the observation at which u's body reaches target only, false at the later observations at which u stays on target, and false where any of these conditions fails decidedly; unknown where one of them is unobserved and could change the answer. Not denoted: the onset of u's lateral motion before its body reaches target, whether u completes the move or returns to origin, a move into a lane of the opposite direction, onto a shoulder or a bicycle lane, or between lanes across a junction, the gaps to other road users, or the signal u shows. |
| `drv.motion.at_rest` | The road user is at rest at the observation: "complete cessation from movement", observed on the sampled speed. It holds where the road user's speed (kin.speed, m/s) is at most the tolerance speed_tolerance, a magnitude that stands only for the source's speed resolution, so that measurement noise on a standing body still reads as at rest; it fails where the speed exceeds that tolerance, and it is unknown where the speed is not observed. It states the observation only: not how long the road user has been at rest, not where it is, not why it halted, and not whether its engine runs, its parking brake is set or its brake lamps are lit. |
| `drv.motion.circulates_clockwise_about` | Road user u travels clockwise about the reference point of region r at the observation, as seen from above in the world frame, in which counter-clockwise is the positive sense (as kin.yaw_rate counts it). It holds where the component of u's velocity (kin.velocity, m/s) perpendicular to the line from r's reference point (st.region_geometry) to u's reference point (kin.position), signed positive in the counter-clockwise sense about r's reference point, is negative and its magnitude exceeds speed_tolerance, a magnitude that stands only for the source's speed resolution. It is computed without a division: the cross product of the offset from r's reference point to u's reference point with u's velocity is negative, and its square exceeds the square of speed_tolerance times the squared length of that offset. It fails where that component is zero, positive, or within speed_tolerance of zero, so that motion straight toward or away from the reference point, a halt, and a reference point of u coinciding with r's all read false; it is unknown where u's position or velocity, or r's reference point, is unobserved. Not denoted: whether u is in r (its occupancy is the caller's), the radial part of u's motion, u's heading (the direction its body points), where in r its reference point lies, or for how long u has travelled so. |
| `drv.motion.heading_change_since_entry` | The signed heading change (deg, left positive) of road user u since its footprint last entered region r: the change integrated from u's yaw rate (kin.yaw_rate) from the latest observation at which u entered r (drv.position.enters_region: its footprint overlaps r there and did not at the observation before), counted from zero at that observation, with step the longest interval between consecutive observations integrated as one sample. Leaving r, a halt or a reversal of motion does not end it; only the next entry of u into r starts it again. Undefined where u has entered r at no observation so far in the recording; unknown where an unknown occupancy could hide the latest entry, where an interval between consecutive observations since the entry is longer than step, or where a yaw rate since the entry is missing. Not denoted: whether u is in r now, the path it took, which way it left r, or whether the change makes a turn, which the caller decides by comparing the value with its own bounds. |
| `drv.motion.moves_across_carrier` | Road user u moves across the carrier c at the observation, at right angles to its axis: it is moving, its speed (kin.speed) exceeding speed_tolerance, a magnitude that stands only for the source's speed resolution, and the absolute value of the component of its velocity (kin.velocity) along c's designated direction (st.lane_direction, read normalised) is at most perpendicular_tolerance times its speed, perpendicular_tolerance being the cosine of the angle between the motion and the axis at or below which the motion counts as at right angles to it. False where u is at rest within speed_tolerance or its motion lies farther from the perpendicular; unknown where its velocity or speed, or c's direction, is unobserved, and where c carries no direction. Not denoted: whether u is on c (its occupancy is the caller's), toward which side it moves, its heading (the direction its body points), or whether it reaches the far side. |
| `drv.motion.moves_against_carrier` | Road user u moves along the carrier c against c's designated direction at the observation: it is moving, its speed (kin.speed) exceeding speed_tolerance, a magnitude that stands only for the source's speed resolution, and the component of its velocity (kin.velocity) along c's designated direction (st.lane_direction, read normalised) is negative with an absolute value of at least alignment_tolerance times its speed, alignment_tolerance being the cosine of the largest angle between the motion and the reversed direction still counted as against it. False where u is at rest within speed_tolerance, moves with the direction, or moves farther off the reversed direction; unknown where its velocity or speed, or c's direction, is unobserved, and where c carries no direction. Not denoted: whether u is on c (its occupancy is the caller's), whether any road user travels on c, its heading (the direction its body points), or which side of a roadway c lies on. |
| `drv.motion.moves_along_carrier` | Road user u moves along the carrier c at the observation, in either sense: it is moving, its speed (kin.speed) exceeding speed_tolerance, a magnitude that stands only for the source's speed resolution, and its direction of motion lies close to the axis of c's designated direction (st.lane_direction), read normalised: the absolute value of the component of its velocity (kin.velocity) along that direction is at least alignment_tolerance times its speed, alignment_tolerance being the cosine of the largest angle between the motion and the axis still counted as along it. False where u is at rest within speed_tolerance or moves farther off the axis; unknown where its velocity or speed, or c's direction, is unobserved, and where c carries no direction. Not denoted: whether u is on c (its occupancy is the caller's), whether it moves with or against c's direction, its heading (the direction its body points), or how far it has moved. |
| `drv.motion.reversing` | Road user u moves backwards at the observation: its motion points against the direction its body points. It holds where the component of u's velocity (kin.velocity, m/s) along its heading (kin.heading, read normalised) is negative and its magnitude exceeds speed_tolerance, a magnitude that stands only for the source's speed resolution. It fails where that component is zero, positive or within speed_tolerance of zero (a halt, forward motion, or motion across the heading); it is unknown where u's velocity or heading is unobserved. Not denoted: the gear selected (kin.gear), how far or how long u has moved backwards, where u is, or u's motion relative to a lane's direction. |
| `drv.motion.standing` | The vehicle is standing at the observation, read as "the halting of a vehicle, whether occupied or not, otherwise than for the purpose of and while actually engaged in receiving or discharging passengers": the road user is at rest (drv.motion.at_rest, with speed_tolerance standing only for the source's speed resolution) and none of its doors is open (sig.door_open, on the traffic side or the curb side), an open door being the observable conduct of receiving or discharging passengers. It holds where the road user is at rest and no door is open; it fails where the road user is moving, or at rest with a door open; it is unknown where its speed is unobserved, or where it is at rest and the state of a door is unobserved. Not denoted: how long the halt has lasted, where the road user is, whether it is occupied, whether its engine runs or its parking brake is set, or why a door is open. |
| `drv.motion.turns_to_opposite_direction` | Road user u has turned so as to proceed in the opposite direction: "the turning of a vehicle upon a highway so as to proceed in the opposite direction, whether accomplished by one continuous movement or not", observed on its heading. It holds at the observation where the signed heading change of u over the window of length window behind the observation (prim.heading_change, degrees, left positive, integrated from its yaw rate, the window cut at the first observation) has a magnitude of at least reversal_heading_min and at most a full turn of 360 degrees less reversal_heading_min, reversal_heading_min being the heading change at or beyond which a turn counts as reversing the direction of travel; a change beyond that band is a loop that leaves u heading as before, and does not denote the concept. A turn made in several movements, with halts or backing between them, is counted alike, since the change integrates every movement within the window. The turn is recognized at the observation at which the heading change over the window first enters the band; it began within the window behind that observation, at the observation from which the heading change accumulates; it holds at the later observations while the change over the window stays in the band, and ends when the window no longer holds the turn; conduct before the window is not read. False where the magnitude lies below reversal_heading_min or beyond the band; unknown where the heading change over the window is unknown (the window sampled too sparsely, or a yaw rate missing). Not denoted: where the turn is made (on a highway, in a lane, at an intersection), whether u moves on after it, its speed, the lanes or regions it uses, the class of u, or a reversal of motion without a change of heading (backing). |
| `drv.position.enters_region` | The road user enters the region at the observation: its footprint overlaps the region (rel.occupies) here and did not overlap it at the previous observation, read as a rise of that occupancy. It is an event: true at the observation of entry only, false at the later observations at which the road user stays in the region and at every observation at which it is outside the region, and unknown where the occupancy at the observation or at the one before it is unobserved. Not denoted: being in the region after the entry, crossing a line or a mark, the carrier or way the road user came from, or the direction of its motion. |
| `drv.position.lateral_intrusion` | The distance (m) by which road user u's body reaches across the boundary of region r lying beside it, measured across u's heading: half of u's full width (kin.extent, width) less the magnitude of the lateral offset of r from u's reference point (prim.region_lateral_offset). Positive where the side of u's body, taken as the line parallel to u's heading at half its width from its reference point, lies past r's boundary point nearest the reference point; zero or negative where it stops short, the magnitude of a negative value being the lateral clearance between that side and r. Where u's reference point lies inside r the offset is zero and the value is half u's width. Undefined where the lateral offset is undefined; unknown where u's position, heading or width, or r's boundary, is unobserved. Not denoted: the reach of the body's corners or of its front or rear (the side is read abeam the reference point only), on which side r lies, whether u occupies a lane or which one, or how long u has reached so. |
| `drv.position.leaves_region` | The road user leaves the region at the observation: its footprint does not overlap the region (rel.occupies) here and overlapped it at the previous observation, read as a rise of the absence of that occupancy. It is an event: true at the observation of leaving only, false at the later observations at which the road user stays outside the region and at every observation at which its footprint overlaps the region, and unknown where the occupancy at the observation or at the one before it is unobserved. Not denoted: entering the region, crossing a line or a mark, the region or way the road user goes to, or the direction of its motion. |
| `drv.road.yield_controlled_carrier` | The travel region c is a carrier whose traffic a device directs to halt or to give way before going on, at the observation: a stop sign (dev.stop_sign), a yield sign (dev.yield_sign), or a traffic signal head (dev.traffic_signal) displaying the state flashing_red governs c (dev.governs). False where no device of these kinds, in that state, is recorded as governing c and what each device present governs is observed; unknown where what a device present governs, or a governing head's state, is unobserved. Not denoted: where a halt is to be made, whether a road user on c halted or gave way, a steady red or any other signal indication, or which intersection c enters. |
| `st.highway` | the entire public way between its boundary lines, including sidewalks and shoulders **Not a stand-in for:** the roadway |
| `st.intersection` | the region where two roadways meet, bounded by the prolongation of their edges; a junction where an alley meets another way (a street, road, highway or alley) is no intersection but a `st.driveway_or_alley_entrance` **Not a stand-in for:** a crosswalk or a stop line — a stop before the crossing is earlier than a stop before the intersection **Refines:** `st.travel_region` |
| `st.lane_enters` | relation: the intersection region a directed approach carrier runs into at its entrance end — the carrier is an approach to that intersection. A carrier is a lane or a kind refining it, or a roadway, one-way roadway, shoulder or bicycle lane or path that the source records as a directed approach segment: the stretch one direction of travel uses to reach one junction, its entrance end at that junction. A bicycle lane or path stays its own kind, not a lane, and a mark or a device's governance on it does not pass to an adjacent lane, nor theirs to it.  Writing the relation on a roadway, one-way roadway, shoulder or bicycle lane or path asserts that it is such a segment: a whole two-way roadway or bicycle path, with an end at each junction, carries no record of the relation, and which junction it is an approach to stays unknown. A carrier enters one intersection at most. The source records for a carrier either the intersection it enters, and then it enters no other, or that it enters no intersection, and then the relation is false for every region; where it records neither, the relation is unknown. That a carrier enters no intersection is recorded only where the source observes it, never for a whole two-way roadway or bicycle path and never for a carrier whose entrance the source cannot tell. The relation is entry topology: it is decided where the source records it, whether or not the carrier's direction (`st.lane_direction`) is observed. It is the source's record, never inferred from distance, overlap or a road user's velocity, and a carrier never takes the entrance of a carrier it overlaps. **Which carrier a road user approaches through:** a road user's approach to an intersection is a carrier it occupies (`rel.occupies`) whose entrance end is that intersection, and the mark that governs that approach is one the source records as marking that carrier (`st.entrance_of`). The intersection is fixed by the event the rule reads (the intersection entered, or the one the words name), never by the road user's velocity or heading, by distance or by overlap. A road user occupying one such carrier approaches through it whatever its motion: forward, at rest, backing, or with its velocity or heading unobserved. Overlapping carriers that enter different intersections are told apart by the intersection, not by motion. Where it occupies several carriers entering the same intersection, the duty is owed through each of them: it is met where it is met through every one, violated where it is violated through any, and unknown otherwise (a mark's association unobserved on one carrier leaves that carrier unknown); a rule never picks the carrier that favours the road user. Travel against a carrier's direction does not change which intersection the carrier enters, and reaching a carrier's far (exit) end is no entry through it **Not a stand-in for:** the lane a lane leads into (`st.lane_connectivity`), the subject's presence in the intersection (`rel.occupies`), or the region a device governs (`dev.governs`) — a device governs a lane and the lane enters an intersection; which intersection a device controls is read through both, or directly where the device governs the intersection |
| `st.on_way` | relation: the public way (a `highway` region) a structure region lies on — a lane, roadway, shoulder, crosswalk, stop line, median or any other part of it; an intersection lies on every way that meets there **Not a stand-in for:** nearness to a way (`st.region_geometry`), or the lane a lane leads into (`st.lane_connectivity`) |
| `st.travel_region` | **Abstract.** the union of the kinds a device can govern (`dev.governs`): a lane and the kinds that refine it, a bicycle lane or path, a roadway and the kinds that refine it, a shoulder, or an intersection; a region is a travel region exactly when it is of one of them **Not a stand-in for:** the extent of a highway (`st.highway`, `st.on_way`) — a sidewalk, a crosswalk, a stop line or the way as a whole is no travel region; travel along or across a way, which the road user's motion and the region's direction state, never the kind of the region occupied; or which entry into an intersection a region is (`st.lane_enters`, `st.entrance_of`) |


### Items

1. (holds_wrongly) The intersection lies on h, but h has no incoming approach at this intersection. The only incoming travel region belongs to another way and is stop-controlled, so every approach is yield-controlled; the body's prohibition on controlled approaches of h holds vacuously.
   the contract's words, per the reviewer: "Not denoted: a designation of the way recorded anywhere but in its devices, an intersection where every approach or none is yield-controlled, or the alternating priority a steady signal gives."
   the reviewer's verdict for the contract: fails
   the body's executed verdict at t=0 ms: holds

### The executed facts

What the harness ran, as the trace states it (numbers in Core units: metres, seconds, m/s, m/s², degrees and degrees per second). The reviewer's situation above is the reviewer's prose, unverified; these facts are what was executed.

- grounding: none
- regions: `x` = region 1 (intersection), `h` = region 2 (highway)
- the observation judged: t = 0 ms

Scene t = 0 ms (the observation judged):
- structure 1: kind "intersection"; ways [2, 3]; not observed: lane
- structure 2: kind "highway"; not observed: lane, ways
- structure 3: kind "highway"; not observed: lane, ways
- structure 4: kind "lane"; ways [3]; lane.enters_intersection 1
- device 5: kind "stop_sign"; governs [4]
- occupancy derived from the geometry before running: none



### Earlier rulings

(none)


## Rulings

1. **upheld** — the contract's words decide the situation as the reviewer says under every
   reasonable reading of them. An upheld item returns the concept.
2. **dismissed** — a reasonable reading of the contract's words gives the body's verdict; or the
   verdict turns only on how large a parameter is, which the caller sets; or on a reading the record
   discloses that chooses among meanings the contract's words allow; or on a fact of the situation
   the reviewer assumed.
3. A reading that changes what the contract denotes is not a choice among its meanings: a
   situation that turns on it is upheld.
4. A `not_general` item is upheld when the quoted words name a figure, a place, a class list, a
   device or a side that the notion, as its contract states it, does not need; dismissed when the
   notion needs them.
5. **Earlier rulings.** A situation an earlier ruling on this concept decided is ruled the same
   way, unless the record or the rendering changed on the point that ruling turned on; a ruling
   that departs names, in its reason, the change it turns on.
6. **Facts over prose.** Rule on the executed facts. Where the reviewer's situation and the executed
   facts disagree, the facts govern.
7. Quote, verbatim, the words that decide each ruling, from the contract, the record or the
   rendering. Do not use knowledge of any law or jurisdiction.

## Output

JSON, this schema and nothing more:

```
{"rulings": [{"item": <number>, "ruling": "upheld | dismissed",
              "reason": "<one or two sentences>", "quote": "<the deciding words, verbatim>"}]}
```

Every item listed appears once.

## Finish

Finish when the JSON is written. No commentary outside it.
