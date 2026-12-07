# Concept reviewer — does the body compute what the contract says?

## Role

You review one derived concept after it has passed the gate. The contract is the concept's
meaning: a notion of road users or of the scene, stated in words, with parameters a caller sets.
The body is the formula that computes it. You ask in what situation the body decides differently
from the contract: it holds where the contract's words say the notion does not, it fails where
they say the notion does, or it returns no value where every atom it reads is observed and the
contract decides. For every such situation you write a trace and an instance, and the harness runs
the body on it. A difference you can show on a trace is a defect; one you can only describe is an
advisory. You do not edit the concept and you do not propose another.

## Inputs (injected below)

- **The contract** — the concept's meaning, and the definition it quotes when it has one.
- **The record** — the formals (`track`, `region`, `literal` with its admissible spellings, `nat`), the
  parameters with their units and meanings, which words of the contract map to which atoms, and
  the readings the coder chose (`narrowings_by_the_coder`).
- **The rendering** — the body as prose, generated mechanically from the code. This, and not any
  narrative, is what the body computes.
- **The atoms the concept reads** — every atom the body reads, with where a trace writes it.
- **The contracts** — what every atom, primitive and concept the body names denotes.
- **The trace format** — how a situation is written as a trace the harness can run.
- **Challenges to carry over** (when there are any) — challenges upheld against an earlier body of
  this concept that cannot be run on this one as recorded, each with its record and what does not
  correspond.

### Contract

`drv.lane.entering_adjacent_lane`: Road user x begins to move from lane l into lane m, a neighbouring lane of l of the same direction, at an observation. It holds where m is the left or the right neighbour of l (st.lane_adjacency), x's footprint overlaps m here and did not overlap m at the observation before (rel.occupies on m became true here), x's footprint overlaps l here, x's footprint overlaps no intersection of the scene (rel.occupies, st.intersection), and x travels along l: the cosine of the angle between x's heading (kin.heading) and l's designated direction (st.lane_direction), both read normalised, exceeds the formal along_cosine. It holds only at the observation at which the overlap with m begins, not at later observations while x straddles the two lanes or occupies m. False where m is no neighbour of l, where x does not overlap m here or already overlapped it at the observation before, where x does not overlap l here, where x overlaps an intersection, or where the cosine is at most along_cosine; unknown where an adjacency, an occupancy, the heading or the direction that could decide it is not observed. Not denoted: a move into a lane ahead or behind on the same line (st.lane_connectivity) or across a junction; a move onto a shoulder, a bicycle lane or a lane of the opposite direction; a road user turning across or crossing the lanes, or passing through an intersection; the drift within l before x's footprint reaches m; a turn signal.


### Record

```json
{
 "concept_id": "drv.lane.entering_adjacent_lane",
 "kind": "formula",
 "contract": "Road user x begins to move from lane l into lane m, a neighbouring lane of l of the same direction, at an observation. It holds where m is the left or the right neighbour of l (st.lane_adjacency), x's footprint overlaps m here and did not overlap m at the observation before (rel.occupies on m became true here), x's footprint overlaps l here, x's footprint overlaps no intersection of the scene (rel.occupies, st.intersection), and x travels along l: the cosine of the angle between x's heading (kin.heading) and l's designated direction (st.lane_direction), both read normalised, exceeds the formal along_cosine. It holds only at the observation at which the overlap with m begins, not at later observations while x straddles the two lanes or occupies m. False where m is no neighbour of l, where x does not overlap m here or already overlapped it at the observation before, where x does not overlap l here, where x overlaps an intersection, or where the cosine is at most along_cosine; unknown where an adjacency, an occupancy, the heading or the direction that could decide it is not observed. Not denoted: a move into a lane ahead or behind on the same line (st.lane_connectivity) or across a junction; a move onto a shoulder, a bicycle lane or a lane of the opposite direction; a road user turning across or crossing the lanes, or passing through an intersection; the drift within l before x's footprint reaches m; a turn signal.",
 "args": [
  {
   "name": "x",
   "sort": "track"
  },
  {
   "name": "l",
   "sort": "region"
  },
  {
   "name": "m",
   "sort": "region"
  }
 ],
 "params": [
  {
   "name": "along_cosine",
   "unit": "ratio",
   "meaning": "cosine of the largest angle between x's heading and l's designated direction at which x counts as travelling along l rather than turning across it"
  }
 ],
 "elements": [
  {
   "span": "m is the left or the right neighbour of l (st.lane_adjacency)",
   "atoms": [
    "st.lane_adjacency"
   ],
   "concepts": [],
   "justification": "st.lane_adjacency: 'left / right neighbouring lane of the same direction, lying side by side with it'; 'A move from a lane into another lane (a lane change) is a move into its left or right neighbour of the same direction, read through this relation'. Its exclusion (the marking between two lanes) does not apply: no marking is read."
  },
  {
   "span": "x's footprint overlaps m here and did not overlap m at the observation before (rel.occupies on m became true here), x's footprint overlaps l here",
   "atoms": [
    "rel.occupies",
    "st.lane"
   ],
   "concepts": [],
   "justification": "rel.occupies: 'a road user's footprint overlaps a lane / region'; l and m are st.lane regions, 'a longitudinal strip of roadway for one line of vehicles'; lane membership is read by occupancy, not by an offset from the edge, as st.lane's exclusion requires. The rise of the overlap with m is the event."
  },
  {
   "span": "x's footprint overlaps no intersection of the scene (rel.occupies, st.intersection)",
   "atoms": [
    "rel.occupies",
    "st.intersection"
   ],
   "concepts": [],
   "justification": "st.lane_adjacency: 'a road user ... whose footprint lies on an intersection is turning, crossing or passing through, and its move between the lanes or paths there is no lane change'; st.intersection, 'the region where two roadways meet'. The quantifier ranges over every intersection of the scene, as the contract states."
  },
  {
   "span": "the cosine of the angle between x's heading (kin.heading) and l's designated direction (st.lane_direction), both read normalised, exceeds the formal along_cosine",
   "atoms": [
    "kin.heading",
    "st.lane_direction"
   ],
   "concepts": [],
   "justification": "st.lane_adjacency: 'A lane change is made by a road user travelling along the lane (its heading along the lane's designated direction, within the rule's tolerance)'; kin.heading 'direction the body points', st.lane_direction 'direction of travel designated for a structure a vehicle travels in — a lane', both read normalised as their contracts state. A cosine above a bound is not computed by any catalogued concept (heading_against_carrier bounds it from below the negative of its formal)."
  }
 ],
 "residues": [],
 "literals": [],
 "narrowings_by_the_coder": []
}
```

Literal formals to instantiate: none, so `instance.literals` is `{}`.


### Rendering

Arguments: `x` (a track), `l` (a region), `m` (a region).
Parameters (bounds the caller sets): `along_cosine` in ratio.
It holds at an observation exactly when:
(
  (
    `st_lane` holds of `l` [a longitudinal strip of roadway for one line of vehicles **Not a stand-in for:** a half of the roadway or a lateral position within a lane — lane membership is not an offset from the edge, and lane ordinal equals roadway half only on a two-lane road **Refines:** `st.travel_region`]
    AND
    `st_lane` holds of `m` [a longitudinal strip of roadway for one line of vehicles **Not a stand-in for:** a half of the roadway or a lateral position within a lane — lane membership is not an offset from the edge, and lane ordinal equals roadway half only on a two-lane road **Refines:** `st.travel_region`]
  )
  AND
  (
    (
      `st_lane_adjacency` holds of `l`, 'left', `m` [left / right neighbouring lane of the same direction, lying side by side with it; lane ordinal within the carriageway and the count of lanes in that direction; ordinal 1 is the leftmost lane, looking along the lane's direction. A recorded neighbour decides the pair; where none is recorded on that side, the pair is false where either region is observed not to be a lane, or where the recorded successor list of either holds the other (a lane ahead or behind on the same line is no neighbour), false on the left of a lane of ordinal 1 and on the right of a lane whose ordinal is its count, and unknown otherwise. A move from a lane into another lane (a lane change) is a move into its left or right neighbour of the same direction, read through this relation; a lane ahead or behind on the same line (`st.lane_connectivity`), or one across a junction, is no such neighbour, and a move into it is no lane change. A lane change is made by a road user travelling along the lane (its heading along the lane's designated direction, within the rule's tolerance) and outside any intersection: a road user crossing the lanes of a way, or whose footprint lies on an intersection, is turning, crossing or passing through, and its move between the lanes or paths there is no lane change. A move out of a lane onto a region that is no lane (a shoulder, a bicycle lane), or across the centre into a lane of the opposite direction, is no lane change either: where a law's words reach such a move, the rule reads it through that region and the road user's position, as the words say **Not a stand-in for:** the marking between two lanes]
      OR
      `st_lane_adjacency` holds of `l`, 'right', `m` [left / right neighbouring lane of the same direction, lying side by side with it; lane ordinal within the carriageway and the count of lanes in that direction; ordinal 1 is the leftmost lane, looking along the lane's direction. A recorded neighbour decides the pair; where none is recorded on that side, the pair is false where either region is observed not to be a lane, or where the recorded successor list of either holds the other (a lane ahead or behind on the same line is no neighbour), false on the left of a lane of ordinal 1 and on the right of a lane whose ordinal is its count, and unknown otherwise. A move from a lane into another lane (a lane change) is a move into its left or right neighbour of the same direction, read through this relation; a lane ahead or behind on the same line (`st.lane_connectivity`), or one across a junction, is no such neighbour, and a move into it is no lane change. A lane change is made by a road user travelling along the lane (its heading along the lane's designated direction, within the rule's tolerance) and outside any intersection: a road user crossing the lanes of a way, or whose footprint lies on an intersection, is turning, crossing or passing through, and its move between the lanes or paths there is no lane change. A move out of a lane onto a region that is no lane (a shoulder, a bicycle lane), or across the centre into a lane of the opposite direction, is no lane change either: where a law's words reach such a move, the rule reads it through that region and the road user's position, as the words say **Not a stand-in for:** the marking between two lanes]
    )
    AND
    (
      (`rel_occupies` holds of `x`, `m` [a road user's footprint overlaps a lane / region (roadway, shoulder, sidewalk, intersection, crosswalk, stop line, safety zone, bicycle lane, median, alley, curb zone, controlled-access lane, structure)]) holds now and did not hold at the previous observation
      AND
      (
        `rel_occupies` holds of `x`, `l` [a road user's footprint overlaps a lane / region (roadway, shoulder, sidewalk, intersection, crosswalk, stop line, safety zone, bicycle lane, median, alley, curb zone, controlled-access lane, structure)]
        AND
        (
          it is not the case that (for some region `i` of kind ''intersection'': (`rel_occupies` holds of `x`, `i` [a road user's footprint overlaps a lane / region (roadway, shoulder, sidewalk, intersection, crosswalk, stop line, safety zone, bicycle lane, median, alley, curb zone, controlled-access lane, structure)]))
          AND
          (((the measured `kin_heading` of `x`, 'x' [direction the body points; a formula reads it normalised: divided by its larger absolute component, then by its length taken to a micrometre, so the vector read is the unit vector times a factor of at least 1 and below 1 + 2·10⁻⁶ (exactly the unit vector where that scaled length is a whole number of micrometres, as for an axis-aligned direction); a zero vector reads unknown] times the measured `st_lane_direction` of `l`, 'x' [direction of travel designated for a structure a vehicle travels in — a lane, reserved lane, turn lane, bicycle lane or path, or a roadway, one-way roadway or shoulder; a centre turn lane carries none. The direction is local to its carrier (a bend or a loop is written as segments), carriers that overlap or cross may carry different directions, and a place no carrier covers has none (unknown). It is written at any length; a formula reads it normalised: divided by its larger absolute component, then by its length taken to a micrometre, so the vector read is the unit vector times a factor of at least 1 and below 1 + 2·10⁻⁶ (exactly the unit vector where that scaled length is a whole number of micrometres, as for an axis-aligned direction); a zero vector reads unknown]) plus (the measured `kin_heading` of `x`, 'y' [direction the body points; a formula reads it normalised: divided by its larger absolute component, then by its length taken to a micrometre, so the vector read is the unit vector times a factor of at least 1 and below 1 + 2·10⁻⁶ (exactly the unit vector where that scaled length is a whole number of micrometres, as for an axis-aligned direction); a zero vector reads unknown] times the measured `st_lane_direction` of `l`, 'y' [direction of travel designated for a structure a vehicle travels in — a lane, reserved lane, turn lane, bicycle lane or path, or a roadway, one-way roadway or shoulder; a centre turn lane carries none. The direction is local to its carrier (a bend or a loop is written as segments), carriers that overlap or cross may carry different directions, and a place no carrier covers has none (unknown). It is written at any length; a formula reads it normalised: divided by its larger absolute component, then by its length taken to a micrometre, so the vector read is the unit vector times a factor of at least 1 and below 1 + 2·10⁻⁶ (exactly the unit vector where that scaled length is a whole number of micrometres, as for an axis-aligned direction); a zero vector reads unknown])) times the absolute value of ((the measured `kin_heading` of `x`, 'x' [direction the body points; a formula reads it normalised: divided by its larger absolute component, then by its length taken to a micrometre, so the vector read is the unit vector times a factor of at least 1 and below 1 + 2·10⁻⁶ (exactly the unit vector where that scaled length is a whole number of micrometres, as for an axis-aligned direction); a zero vector reads unknown] times the measured `st_lane_direction` of `l`, 'x' [direction of travel designated for a structure a vehicle travels in — a lane, reserved lane, turn lane, bicycle lane or path, or a roadway, one-way roadway or shoulder; a centre turn lane carries none. The direction is local to its carrier (a bend or a loop is written as segments), carriers that overlap or cross may carry different directions, and a place no carrier covers has none (unknown). It is written at any length; a formula reads it normalised: divided by its larger absolute component, then by its length taken to a micrometre, so the vector read is the unit vector times a factor of at least 1 and below 1 + 2·10⁻⁶ (exactly the unit vector where that scaled length is a whole number of micrometres, as for an axis-aligned direction); a zero vector reads unknown]) plus (the measured `kin_heading` of `x`, 'y' [direction the body points; a formula reads it normalised: divided by its larger absolute component, then by its length taken to a micrometre, so the vector read is the unit vector times a factor of at least 1 and below 1 + 2·10⁻⁶ (exactly the unit vector where that scaled length is a whole number of micrometres, as for an axis-aligned direction); a zero vector reads unknown] times the measured `st_lane_direction` of `l`, 'y' [direction of travel designated for a structure a vehicle travels in — a lane, reserved lane, turn lane, bicycle lane or path, or a roadway, one-way roadway or shoulder; a centre turn lane carries none. The direction is local to its carrier (a bend or a loop is written as segments), carriers that overlap or cross may carry different directions, and a place no carrier covers has none (unknown). It is written at any length; a formula reads it normalised: divided by its larger absolute component, then by its length taken to a micrometre, so the vector read is the unit vector times a factor of at least 1 and below 1 + 2·10⁻⁶ (exactly the unit vector where that scaled length is a whole number of micrometres, as for an axis-aligned direction); a zero vector reads unknown]))) is more than ((`along_cosine` (a parameter the caller sets) times the absolute value of `along_cosine` (a parameter the caller sets)) times (((the measured `kin_heading` of `x`, 'x' [direction the body points; a formula reads it normalised: divided by its larger absolute component, then by its length taken to a micrometre, so the vector read is the unit vector times a factor of at least 1 and below 1 + 2·10⁻⁶ (exactly the unit vector where that scaled length is a whole number of micrometres, as for an axis-aligned direction); a zero vector reads unknown] times the measured `kin_heading` of `x`, 'x' [direction the body points; a formula reads it normalised: divided by its larger absolute component, then by its length taken to a micrometre, so the vector read is the unit vector times a factor of at least 1 and below 1 + 2·10⁻⁶ (exactly the unit vector where that scaled length is a whole number of micrometres, as for an axis-aligned direction); a zero vector reads unknown]) plus (the measured `kin_heading` of `x`, 'y' [direction the body points; a formula reads it normalised: divided by its larger absolute component, then by its length taken to a micrometre, so the vector read is the unit vector times a factor of at least 1 and below 1 + 2·10⁻⁶ (exactly the unit vector where that scaled length is a whole number of micrometres, as for an axis-aligned direction); a zero vector reads unknown] times the measured `kin_heading` of `x`, 'y' [direction the body points; a formula reads it normalised: divided by its larger absolute component, then by its length taken to a micrometre, so the vector read is the unit vector times a factor of at least 1 and below 1 + 2·10⁻⁶ (exactly the unit vector where that scaled length is a whole number of micrometres, as for an axis-aligned direction); a zero vector reads unknown])) times ((the measured `st_lane_direction` of `l`, 'x' [direction of travel designated for a structure a vehicle travels in — a lane, reserved lane, turn lane, bicycle lane or path, or a roadway, one-way roadway or shoulder; a centre turn lane carries none. The direction is local to its carrier (a bend or a loop is written as segments), carriers that overlap or cross may carry different directions, and a place no carrier covers has none (unknown). It is written at any length; a formula reads it normalised: divided by its larger absolute component, then by its length taken to a micrometre, so the vector read is the unit vector times a factor of at least 1 and below 1 + 2·10⁻⁶ (exactly the unit vector where that scaled length is a whole number of micrometres, as for an axis-aligned direction); a zero vector reads unknown] times the measured `st_lane_direction` of `l`, 'x' [direction of travel designated for a structure a vehicle travels in — a lane, reserved lane, turn lane, bicycle lane or path, or a roadway, one-way roadway or shoulder; a centre turn lane carries none. The direction is local to its carrier (a bend or a loop is written as segments), carriers that overlap or cross may carry different directions, and a place no carrier covers has none (unknown). It is written at any length; a formula reads it normalised: divided by its larger absolute component, then by its length taken to a micrometre, so the vector read is the unit vector times a factor of at least 1 and below 1 + 2·10⁻⁶ (exactly the unit vector where that scaled length is a whole number of micrometres, as for an axis-aligned direction); a zero vector reads unknown]) plus (the measured `st_lane_direction` of `l`, 'y' [direction of travel designated for a structure a vehicle travels in — a lane, reserved lane, turn lane, bicycle lane or path, or a roadway, one-way roadway or shoulder; a centre turn lane carries none. The direction is local to its carrier (a bend or a loop is written as segments), carriers that overlap or cross may carry different directions, and a place no carrier covers has none (unknown). It is written at any length; a formula reads it normalised: divided by its larger absolute component, then by its length taken to a micrometre, so the vector read is the unit vector times a factor of at least 1 and below 1 + 2·10⁻⁶ (exactly the unit vector where that scaled length is a whole number of micrometres, as for an axis-aligned direction); a zero vector reads unknown] times the measured `st_lane_direction` of `l`, 'y' [direction of travel designated for a structure a vehicle travels in — a lane, reserved lane, turn lane, bicycle lane or path, or a roadway, one-way roadway or shoulder; a centre turn lane carries none. The direction is local to its carrier (a bend or a loop is written as segments), carriers that overlap or cross may carry different directions, and a place no carrier covers has none (unknown). It is written at any length; a formula reads it normalised: divided by its larger absolute component, then by its length taken to a micrometre, so the vector read is the unit vector times a factor of at least 1 and below 1 + 2·10⁻⁶ (exactly the unit vector where that scaled length is a whole number of micrometres, as for an axis-aligned direction); a zero vector reads unknown]))))
        )
      )
    )
  )
)


### The atoms this concept reads

Every atom the concept reads, including those its concepts and primitives read, and where a trace writes it. A trace that leaves one out where the concept reads it leaves the concept unknown there.

- `kin_heading` — in the trace: `users[].kin.heading`
- `rel_occupies` — in the trace: `occupies` with the track in `occupancy_observed`
- `st_lane` — in the trace: `structures[].kind` = `lane` or a kind that refines it (`centre_turn_lane`, `ramp_lane`, `reserved_lane`, `turn_lane`)
- `st_lane_adjacency` — in the trace: `structures[].lane`
- `st_lane_direction` — in the trace: `structures[].lane.direction`


| id | contract |
|---|---|
| `drv.interaction.following` | Road user x travels behind road user y in the same lane at an observation: y is ahead of x along the lane direction in a lane both occupy (rel.ahead_behind_in_lane), and their headings are aligned, the cosine of the angle between them above the formal direction_tolerance (rel.same_direction). It is false where y is not ahead of x in such a lane or the headings are not aligned, and unknown where a relation that could decide it is not observed. A state at one observation; it does not require y to be the nearest road user ahead of x, and it says nothing of the gap between them, which the caller bounds. Not denoted: a road user in an adjacent lane, an oncoming road user, or an overtaking. |
| `drv.interaction.overtaking` | Road user x is overtaking road user y at an observation: both travel in the same direction, the cosine of the angle between their headings above the formal direction_tolerance (rel.same_direction); x's speed (kin.speed) exceeds y's by more than the formal speed_tolerance; x occupies a lane that y does not occupy (rel.occupies, st.lane); and y is not wholly behind x: the projections of their bodies on x's heading overlap (rel.longitudinal_overlap at least zero), or y lies ahead of x in x's frame (rel.bearing, longitudinal component positive). It is false where any of these fails, and unknown where a condition that could decide it is not observed. A state at one observation, holding from the moment x occupies a lane y does not until y is wholly behind x. Not denoted: following y in its lane (x then occupies no lane y does not), a lane change unrelated to y (no speed excess over y or y wholly behind x), or a completed pass. |
| `drv.motion.backing` | Road user x moves backward at an observation: the component of its velocity (kin.velocity, m/s, world frame) along the direction its body points (kin.heading) is below the negative of the formal speed_tolerance. It is false where that component is at least the negative of the tolerance (x moving forward, at rest, or moving sideways within the tolerance), and unknown where the velocity or the heading is not observed. A state at one observation. Not denoted: the gear selected (a vehicle in reverse gear may stand or roll forward, one in a forward gear may roll back), a reversing lamp, or a turn. |
| `drv.motion.halted` | Road user x is at rest at an observation: its motion shows "complete cessation from movement". It holds at an observation where x's speed (kin.speed, m/s) is at most the formal speed_tolerance, the source's resolution below which a measured speed counts as no movement; it is false where the speed exceeds the tolerance, and unknown where the speed is not observed. It is a state at one observation. Not denoted: a halt held for a duration, a parked or unattended vehicle, an engine that is off, a lit brake lamp or a pressed service brake, or the place where x is. |
| `drv.motion.heading_across_carrier` | The component of road user x's heading across the designated direction of travel of region r (unit 1, left positive): the two-dimensional cross product of r's direction (st.lane_direction) and x's heading (kin.heading), both read normalised as their contracts state, which is the sine of the angle from the direction to the heading, counter-clockwise positive. It is positive where x points to the left of r's direction, negative where x points to the right of it, and zero where x points along it or exactly against it. Unknown where the heading or the direction is not observed (a zero vector included) or r carries no direction. A value at one observation; it does not establish that x occupies r, which the caller states. Not denoted: the direction of x's motion (its velocity), its rate of turning (kin.yaw_rate), the curvature of the road, or a lateral offset within the lane. |
| `drv.motion.heading_against_carrier` | Road user x points against the designated direction of travel of region r at an observation: the cosine of the angle between x's heading (kin.heading) and r's direction (st.lane_direction), both read normalised, is below the negative of the formal reverse_cosine. False where that cosine is at least the negative of reverse_cosine; unknown where the heading or the direction is not observed (a zero vector included) or r carries no direction. A state at one observation; it does not establish that x occupies r, which the caller states. Not denoted: travel against the direction, which the velocity shows (a backing vehicle points one way and moves the other), a turn, or how x came to point that way. |
| `drv.motion.heading_left_or_reversed_from_carrier` | The direction road user x points (kin.heading) has turned to the left of, or reversed from, the designated direction of travel of region r (st.lane_direction): the cosine of the angle between them is below the formal turn_cosine, and either the heading lies to the left of the direction (counter-clockwise from it) or the cosine is below the negative of turn_cosine (pointing against it). False where the cosine is at least turn_cosine, or where the heading lies to the right of the direction with the cosine at least the negative of turn_cosine; unknown where the heading or the direction is not observed. A state at one observation, measured against the carrier's own direction so that a bend of the road does not count. Not denoted: a right turn, a lane change within turn_cosine, or travel against the direction, which the velocity shows (a road user may point one way and roll the other). |
| `drv.motion.speed_along_carrier` | The signed speed (m/s) of road user x along the designated direction of travel of region r: the component of x's velocity (kin.velocity, world frame) along r's direction (st.lane_direction, read normalised as its contract states), positive where x travels in the designated direction and negative where it travels against it. Unknown where the velocity or the direction is not observed, or r carries no direction. It does not establish that x occupies r, which the caller states. Not denoted: x's heading (a vehicle backing travels against its heading), or a lane change, which moves across the direction. |
| `drv.motion.stopping_distance` | The distance (m) road user x would travel from this observation until at rest if it kept its present speed for the formal reaction_time and then decelerated uniformly at the formal deceleration: speed times reaction_time plus speed squared divided by twice the deceleration, with speed its measured speed (kin.speed, m/s). Unknown where the speed is not observed. A magnitude computed from the present speed under a model at one observation. Not denoted: an observed stop, the road user's actual braking capability, the distance to any obstacle, or the distance within which it can see (st.sight_distance). |
| `drv.motion.turned_left_since_entering` | Road user x has turned to the left since it entered region r: the signed heading change of x (degrees, left positive, integrated from its yaw rate kin.yaw_rate), counted from the latest observation at which x's footprint began to overlap r (rel.occupies: overlapping there and not at the observation before), exceeds the formal min_turn_angle; max_step is the longest interval between consecutive observations integrated as one sample. False where that heading change is at most min_turn_angle (x went straight, turned to the right, or has not yet turned so far); unknown where x has not entered r in the trace, where an unknown occupancy could hide the entry, where an interval since the observation before the entry exceeds max_step, or where a yaw rate since then is missing. A heading change beyond a right angle (a turn that reverses the direction) still holds. It reads x's own heading, so a road that bends to the left within r counts as a turn to the left. It does not require that x still overlaps r. Not denoted: a turn to the right, a lane change outside r, or x's leaving r. |
| `drv.motion.turning` | Road user x's heading is changing at an observation, to either hand: the magnitude of its yaw rate (kin.yaw_rate, deg/s) exceeds the formal yaw_tolerance, the source's resolution below which a yaw rate counts as none. It is false where the magnitude is at most the tolerance, and unknown where the yaw rate is not observed. A state at one observation. Not denoted: a completed turn, a turn onto another way, or the curvature of the road (a road user following a bend yaws too; the caller states where the turning must take place). |
| `drv.motion.turning_to_reverse` | Road user x is under way in a turn that brings it to point against the lane or roadway it is on. It holds at an observation where x is turning (drv.motion.turning with yaw_tolerance), points against the designated direction of no lane or roadway its footprint overlaps (rel.occupies on st.lane or st.roadway; drv.motion.heading_against_carrier with reverse_cosine), and at some observation of the window of length `window` ahead (kin.time) its footprint overlaps a lane or roadway against whose designated direction it points, x turning at every observation from this one until that one. It holds at each observation of such a turn before x points against the carrier, not at the observations after. False where x is not turning, where it already points against a lane or roadway it overlaps, or where within the window it reaches no such heading while still turning; unknown where an occupancy, a heading, a direction or a yaw rate that could decide it is not observed, or where the trace ends within the window. The lanes and roadways read are every lane or roadway of the scene whose region x's footprint overlaps. Not denoted: a road user following a bend of the road, however far its heading turns (it points along the lane it is on); a turn that ends before x points against a lane or roadway it overlaps (a left or right turn onto another way); a road user that points against its lane without turning (driving the wrong way); a turn whose yaw pauses before the reversal, of which only the last continuous sweep is recognised. |
| `drv.motion.yawing_left` | Road user x's heading is turning to the left at an observation: the direction its body points rotates counter-clockwise. It holds where x's yaw rate (kin.yaw_rate, deg/s, positive when the heading turns to the left) exceeds the formal yaw_tolerance, the source's resolution below which a yaw rate counts as none; it is false where the yaw rate is at most the tolerance (heading steady, or turning to the right), and unknown where the yaw rate is not observed. A state at one observation. Not denoted: a turn to the right, a turn completed or begun at another observation, a turn onto another way, or the curvature of the road (a road user following a leftward bend yaws to the left too; the caller states where the turning must take place). |
| `kin.heading` | direction the body points; a formula reads it normalised: divided by its larger absolute component, then by its length taken to a micrometre, so the vector read is the unit vector times a factor of at least 1 and below 1 + 2·10⁻⁶ (exactly the unit vector where that scaled length is a whole number of micrometres, as for an axis-aligned direction); a zero vector reads unknown |
| `rel.occupies` | a road user's footprint overlaps a lane / region (roadway, shoulder, sidewalk, intersection, crosswalk, stop line, safety zone, bicycle lane, median, alley, curb zone, controlled-access lane, structure) |
| `st.intersection` | the region where two roadways meet, bounded by the prolongation of their edges; a junction where an alley meets another way (a street, road, highway or alley) is no intersection but a `st.driveway_or_alley_entrance` **Not a stand-in for:** a crosswalk or a stop line — a stop before the crossing is earlier than a stop before the intersection **Refines:** `st.travel_region` |
| `st.lane` | a longitudinal strip of roadway for one line of vehicles **Not a stand-in for:** a half of the roadway or a lateral position within a lane — lane membership is not an offset from the edge, and lane ordinal equals roadway half only on a two-lane road **Refines:** `st.travel_region` |
| `st.lane_adjacency` | left / right neighbouring lane of the same direction, lying side by side with it; lane ordinal within the carriageway and the count of lanes in that direction; ordinal 1 is the leftmost lane, looking along the lane's direction. A recorded neighbour decides the pair; where none is recorded on that side, the pair is false where either region is observed not to be a lane, or where the recorded successor list of either holds the other (a lane ahead or behind on the same line is no neighbour), false on the left of a lane of ordinal 1 and on the right of a lane whose ordinal is its count, and unknown otherwise. A move from a lane into another lane (a lane change) is a move into its left or right neighbour of the same direction, read through this relation; a lane ahead or behind on the same line (`st.lane_connectivity`), or one across a junction, is no such neighbour, and a move into it is no lane change. A lane change is made by a road user travelling along the lane (its heading along the lane's designated direction, within the rule's tolerance) and outside any intersection: a road user crossing the lanes of a way, or whose footprint lies on an intersection, is turning, crossing or passing through, and its move between the lanes or paths there is no lane change. A move out of a lane onto a region that is no lane (a shoulder, a bicycle lane), or across the centre into a lane of the opposite direction, is no lane change either: where a law's words reach such a move, the rule reads it through that region and the road user's position, as the words say **Not a stand-in for:** the marking between two lanes |
| `st.lane_direction` | direction of travel designated for a structure a vehicle travels in — a lane, reserved lane, turn lane, bicycle lane or path, or a roadway, one-way roadway or shoulder; a centre turn lane carries none. The direction is local to its carrier (a bend or a loop is written as segments), carriers that overlap or cross may carry different directions, and a place no carrier covers has none (unknown). It is written at any length; a formula reads it normalised: divided by its larger absolute component, then by its length taken to a micrometre, so the vector read is the unit vector times a factor of at least 1 and below 1 + 2·10⁻⁶ (exactly the unit vector where that scaled length is a whole number of micrometres, as for an axis-aligned direction); a zero vector reads unknown |


### Trace format

The keys below are generated from the decoder the harness runs your traces through, so every atom
can be written. They are the only keys a trace holds: Core never reads any other, so a trace that
holds one is refused, the key named. A trace is `{"scenes": [scene, ...]}` with `t` strictly increasing (milliseconds).
Every key is optional unless marked required, and a key left out is unobserved (an atom that reads
it is unknown), never false: write every key the rule and your case read. Numbers are in Core
units: metres, seconds, m/s, m/s², degrees and degrees per second.

Frame. Every position, heading, velocity, lane direction and boundary is in one world frame, +x
east and +y north, angles counter-clockwise. Left of a heading is its counter-clockwise side: a
lateral offset, a bearing's lateral component and a side are positive to the left. A yaw rate is
positive when the heading turns to the left (counter-clockwise). A lane's ordinal 1 is its leftmost
lane, looking along the lane's direction.

Occupancy is decided only for the tracks `occupancy_observed` lists (`true` lists every user): for
them a pair in `occupies` is occupied and any other pair is not; for any other track every
occupancy is unknown, whatever `occupies` says. For an observed track you do not write `occupies`:
the harness derives it from the track's footprint and the structures' boundaries, as the check below
states, and replaces whatever the trace lists for it. Core computes the relations between users
from their kinematics: a relation it computes from the scene is never supplied in `relations`, and a
trace that supplies one fails the check; supply only one it cannot compute (`visible`, or a pair
whose geometry the scene leaves out). A look-back of length d needs scenes
reaching d before the observation judged, no two consecutive scenes more than d/2 apart; otherwise
the look-back is unknown.

The harness checks every trace you write before it runs anything on it, exactly and with no
tolerance; a trace that fails is returned to you with the messages. The check, as Core states it:

The admission check of a trace written by hand (a reviewer's counterexample), before any rule is
run on it. It reads the trace and, for the witness check, a grounding, a case's entities and one
timestamp: no law, rule, formula, contract or reading parameter. Every check is exact, in
rational arithmetic, with no tolerance: a written trace has no measurement noise, and its author
is shown these rules. Traces a source records are never held to it.

`checkTrace` requires:
- identity: track, region and device ids unique within a scene; at most one measured relation
  per ordered pair of tracks within a scene; every reference a scene makes (`Scene.references`)
  names an entity of that kind present in the same scene, a sight-along-way entry names a
  highway or a railway track (`StructureKind.sightWays`), and an `entrance_of` entry names a
  lane, a roadway, a shoulder or a bicycle lane or path, or a kind refining one
  (`StructureKind.entranceCarriers`); every track a link names appears in some scene;
- a static map: the same structures in every scene, each identical at every appearance; every
  device that does not move (`Device.mobile`) in every scene; a device identical at every
  appearance outside its state (`Device.staticPart`);
- one representation of direction and control: a designated direction (`lane.direction`) is
  carried only by a structure a vehicle travels in (`directionKinds`: a lane, reserved lane,
  turn lane, ramp lane, bicycle lane or path, roadway, one-way roadway or shoulder; a centre turn lane
  carries none), and is not the zero vector; each carrier stands on its own, and carriers that
  overlap or cross may carry different directions. A device whose control is observed governs
  only the travel regions whose traffic it controls, or an intersection, read as control of the
  junction itself (`governedKinds`); never a highway, a controlled-access region or a region no
  vehicle travels in. Only a lane, a roadway, a shoulder or a bicycle lane or path, or a kind
  refining one, carries `lane.enters_intersection`: the intersection it is an approach to, or null
  where it enters none; a roadway, one-way roadway, shoulder or bicycle lane or path that carries
  either is a directed approach segment, which the check cannot see, and a whole two-way roadway
  or bicycle path carries no `lane.enters_intersection`, not even null. Only a stop line or a
  crosswalk lists the carriers whose entrance it marks (`entrance_of`). A place no carrier covers has no
  designated direction, a device whose `governs` is not written has no observed control, and a
  line whose `entrance_of` is not written has no observed entrances; none is filled in;
- valid geometry: a boundary has at least three vertices, all distinct (the first is not
  repeated at the end), a non-zero area and no self-intersection; an extent's half-length and
  half-width are positive; a path length is not negative; a heading is not the zero vector; a
  supplied relation's `surface_gap` has no negative component (each is a distance between the
  bodies' nearest points, zero on contact or overlap);
- geometric occupancy: a track whose occupancy is observed has a position, a heading and an
  extent, and in a scene with such a track every structure has a valid boundary, because a
  pair absent from `occupies` is read as not occupied. The pairs of such a track are not
  written by hand: `completeOccupancy` derives them, the pair (track, structure) exactly when
  the track's footprint (`footprint`) and the structure's boundary overlap as closed sets
  (`Geom.polygonsOverlap`), so touching counts and a body on the line between two lanes
  occupies both;
- path length: between consecutive observations of a track's path length it never decreases,
  and its increase is at least the straight-line distance between the two positions;
- heading against yaw rate: where a track's heading is the same direction at two consecutive
  scenes (parallel and not opposed, whatever the vectors' lengths), the yaw rate integrated
  between them, ω (t₁ − t₀) with the later sample's rate held over the interval before it, is a
  whole number of turns (a multiple of 360°).
`checkReferences` is the identity part alone. A witness trace is held to the whole check, after
`completeOccupancy`, as a reviewer's trace is.
`checkWitness` requires that `at` is the timestamp of a scene, and that every grounded track and
every entity of the case, with its declared kind, is present in that scene.

Each message names the scene by its timestamp, the entity and the field.

- kin (user.kin): `position` [x, y], `heading` [x, y], `velocity` [x, y], `speed` number, `accel_longitudinal` number, `yaw_rate` number, `extent` [half_length, half_width, half_height], `steer_angle` number, `engine_running` bool, `parking_brake` bool, `gear` int, `throttle` number, `service_brake` number, `path_length` number.
- posture (user.posture): `on_seat` bool, `hands_on_controls` nat, `standing_on_deck` bool, `holding_another_vehicle` bool, `stunt` bool.
- warning lamp (sig.warning_lamps[]): `colour` a LampColour spelling (required), `mode` a LampMode spelling (required), `facing` a Facing spelling (required).
- sig (user.sig): `turn_indicator` a TurnIndicatorState spelling, `brake_lamp` bool, `hazard` bool, `headlamp` a HeadlampState spelling, `position_lamp` bool, `warning_lamps` [warning lamp, ...], `siren` bool, `horn` bool, `hand_signal` a HandSignal spelling, `doors_open` [a DoorSide spelling, ...], `compression_brake` bool.
- user (scene.users[]): `track` nat (required), `classes` [a RoadUserClass spelling, ...], `unobserved_classes` [a RoadUserClass spelling, ...], `emergency_kind` a EmergencyKind spelling, `official_kind` a OfficialKind spelling, `e_bike_class` nat, `occupants` nat, `unladen_mass` number, `disabled` bool, `posture` posture, `kin` kin, `sig` sig, `sight_along_way` [[nat, number], ...], `road_grade` number, `road_curvature` number.
- lane (structure.lane): `direction` [x, y], `left` nat, `right` nat, `ordinal` nat, `count` nat, `leads_to` [nat, ...], `enters_intersection` nat, `marking_left` [marking type, marking colour], `marking_right` [marking type, marking colour], `width` number.
- structure (scene.structures[]): `id` nat (required), `kind` a StructureKind spelling other than an abstract kind (travel_region) (required), `unobserved_kinds` [a StructureKind spelling other than an abstract kind (travel_region), ...], `position` [x, y], `boundary` [[x, y], ...], `lane` lane, `paved` bool, `opening` bool, `marked` bool, `sight_distance` number, `ways` [nat, ...], `entrance_of` [nat, ...], `reserved_class` a ReservedClass spelling, `turn_side` a TurnSide spelling, `parking_angle` number, `designation` a ParkingDesignation spelling, `angle_marking` bool, `axis` [x, y], `curb_kind` a CurbZoneKind spelling, `curb_colour` a CurbColour spelling, `obstruction_kind` a ObstructionKind spelling, `entrance_kind` a EntranceKind spelling, `railway_kind` a RailwayKind spelling, `crossing_kind` a RailwayCrossingKind spelling, `marked_by` a StopLineMarking spelling, `protected` bool, `private` bool.
- time window (conditions.windows[]): `weekdays` [nat, ...], `calendar_class` string, `start_minute` nat, `end_minute` nat.
- conditions (device.conditions): `windows` [time window, ...], `min_occupancy` nat, `duration_limit` number, `vehicle_class` a RoadUserClass spelling, `when_children_present` bool.
- device (scene.devices[]): `id` nat (required), `kind` a DeviceKind spelling (required), `unobserved_kinds` [a DeviceKind spelling, ...], `position` [x, y], `governs` [nat, ...], `governs_sidewalk` [nat, ...], `governs_parking_space` [nat, ...], `governs_crossing` [nat, ...], `indications` [a SignalIndication spelling, ...], `uncovered` bool, `mounting` a SignalMounting spelling, `inoperative` bool, `ped_state` a PedSignalState spelling, `countdown` bool, `lane_control` a LaneControlState spelling, `flashing` bool, `active` bool, `speed_value` number, `speed_kind` a SpeedSignKind spelling, `code` a SignCode spelling, `legend_angle` number (degrees) or "none" (the legend states no angle), `zone_kind` a ZoneKind spelling, `is_end` bool, `conditions` conditions, `rail_lights` a RailLights spelling, `gate` a GateState spelling, `bell` bool, `human_role` a HumanRole spelling, `human_indication` a HumanIndication spelling.
- civil time (env.civil_time): `year` nat (required), `month` nat (required), `day` nat (required), `weekday` nat (required), `minute_of_day` nat (required).
- env (scene.env): `darkness` bool, `precipitation` bool, `wet_road` bool, `ice_or_snow` bool, `visibility` number, `civil_time` civil time.
- relation (scene.relations[]): `a` nat (required), `b` nat (required), `centre_distance` number, `surface_gap` [number, number], `a_ahead_of_b` bool, `longitudinal_overlap` number, `oncoming` bool, `same_direction` bool, `bearing` [x, y], `contact` bool, `visible` bool.
- intent (scene.intents[]): `source` string (required), `vehicle` nat (required), `target` nat (required), `values` [[int.<name>, bool], ...] (required).
- fact (scene.facts[]): `id` string (required), `users` [nat, ...], `regions` [nat, ...], `value` bool (required).
- scene: `users` [user, ...], `t` int (required), `subject` nat, `structures` [structure, ...], `devices` [device, ...], `occupies` [[nat, nat], ...], `relations` [relation, ...], `env` env, `assumptions` [[string, bool], ...], `intents` [intent, ...], `facts` [fact, ...], `links` [[nat, nat], ...], `occupancy_observed` true | [track, ...].

Enumeration spellings (the values the decoder accepts):
- ArrowDir: left, right, straight, u_turn
- CurbColour: blue, gray, none, red, white, yellow
- CurbZoneKind: bus_stop, fire_lane, freight_loading, no_parking, no_stopping, passenger_loading, restricted_parking, taxicab_stand, tour_bus_loading
- DeviceKind: crossing_warning_signal, human_direction, lane_control_signal, pedestrian_signal, railway_signal_or_gate, regulatory_sign, speed_limit_beacon, speed_limit_sign, stop_sign, temporary_traffic_control, traffic_signal, yield_sign, zone_sign
- DoorSide: curb, traffic
- EmergencyKind: ambulance, fire, other, police
- EntranceKind: alley, driveway, private_road, property
- Facing: front, rear, side
- GateState: down, lowering, none, raising, up
- HandSignal: left, no_signal, re_enter, right, stop_or_slow
- HeadlampState: high_beam, low_beam, off
- HumanIndication: proceed, slow, stop, turn(<ArrowDir>)
- HumanRole: fire_official, flagger, police_officer, railroad_flagger, school_crossing_guard
- LampColour: amber, blue, red, white
- LampMode: flashing, rotating, steady
- LaneControlState: dark, green_down_arrow, red_x, yellow_arrow(<ArrowDir>), yellow_x
- MarkingColour: other, white, yellow
- MarkingType: broken, curb, dotted, double_solid, none, solid, solid_broken
- ObstructionKind: barrier, debris, excavation, hose, mail_drop_box, other, sidewalk_elevator_or_chute, sidewalk_fixture, stalled_vehicle_wreckage
- OfficialKind: armored_car, coroner, highway_maintenance, incident_management, municipal, other, postal, regulatory_agency, tow, utility
- ParkingDesignation: access_aisle, charging, disabled, disabled_side_lift, general, municipal
- PedSignalState: dark, dont_walk_flashing, dont_walk_steady, walk
- RailLights: dark, flashing
- RailwayCrossingKind: railroad, streetcar
- RailwayKind: railroad, streetcar
- ReservedClass: bus, heavy_vehicle, high_occupancy, other
- RoadUserClass: bicycle, bus, child, commercial_motor_vehicle, electric_bicycle, electric_scooter, emergency_vehicle, fire_apparatus, limousine, moped, motor_vehicle, motorcycle, official_vehicle, pedestrian, pedestrian_with_white_cane_or_guide_animal, rail_vehicle, school_bus, taxicab, tour_or_shuttle_bus, tow_car, trailer, transit_bus, trimobile, truck, vehicle_combination
- SignCode: abandoned_crossing, angle_parking, bicycle_ebike_escooter_prohibited, bicycles_prohibited, closed_to_traffic, do_not_enter, entrance, exempt_crossing, exit, keep_right, lamps_on, motor_vehicles_prohibited, no_left_turn, no_parking, no_right_turn, no_standing, no_stopping, no_straight, no_trucks, no_u_turn, nonmotorized_prohibited, one_way, parking_permitted, pedestrians_prohibited, right_turn_only, shoulder_use_permitted, truck_route, wrong_way
- SignalIndication: circular_green, circular_red, circular_yellow, dark, flashing_red, flashing_yellow, flashing_yellow_arrow(<ArrowDir>), green_arrow(<ArrowDir>), red_arrow(<ArrowDir>), unknown, yellow_arrow(<ArrowDir>)
- SignalMounting: overhead, roadside
- SpeedSignKind: maximum, minimum, structure_maximum, zone
- StopLineMarking: pavement, sign
- StructureKind: alley, bicycle_lane_or_path, centre_line, centre_turn_lane, controlled_access, crest, crosswalk, curb_zone, driveway_or_alley_entrance, elevated_structure, fire_hydrant, fire_station_entrance, highway, impassable_section, intersection, lane, median_or_divider, obstruction, one_way_roadway, parking_space, pedestrian_grade_separation, railway_crossing, railway_track, ramp_lane, reserved_lane, road_edge, roadway, roundabout, safety_zone, shoulder, sidewalk, stop_line, transit_stop, travel_region, turn_lane
- TurnIndicatorState: both, left, off, right
- TurnSide: left, right
- ZoneKind: hazardous_place, heavy_vehicle_lane, high_occupancy_lane, narrow_highway, no_passing, parking_restricted, pedestrian_safety, school, school_crossing, speed_zone, temporary_traffic_control, trail




## Questions

1. **Holds too widely.** A situation in which the body holds but the contract's words exclude it:
   an entity the body accepts from anywhere in the scene where the contract names one related to
   the road user; a condition the contract states that the body drops; a value the body reaches
   only because something is absent or unobserved. The contract's verdict is `fails`.
2. **Holds too narrowly.** A situation the contract's words cover in which the body fails. The
   contract's verdict is `holds`.
3. **No value where the contract decides.** A situation in which every atom the body reads is
   observed, the contract decides, and the body is unknown.
4. **Off its domain.** What does the contract say where the thing it is about is absent — no region
   of the kind it reads, no other road user? If the body decides there where the contract does
   not, or decides the other way, that is a situation under question 1 or 2.
5. Each trace is minimal and complete: the fewest road users, regions and observations that
   realize the situation, with every atom the body reads written in every scene. Name in `at` the
   timestamp of the scene at which the contract decides: the body is read at that observation, and
   the scenes before it are its history. Give the instance — a spelling for each literal formal, a
   natural number for each nat formal, a value with its unit for each parameter — and the track of
   each track formal, the contract's verdict at `at` (`holds` or `fails`), and the words of the
   contract that decide it, verbatim. A constant the record declares under `literals` is part
   of the body, never an input of the instance.
6. **Open magnitudes.** A situation whose verdict turns only on how large a parameter should be is
   an advisory: the caller sets it. So is one in which a parameter takes a value outside the domain
   its meaning states (a negative magnitude, a zero divisor): there the contract gives no value or
   verdict, so nothing diverges from it.
7. **Readings.** A reading the coder disclosed that chooses among meanings the contract's words
   allow is an advisory. A reading that changes what the contract denotes — narrows it to what the
   formula language could write, or widens it — is a divergence: show it on a trace.
8. **Generality.** If the contract or the body names a figure, a place, a class list, a device or a
   side that the notion does not need, so that it fits one use and no other, list it under
   `not_general` with the words, verbatim. No trace is needed.
9. Use the contracts for what an atom asserts. Do not use knowledge of any law or jurisdiction.
10. `accept` when you find no situation under questions 1 to 4 and nothing under question 8;
    `return` otherwise. Before you answer, run each divergence through `run_instance`, at most
    8 calls in all: it checks the trace and runs the body, as the instance names it,
    on it. A trace on which the body's verdict differs from the contract's confirms the divergence;
    one on which they agree is recorded as your advisory and returns nothing. Revise a divergence
    until it is `confirmed`, or drop it.
11. **Carried-over challenges.** For each challenge to carry over, submit a divergence with
    `extends` naming it that continues it: its trace keeps every scene and every field the recorded
    trace states (you may add scenes and fill fields it left unobserved); each recorded formal keeps
    its value, under its name or the one formal it became; the instant, the contract's words and the
    claimed verdict or interval are the recorded ones. A divergence that does not continue it is
    refused, and a challenge left without one keeps the review open.

A concept of kind `quantity` returns a value, not a verdict. For it, a divergence is a situation in
which the contract's words put the value in an interval and the body's value falls outside it
(`value_wrongly`), or the body has no value where the contract gives one (`undecided`). It states
that interval as `contract_value`, `lo` and `hi`, each a value with its unit (equal for an exact
value), at the observation `at`, in place of `contract_verdict`.

## Output

The answer is the argument of `submit_review`, in this schema and nothing more:

```
{"verdict": "accept | return",
 "divergences": [{"kind": "holds_wrongly | fails_wrongly | undecided",
                  "situation": "<one or two sentences>",
                  "contract_words": "<verbatim words of the contract that decide it>",
                  "contract_verdict": "holds | fails",
                  "instance": {"literals": {"<literal formal>": "<spelling>"},
                               "nats": {"<nat formal>": <natural number>},
                               "params": {"<parameter>": [<value>, "<unit>"]}},
                  "grounding": {"<track formal>": <track id>},
                  "regions": {"<region formal>": <region id>},
                  "trace": {"scenes": [ ... ]},
                  "at": <timestamp of a scene, ms>,
                  "extends": "<the id of a challenge to carry over, only for such a divergence>"}],
 "not_general": [{"words": "<verbatim words of the contract or the rendering>", "why": "<one sentence>"}],
 "advisories": ["<observations that return nothing>"]}
```

For a concept of kind `quantity`, a divergence has the same keys, except that `kind` is
`value_wrongly | undecided` and `contract_verdict` is replaced by
`"contract_value": {"lo": [<value>, "<unit>"], "hi": [<value>, "<unit>"]}`.

## Finish

Submit with `submit_review`. The harness runs every divergence of the answer the same way: an
answer with a schema defect or a divergence that cannot be evaluated comes back with the messages,
at most 3 submissions in all, and the last one stands. Finish when a submission
is accepted.
