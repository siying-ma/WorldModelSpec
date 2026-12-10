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

`drv.interaction.draws_ahead_from_behind`: Road user a draws ahead of road user b, having come up from behind it, at the observation: an event. It holds at the observation at which b lies wholly behind a, measured along a's heading (drv.interaction.wholly_behind of b and a), and did not at the observation before, where a lay wholly behind b, measured along b's heading (drv.interaction.wholly_behind of a and b), at some earlier observation of the recording and b has lain wholly behind a at no observation from that one up to the observation before this one. It is false at the later observations at which b stays wholly behind a, at every observation at which b does not lie wholly behind a, and where a lay wholly behind b at no earlier observation of the recording. History boundary: the search for the earlier observation at which a lay wholly behind b runs back from the event to the latest earlier observation at which b lay wholly behind a, or to the first observation of the recording where there is none; conduct before the recording is not counted. Unknown where either relation, at the observation, at the one before it or at an observation of that search, is unobserved and could change the answer. Not denoted: on which side a passes b, how close, whether either moves or how fast, the lane or region either occupies, the class of either, or a road user travelling the other way.


### Record

```json
{
 "concept_id": "drv.interaction.draws_ahead_from_behind",
 "kind": "formula",
 "contract": "Road user a draws ahead of road user b, having come up from behind it, at the observation: an event. It holds at the observation at which b lies wholly behind a, measured along a's heading (drv.interaction.wholly_behind of b and a), and did not at the observation before, where a lay wholly behind b, measured along b's heading (drv.interaction.wholly_behind of a and b), at some earlier observation of the recording and b has lain wholly behind a at no observation from that one up to the observation before this one. It is false at the later observations at which b stays wholly behind a, at every observation at which b does not lie wholly behind a, and where a lay wholly behind b at no earlier observation of the recording. History boundary: the search for the earlier observation at which a lay wholly behind b runs back from the event to the latest earlier observation at which b lay wholly behind a, or to the first observation of the recording where there is none; conduct before the recording is not counted. Unknown where either relation, at the observation, at the one before it or at an observation of that search, is unobserved and could change the answer. Not denoted: on which side a passes b, how close, whether either moves or how fast, the lane or region either occupies, the class of either, or a road user travelling the other way.",
 "args": [
  {
   "name": "a",
   "sort": "track"
  },
  {
   "name": "b",
   "sort": "track"
  }
 ],
 "params": [],
 "elements": [
  {
   "span": "b lies wholly behind a, measured along a's heading",
   "atoms": [],
   "concepts": [
    "drv.interaction.wholly_behind"
   ],
   "justification": "drv.interaction.wholly_behind called with b as its first and a as its second road user states exactly this: 'a lies wholly behind road user b at the observation, measured along b's heading: a is to the rear of b and no part of a's body is abreast of b's' (roles swapped); its rise marks the observation at which a has drawn ahead."
  },
  {
   "span": "a lay wholly behind b, measured along b's heading",
   "atoms": [],
   "concepts": [
    "drv.interaction.wholly_behind"
   ],
   "justification": "drv.interaction.wholly_behind called with a first and b second, read at an earlier observation through a past operator: 'a is to the rear of b and no part of a's body is abreast of b's', the state from which a came up."
  }
 ],
 "residues": [],
 "literals": [],
 "differs_from": {
  "concept": "drv.interaction.wholly_behind",
  "why": "wholly_behind is the state of one road user lying wholly behind another at one observation; this concept is the event of a change of that order over time: a, earlier wholly behind b, comes to have b wholly behind it."
 },
 "narrowings_by_the_coder": []
}
```

Literal formals to instantiate: none, so `instance.literals` is `{}`.


### Rendering

Arguments: `a` (a track), `b` (a track).
Parameters (bounds the caller sets): (none).
It holds at an observation exactly when:
(it is not the case that ((
  it is not the case that ((
    `rel_bearing` holds of `a`, `b`, 'behind' [direction of b from a in a's frame (for "on the right of", "immediately to the rear")]
    AND
    the measured `rel_longitudinal_overlap` of `a`, `b` [the bodies overlap along the subject's heading (side by side): the length the two footprints' projections on that axis share, negative for the gap between the projections; a projection, so neither a contact nor a distance between the bodies] is less than 0 metre
  ))
  SINCE
  (
    (
      `rel_bearing` holds of `b`, `a`, 'behind' [direction of b from a in a's frame (for "on the right of", "immediately to the rear")]
      AND
      the measured `rel_longitudinal_overlap` of `b`, `a` [the bodies overlap along the subject's heading (side by side): the length the two footprints' projections on that axis share, negative for the gap between the projections; a projection, so neither a contact nor a distance between the bodies] is less than 0 metre
    )
    AND
    it is not the case that ((
      `rel_bearing` holds of `a`, `b`, 'behind' [direction of b from a in a's frame (for "on the right of", "immediately to the rear")]
      AND
      the measured `rel_longitudinal_overlap` of `a`, `b` [the bodies overlap along the subject's heading (side by side): the length the two footprints' projections on that axis share, negative for the gap between the projections; a projection, so neither a contact nor a distance between the bodies] is less than 0 metre
    ))
  )
))) holds now and did not hold at the previous observation


| id | contract |
|---|---|
| `drv.control.stop_go_signal_operating` | At the observation, a traffic-control signal in its stop-and-go operation is in place for the region r: a signal head "by which traffic is alternately directed to stop or proceed" is associated with r and is showing that cycle. It holds where some traffic signal head (dev.traffic_signal) that is uncovered, is not inoperative (dev.inoperative) and displays an indication of the stop-and-go cycle (circular_green, circular_yellow, circular_red, or a green_arrow, yellow_arrow, red_arrow or flashing_yellow_arrow of any direction) governs r (dev.governs), governs a carrier that enters r (st.lane_enters), or governs a carrier whose entrance r marks (st.entrance_of); or where such a traffic signal head, or a pedestrian signal head (dev.pedestrian_signal) displaying walk, dont_walk_flashing or dont_walk_steady, directs crossing on r (dev.governs_crossing). It fails where every head so associated with r shows only flashing_red, flashing_yellow or dark, or is covered or inoperative, and where no head is so associated with r, provided what each head of the scene governs and directs, each carrier's entry and each entrance mark are observed. It is unknown where such an association, or the state of an associated head, is unobserved and could change the answer. Not denoted: which indication a given road user faces or whether it complies; a stop sign, a yield sign, a lane control signal, a railway signal or gate, or a speed limit beacon; a head associated only with another region of the scene; and who installed or operates the head. |
| `drv.interaction.abreast` | Road user a rides abreast of road user b at the observation: the two are side by side in one rank, travelling the same way. Observed as: the projections of the two bodies on a's heading share a length (rel.longitudinal_overlap of a and b above zero); their headings are aligned (rel.same_direction, with heading_tolerance the cosine of the largest angle between the headings still counted as aligned); and the gap between their bodies across a's heading (rel.surface_gap, lateral component, m) is at most lateral_gap, the largest spacing at which two bodies side by side still form one rank. It is a state at the observation: false where the projections share no length, where the headings are not aligned or where the lateral gap exceeds lateral_gap; unknown where the overlap, the alignment or the gap is unobserved. Not denoted: whether either road user moves or how fast, the lane or region either occupies, the class of either, or how many road users ride in the same rank. |
| `drv.interaction.follows` | Road user a follows road user b at the observation: b is ahead of a in the same lane along the lane direction (rel.ahead_behind_in_lane), their headings are aligned (rel.same_direction, with heading_tolerance the cosine of the largest angle between the headings still counted as aligned), and no third road user of the scene, of whatever class, is ahead of a and behind b in that lane, so that b is the road user immediately ahead of a. A road user lies between them in that lane where it is ahead of a and b is ahead of it (rel.ahead_behind_in_lane) and its footprint overlaps a lane (st.lane, or a kind refining it) that the footprints of a and b both overlap (rel.occupies); a road user that is ahead of a or behind b only through another lane, its footprint on no lane a and b share, does not lie between them. False where b is not ahead of a in a shared lane, where their headings are not aligned, or where another road user lies between them in that lane; unknown where one of these relations is unobserved and could change the answer. Not denoted: the distance between them or whether it is enough, a road user ahead in another lane, an oncoming road user, or one ahead outside any lane. |
| `drv.interaction.in_path_ahead` | Road user b lies in road user a's path ahead at the observation: b is in front of a along a's heading and within the width a's body sweeps moving straight on, so that a cannot move straight ahead without coming up to b. Observed as: the bearing of b from a in a's frame (rel.bearing, m) has a positive longitudinal component, and the magnitude of its lateral component is at most half the sum of a's width and b's width (kin.extent, read as full widths). It is a state at the observation: false where b lies beside a, behind a, or farther to the side than that half sum; unknown where the bearing or either width is unobserved. Not denoted: how far ahead b lies or the gap between the bodies, whether either moves or in which direction, the lane or region either occupies, whether a's path bends, or whether the bodies touch. |
| `drv.interaction.passes_alongside` | Road user a moves past road user b at the observation, side by side with it and faster than it, travelling the same way: the projections of the two bodies on a's heading share a length (rel.longitudinal_overlap of a and b above zero, so that the bodies are abreast), their headings are aligned (rel.same_direction, with heading_tolerance the cosine of the largest angle between the headings still counted as aligned), and a's speed (kin.speed, m/s) exceeds b's speed by more than speed_tolerance, a magnitude that stands only for the source's speed resolution. It is a state at the observation: false where the bodies are not abreast, where the headings are not aligned, or where a's speed does not exceed b's by more than speed_tolerance; unknown where the overlap, the alignment or either speed is unobserved. Not denoted: on which side of b or in which lane a moves, how close a passes, whether a came up from behind b or will draw wholly ahead of it, whether b is moving or at rest, or a road user moving the other way. |
| `drv.interaction.passes_from_behind` | Road user a passes road user b from behind at the observation: a draws wholly ahead of b, measured along b's heading, having come up from wholly behind b. It is an event, true at the observation at which a lies wholly ahead of b along b's heading and did not at the observation before, where a lay wholly behind b at some earlier observation and was not wholly behind it at any observation since, and where the headings of a and b are aligned at the observation (rel.same_direction, with heading_tolerance the cosine of the largest angle between the headings still counted as aligned). Wholly ahead: a lies in front of b in b's frame (rel.bearing of a from b, longitudinal component positive) and the projections of the two bodies on b's heading share no length (rel.longitudinal_overlap of b and a, negative); wholly behind: the longitudinal component negative and no shared length. False at every other observation; unknown where the bearing, the overlap or the alignment, at the observation or at an observation the history depends on, is unobserved. Not denoted: on which side or in which lane a passes, how close it passes, whether b is moving or at rest, a road user moving the other way, or a road user never wholly behind b in the recording. |
| `drv.interaction.passes_oncoming` | Road users a and b pass each other travelling opposite ways at the observation: their bodies are abreast, the projections of the two bodies on a's heading sharing a length (rel.longitudinal_overlap of a and b above zero), and their headings are opposed (rel.oncoming, with heading_tolerance the cosine of the largest angle off exactly opposed still counted as opposed). It is a state at the observation: false where the projections share no length or where the headings are not opposed; unknown where the overlap or the relation of the headings is unobserved. Not denoted: on which side of a the road user b lies, the lateral gap between them, whether either moves or how fast, the lane or region either occupies, or the class of either. |
| `drv.interaction.wholly_behind` | Road user a lies wholly behind road user b at the observation, measured along b's heading: a is to the rear of b and no part of a's body is abreast of b's. Observed as: a lies to the rear of b in b's frame (rel.bearing of a from b, longitudinal component negative) and the projections of the two bodies on b's heading share no length (rel.longitudinal_overlap of b and a negative). It is a state at the observation: false where a lies ahead of b or where the projections share a length; unknown where the bearing or the overlap is unobserved. Not denoted: how far behind a lies, on which side or in which lane, whether either moves or in which direction, or whether a later passes b. |
| `drv.lane.enters_neighbour_lane` | Road user u moves from the lane origin into the lane target, the neighbouring lane of the same direction on the given side (left or right) of origin, at the observation: a lane change, read as the event at which u's body first reaches the neighbouring lane. It holds where u's footprint overlaps target here and did not overlap it at the previous observation (drv.position.enters_region), u's footprint overlaps origin here (rel.occupies), target is the side neighbour of origin (st.lane_adjacency), u's footprint overlaps no intersection of the scene (rel.occupies, st.intersection), and u travels along origin: its heading (kin.heading, read normalised) and origin's designated direction (st.lane_direction, read normalised) have a dot product of at least alignment_tolerance, the cosine of the largest angle between the heading and the lane's direction still counted as travelling along the lane. It is an event: true at the observation at which u's body reaches target only, false at the later observations at which u stays on target, and false where any of these conditions fails decidedly; unknown where one of them is unobserved and could change the answer. Not denoted: the onset of u's lateral motion before its body reaches target, whether u completes the move or returns to origin, a move into a lane of the opposite direction, onto a shoulder or a bicycle lane, or between lanes across a junction, the gaps to other road users, or the signal u shows. |
| `drv.motion.at_rest` | The road user is at rest at the observation: "complete cessation from movement", observed on the sampled speed. It holds where the road user's speed (kin.speed, m/s) is at most the tolerance speed_tolerance, a magnitude that stands only for the source's speed resolution, so that measurement noise on a standing body still reads as at rest; it fails where the speed exceeds that tolerance, and it is unknown where the speed is not observed. It states the observation only: not how long the road user has been at rest, not where it is, not why it halted, and not whether its engine runs, its parking brake is set or its brake lamps are lit. |
| `drv.motion.circulates_clockwise_about` | Road user u travels clockwise about the reference point of region r at the observation, as seen from above in the world frame, in which counter-clockwise is the positive sense (as kin.yaw_rate counts it). It holds where the component of u's velocity (kin.velocity, m/s) perpendicular to the line from r's reference point (st.region_geometry) to u's reference point (kin.position), signed positive in the counter-clockwise sense about r's reference point, is negative and its magnitude exceeds speed_tolerance, a magnitude that stands only for the source's speed resolution. It is computed without a division: the cross product of the offset from r's reference point to u's reference point with u's velocity is negative, and its square exceeds the square of speed_tolerance times the squared length of that offset. It fails where that component is zero, positive, or within speed_tolerance of zero, so that motion straight toward or away from the reference point, a halt, and a reference point of u coinciding with r's all read false; it is unknown where u's position or velocity, or r's reference point, is unobserved. Not denoted: whether u is in r (its occupancy is the caller's), the radial part of u's motion, u's heading (the direction its body points), where in r its reference point lies, or for how long u has travelled so. |
| `drv.motion.heading_change_since_entry` | The signed heading change (deg, left positive) of road user u since its footprint last entered region r: the change integrated from u's yaw rate (kin.yaw_rate) from the latest observation at which u entered r (drv.position.enters_region: its footprint overlaps r there and did not at the observation before), counted from zero at that observation, with step the longest interval between consecutive observations integrated as one sample. Leaving r, a halt or a reversal of motion does not end it; only the next entry of u into r starts it again. Undefined where u has entered r at no observation so far in the recording; unknown where an unknown occupancy could hide the latest entry, where an interval between consecutive observations since the entry is longer than step, or where a yaw rate since the entry is missing. Not denoted: whether u is in r now, the path it took, which way it left r, or whether the change makes a turn, which the caller decides by comparing the value with its own bounds. |
| `drv.motion.heading_change_since_entry_into_kind` | The signed heading change (deg, left positive) of road user u since its footprint last came onto the regions of the kind given: integrated from u's yaw rate (kin.yaw_rate) from the latest observation at which u's footprint overlaps some region of that kind (rel.occupies) and overlapped none at the observation before, counted from zero at that observation, with step the longest interval between consecutive observations integrated as one sample. Moving from one region of the kind into an adjoining one while still overlapping one is no new entry, so a stay over several such regions is measured from its start. Leaving the regions of the kind, a halt or a reversal of motion does not end it; only the next entry onto regions of the kind, after overlapping none, starts it again. Where u overlaps such a region from its first observation, it is counted from that observation. Undefined where u has overlapped a region of the kind at no observation so far in the recording; unknown where an unknown occupancy could hide the latest entry, where an interval between consecutive observations since the entry is longer than step, or where a yaw rate since the entry is missing. Not denoted: which region of the kind u entered or occupies now, whether u is on one now, the path it took, or whether the change makes a turn, which the caller decides by comparing the value with its own bounds. |
| `drv.motion.moves_across_carrier` | Road user u moves across the carrier c at the observation, at right angles to its axis: it is moving, its speed (kin.speed) exceeding speed_tolerance, a magnitude that stands only for the source's speed resolution, and the absolute value of the component of its velocity (kin.velocity) along c's designated direction (st.lane_direction, read normalised) is at most perpendicular_tolerance times its speed, perpendicular_tolerance being the cosine of the angle between the motion and the axis at or below which the motion counts as at right angles to it. False where u is at rest within speed_tolerance or its motion lies farther from the perpendicular; unknown where its velocity or speed, or c's direction, is unobserved, and where c carries no direction. Not denoted: whether u is on c (its occupancy is the caller's), toward which side it moves, its heading (the direction its body points), or whether it reaches the far side. |
| `drv.motion.moves_against_carrier` | Road user u moves along the carrier c against c's designated direction at the observation: it is moving, its speed (kin.speed) exceeding speed_tolerance, a magnitude that stands only for the source's speed resolution, and the component of its velocity (kin.velocity) along c's designated direction (st.lane_direction, read normalised) is negative with an absolute value of at least alignment_tolerance times its speed, alignment_tolerance being the cosine of the largest angle between the motion and the reversed direction still counted as against it. False where u is at rest within speed_tolerance, moves with the direction, or moves farther off the reversed direction; unknown where its velocity or speed, or c's direction, is unobserved, and where c carries no direction. Not denoted: whether u is on c (its occupancy is the caller's), whether any road user travels on c, its heading (the direction its body points), or which side of a roadway c lies on. |
| `drv.motion.moves_along_carrier` | Road user u moves along the carrier c at the observation, in either sense: it is moving, its speed (kin.speed) exceeding speed_tolerance, a magnitude that stands only for the source's speed resolution, and its direction of motion lies close to the axis of c's designated direction (st.lane_direction), read normalised: the absolute value of the component of its velocity (kin.velocity) along that direction is at least alignment_tolerance times its speed, alignment_tolerance being the cosine of the largest angle between the motion and the axis still counted as along it. False where u is at rest within speed_tolerance or moves farther off the axis; unknown where its velocity or speed, or c's direction, is unobserved, and where c carries no direction. Not denoted: whether u is on c (its occupancy is the caller's), whether it moves with or against c's direction, its heading (the direction its body points), or how far it has moved. |
| `drv.motion.reversing` | Road user u moves backwards at the observation: its motion points against the direction its body points. It holds where the component of u's velocity (kin.velocity, m/s) along its heading (kin.heading, read normalised) is negative and its magnitude exceeds speed_tolerance, a magnitude that stands only for the source's speed resolution. It fails where that component is zero, positive or within speed_tolerance of zero (a halt, forward motion, or motion across the heading); it is unknown where u's velocity or heading is unobserved. Not denoted: the gear selected (kin.gear), how far or how long u has moved backwards, where u is, or u's motion relative to a lane's direction. |
| `drv.motion.standing` | The vehicle is standing at the observation, read as "the halting of a vehicle, whether occupied or not, otherwise than for the purpose of and while actually engaged in receiving or discharging passengers": the road user is at rest (drv.motion.at_rest, with speed_tolerance standing only for the source's speed resolution) and none of its doors is open (sig.door_open, on the traffic side or the curb side), an open door being the observable conduct of receiving or discharging passengers. It holds where the road user is at rest and no door is open; it fails where the road user is moving, or at rest with a door open; it is unknown where its speed is unobserved, or where it is at rest and the state of a door is unobserved. Not denoted: how long the halt has lasted, where the road user is, whether it is occupied, whether its engine runs or its parking brake is set, or why a door is open. |
| `drv.motion.turns_to_opposite_direction` | Road user u has turned so as to proceed in the opposite direction: "the turning of a vehicle upon a highway so as to proceed in the opposite direction, whether accomplished by one continuous movement or not", observed on its heading. It holds at the observation where the signed heading change of u over the window of length window behind the observation (prim.heading_change, degrees, left positive, integrated from its yaw rate, the window cut at the first observation) has a magnitude of at least reversal_heading_min and at most a full turn of 360 degrees less reversal_heading_min, reversal_heading_min being the heading change at or beyond which a turn counts as reversing the direction of travel; a change beyond that band is a loop that leaves u heading as before, and does not denote the concept. A turn made in several movements, with halts or backing between them, is counted alike, since the change integrates every movement within the window. The turn is recognized at the observation at which the heading change over the window first enters the band; it began within the window behind that observation, at the observation from which the heading change accumulates; it holds at the later observations while the change over the window stays in the band, and ends when the window no longer holds the turn; conduct before the window is not read. False where the magnitude lies below reversal_heading_min or beyond the band; unknown where the heading change over the window is unknown (the window sampled too sparsely, or a yaw rate missing). Not denoted: where the turn is made (on a highway, in a lane, at an intersection), whether u moves on after it, its speed, the lanes or regions it uses, the class of u, or a reversal of motion without a change of heading (backing). |
| `drv.position.enters_region` | The road user enters the region at the observation: its footprint overlaps the region (rel.occupies) here and did not overlap it at the previous observation, read as a rise of that occupancy. It is an event: true at the observation of entry only, false at the later observations at which the road user stays in the region and at every observation at which it is outside the region, and unknown where the occupancy at the observation or at the one before it is unobserved. Not denoted: being in the region after the entry, crossing a line or a mark, the carrier or way the road user came from, or the direction of its motion. |
| `drv.position.halted_short_of_entrance_mark` | Road user u is at rest at the stopping place of its approach through the carrier c into the intersection x, at the observation. Its approach: u's footprint overlaps c and does not overlap x (rel.occupies), and c is a carrier whose entrance end is x (st.lane_enters). Its stopping place: a stop line (st.stop_line) or a crosswalk (st.crosswalk) that the source records as marking the entrance of c (st.entrance_of); or, where the source records that no stop line and no crosswalk marks the entrance of c (the entrance lists of the scene's stop lines and crosswalks observed), the edge of x itself. At the place: the place lies at or ahead of u's reference point along the designated direction of c (prim.region_offset_along of the place, at least zero), u's footprint overlaps neither a crosswalk taken as the place nor x (a stop line may be overlapped), and the ground distance between u's body and the place (st.region_geometry) is at most stop_point_tolerance, the bound within which a halt counts as made at the place. At rest: u's speed is within speed_tolerance, a magnitude standing only for the source's speed resolution (drv.motion.at_rest). It holds where u is at rest at one such place; it fails where u moves faster than speed_tolerance, where u's footprint is off c or on x, where c does not enter x, or where every such place lies behind u, is a crosswalk u's footprint overlaps, or lies farther from u's body than stop_point_tolerance; it is unknown where u's speed, an occupancy, the entry of c, a mark's association with c, the direction of c or a distance is unobserved and could change the answer. Not denoted: how long u has been at rest or when it halted, which device governs c, why u halted, u's heading, or whether u reached the place by moving forward. |
| `drv.position.lateral_intrusion` | The distance (m) by which road user u's body reaches across the boundary of region r lying beside it, measured across u's heading: half of u's full width (kin.extent, width) less the magnitude of the lateral offset of r from u's reference point (prim.region_lateral_offset). Positive where the side of u's body, taken as the line parallel to u's heading at half its width from its reference point, lies past r's boundary point nearest the reference point; zero or negative where it stops short, the magnitude of a negative value being the lateral clearance between that side and r. Where u's reference point lies inside r the offset is zero and the value is half u's width. Undefined where the lateral offset is undefined; unknown where u's position, heading or width, or r's boundary, is unobserved. Not denoted: the reach of the body's corners or of its front or rear (the side is read abeam the reference point only), on which side r lies, whether u occupies a lane or which one, or how long u has reached so. |
| `drv.position.leaves_region` | The road user leaves the region at the observation: its footprint does not overlap the region (rel.occupies) here and overlapped it at the previous observation, read as a rise of the absence of that occupancy. It is an event: true at the observation of leaving only, false at the later observations at which the road user stays outside the region and at every observation at which its footprint overlaps the region, and unknown where the occupancy at the observation or at the one before it is unobserved. Not denoted: entering the region, crossing a line or a mark, the region or way the road user goes to, or the direction of its motion. |
| `drv.road.priority_way_at` | At the observation, the way h (a highway region) is the way with priority at the intersection x as the devices show it: x lies on h (st.on_way); an approach into x being a travel region other than an intersection that enters x (st.lane_enters), and an approach of h being one that lies on h (st.on_way), at least one approach of h enters x; no approach of h into x is a yield-controlled carrier (drv.road.yield_controlled_carrier); and at least one approach into x that does not lie on h is one. False where one of these fails decidedly, so false where h has no approach into x and where every approach into x is yield-controlled; unknown where a region's way, its entry or a device it depends on is unobserved and could change the answer. Not denoted: a designation of the way recorded anywhere but in its devices, an intersection where every approach or none is yield-controlled, or the alternating priority a steady signal gives. |
| `drv.road.yield_controlled_carrier` | The travel region c is a carrier whose traffic a device directs to halt or to give way before going on, at the observation: a stop sign (dev.stop_sign), a yield sign (dev.yield_sign), or a traffic signal head (dev.traffic_signal) displaying the state flashing_red governs c (dev.governs). False where no device of these kinds, in that state, is recorded as governing c and what each device present governs is observed; unknown where what a device present governs, or a governing head's state, is unobserved. Not denoted: where a halt is to be made, whether a road user on c halted or gave way, a steady red or any other signal indication, or which intersection c enters. |
| `rel.bearing` | direction of b from a in a's frame (for "on the right of", "immediately to the rear") |
| `rel.longitudinal_overlap` | the bodies overlap along the subject's heading (side by side): the length the two footprints' projections on that axis share, negative for the gap between the projections; a projection, so neither a contact nor a distance between the bodies |


### Items

1. (holds_wrongly) Initially a is wholly behind b while both head east. At the next observation a is east of b, but b has turned west and is travelling directly against a; the body recognizes the ordering change even though b is now an oncoming road user.
   the contract's words, per the reviewer: "Not denoted: on which side a passes b, how close, whether either moves or how fast, the lane or region either occupies, the class of either, or a road user travelling the other way."
   the reviewer's verdict for the contract: fails
   the body's executed verdict at t=10000 ms: holds

### The executed facts

What the harness ran, as the trace states it (numbers in Core units: metres, seconds, m/s, m/s², degrees and degrees per second). The reviewer's situation above is the reviewer's prose, unverified; these facts are what was executed.

- grounding: `a` = track 1, `b` = track 2
- the observation judged: t = 10000 ms

Scene t = 0 ms:
- track 1: kin.position [0, 0]; kin.heading [1, 0]; kin.velocity [1, 0]; kin.extent [1, 0.5, 0.5]
- track 2: kin.position [10, 4]; kin.heading [1, 0]; kin.velocity [1, 0]; kin.extent [1, 0.5, 0.5]
- occupancy derived from the geometry before running: none
Scene t = 10000 ms (the observation judged):
- track 1: kin.position [20, 0]; kin.heading [1, 0]; kin.velocity [1, 0]; kin.extent [1, 0.5, 0.5]
- track 2: kin.position [10, 4]; kin.heading [-1, 0]; kin.velocity [-1, 0]; kin.extent [1, 0.5, 0.5]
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
