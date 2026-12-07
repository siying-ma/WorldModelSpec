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

`drv.interaction.follows`: Road user a follows road user b at the observation: b is ahead of a in the same lane along the lane direction (rel.ahead_behind_in_lane), their headings are aligned (rel.same_direction, with heading_tolerance the cosine of the largest angle between the headings still counted as aligned), and no third road user of the scene, of whatever class, is ahead of a and behind b in that lane, so that b is the road user immediately ahead of a. False where b is not ahead of a in a shared lane, where their headings are not aligned, or where another road user lies between them; unknown where one of these relations is unobserved. Not denoted: the distance between them or whether it is enough, a road user ahead in another lane, an oncoming road user, or one ahead outside any lane.


### Record

```json
{
 "concept_id": "drv.interaction.follows",
 "kind": "formula",
 "contract": "Road user a follows road user b at the observation: b is ahead of a in the same lane along the lane direction (rel.ahead_behind_in_lane), their headings are aligned (rel.same_direction, with heading_tolerance the cosine of the largest angle between the headings still counted as aligned), and no third road user of the scene, of whatever class, is ahead of a and behind b in that lane, so that b is the road user immediately ahead of a. False where b is not ahead of a in a shared lane, where their headings are not aligned, or where another road user lies between them; unknown where one of these relations is unobserved. Not denoted: the distance between them or whether it is enough, a road user ahead in another lane, an oncoming road user, or one ahead outside any lane.",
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
 "params": [
  {
   "name": "heading_tolerance",
   "unit": "ratio",
   "meaning": "the cosine of the largest angle between the two headings still counted as travelling the same way"
  }
 ],
 "elements": [
  {
   "span": "b is ahead of a in the same lane along the lane direction (rel.ahead_behind_in_lane)",
   "atoms": [
    "rel.ahead_behind_in_lane"
   ],
   "concepts": [],
   "justification": "rel.ahead_behind_in_lane is \"a is ahead of / behind b in the same lane, along the lane direction\": exactly the order the concept needs, in a shared lane."
  },
  {
   "span": "their headings are aligned (rel.same_direction",
   "atoms": [
    "rel.same_direction"
   ],
   "concepts": [],
   "justification": "rel.same_direction is \"headings aligned: the cosine of the angle between the headings is above its tolerance\"; following is travel the same way, so an oncoming or crossing road user in the lane is not followed."
  },
  {
   "span": "no third road user of the scene, of whatever class, is ahead of a and behind b in that lane",
   "atoms": [
    "rel.ahead_behind_in_lane"
   ],
   "concepts": [],
   "justification": "The same relation, read of every road user of the scene, tells that none lies between a and b, so b is the one immediately ahead; the contract states the quantifier's full range (every road user, whatever its class)."
  }
 ],
 "residues": [],
 "literals": [],
 "narrowings_by_the_coder": []
}
```

Literal formals to instantiate: none, so `instance.literals` is `{}`.


### Rendering

Arguments: `a` (a track), `b` (a track).
Parameters (bounds the caller sets): `heading_tolerance` in ratio.
It holds at an observation exactly when:
(
  `rel_ahead_behind_in_lane` holds of `b`, `a` [a is ahead of / behind b in the same lane, along the lane direction]
  AND
  (
    `rel_same_direction` holds of `a`, `b` at `heading_tolerance` (a parameter the caller sets) [headings aligned: the cosine of the angle between the headings is above its tolerance, which is the cosine of the largest angle allowed, a ratio between -1 and 1]
    AND
    for every road user `c` of the scene: (it is not the case that ((
      `rel_ahead_behind_in_lane` holds of `c`, `a` [a is ahead of / behind b in the same lane, along the lane direction]
      AND
      `rel_ahead_behind_in_lane` holds of `b`, `c` [a is ahead of / behind b in the same lane, along the lane direction]
    )))
  )
)


| id | contract |
|---|---|
| `drv.interaction.passes_alongside` | Road user a moves past road user b at the observation, side by side with it and faster than it, travelling the same way: the projections of the two bodies on a's heading share a length (rel.longitudinal_overlap of a and b above zero, so that the bodies are abreast), their headings are aligned (rel.same_direction, with heading_tolerance the cosine of the largest angle between the headings still counted as aligned), and a's speed (kin.speed, m/s) exceeds b's speed by more than speed_tolerance, a magnitude that stands only for the source's speed resolution. It is a state at the observation: false where the bodies are not abreast, where the headings are not aligned, or where a's speed does not exceed b's by more than speed_tolerance; unknown where the overlap, the alignment or either speed is unobserved. Not denoted: on which side of b or in which lane a moves, how close a passes, whether a came up from behind b or will draw wholly ahead of it, whether b is moving or at rest, or a road user moving the other way. |
| `drv.motion.at_rest` | The road user is at rest at the observation: "complete cessation from movement", observed on the sampled speed. It holds where the road user's speed (kin.speed, m/s) is at most the tolerance speed_tolerance, a magnitude that stands only for the source's speed resolution, so that measurement noise on a standing body still reads as at rest; it fails where the speed exceeds that tolerance, and it is unknown where the speed is not observed. It states the observation only: not how long the road user has been at rest, not where it is, not why it halted, and not whether its engine runs, its parking brake is set or its brake lamps are lit. |
| `drv.motion.moves_across_carrier` | Road user u moves across the carrier c at the observation, at right angles to its axis: it is moving, its speed (kin.speed) exceeding speed_tolerance, a magnitude that stands only for the source's speed resolution, and the absolute value of the component of its velocity (kin.velocity) along c's designated direction (st.lane_direction, read normalised) is at most perpendicular_tolerance times its speed, perpendicular_tolerance being the cosine of the angle between the motion and the axis at or below which the motion counts as at right angles to it. False where u is at rest within speed_tolerance or its motion lies farther from the perpendicular; unknown where its velocity or speed, or c's direction, is unobserved, and where c carries no direction. Not denoted: whether u is on c (its occupancy is the caller's), toward which side it moves, its heading (the direction its body points), or whether it reaches the far side. |
| `drv.motion.moves_against_carrier` | Road user u moves along the carrier c against c's designated direction at the observation: it is moving, its speed (kin.speed) exceeding speed_tolerance, a magnitude that stands only for the source's speed resolution, and the component of its velocity (kin.velocity) along c's designated direction (st.lane_direction, read normalised) is negative with an absolute value of at least alignment_tolerance times its speed, alignment_tolerance being the cosine of the largest angle between the motion and the reversed direction still counted as against it. False where u is at rest within speed_tolerance, moves with the direction, or moves farther off the reversed direction; unknown where its velocity or speed, or c's direction, is unobserved, and where c carries no direction. Not denoted: whether u is on c (its occupancy is the caller's), whether any road user travels on c, its heading (the direction its body points), or which side of a roadway c lies on. |
| `drv.motion.moves_along_carrier` | Road user u moves along the carrier c at the observation, in either sense: it is moving, its speed (kin.speed) exceeding speed_tolerance, a magnitude that stands only for the source's speed resolution, and its direction of motion lies close to the axis of c's designated direction (st.lane_direction), read normalised: the absolute value of the component of its velocity (kin.velocity) along that direction is at least alignment_tolerance times its speed, alignment_tolerance being the cosine of the largest angle between the motion and the axis still counted as along it. False where u is at rest within speed_tolerance or moves farther off the axis; unknown where its velocity or speed, or c's direction, is unobserved, and where c carries no direction. Not denoted: whether u is on c (its occupancy is the caller's), whether it moves with or against c's direction, its heading (the direction its body points), or how far it has moved. |
| `drv.motion.reversing` | Road user u moves backwards at the observation: its motion points against the direction its body points. It holds where the component of u's velocity (kin.velocity, m/s) along its heading (kin.heading, read normalised) is negative and its magnitude exceeds speed_tolerance, a magnitude that stands only for the source's speed resolution. It fails where that component is zero, positive or within speed_tolerance of zero (a halt, forward motion, or motion across the heading); it is unknown where u's velocity or heading is unobserved. Not denoted: the gear selected (kin.gear), how far or how long u has moved backwards, where u is, or u's motion relative to a lane's direction. |
| `drv.position.enters_region` | The road user enters the region at the observation: its footprint overlaps the region (rel.occupies) here and did not overlap it at the previous observation, read as a rise of that occupancy. It is an event: true at the observation of entry only, false at the later observations at which the road user stays in the region and at every observation at which it is outside the region, and unknown where the occupancy at the observation or at the one before it is unobserved. Not denoted: being in the region after the entry, crossing a line or a mark, the carrier or way the road user came from, or the direction of its motion. |
| `drv.position.leaves_region` | The road user leaves the region at the observation: its footprint does not overlap the region (rel.occupies) here and overlapped it at the previous observation, read as a rise of the absence of that occupancy. It is an event: true at the observation of leaving only, false at the later observations at which the road user stays outside the region and at every observation at which its footprint overlaps the region, and unknown where the occupancy at the observation or at the one before it is unobserved. Not denoted: entering the region, crossing a line or a mark, the region or way the road user goes to, or the direction of its motion. |
| `rel.ahead_behind_in_lane` | a is ahead of / behind b in the same lane, along the lane direction |
| `rel.same_direction` | headings aligned: the cosine of the angle between the headings is above its tolerance, which is the cosine of the largest angle allowed, a ratio between -1 and 1 |


### Items

1. (fails_wrongly) Tracks a and b share a straight lane, with b ahead and their headings aligned. A third user c is outside that lane, but shares a different, diagonally directed lane with a and another diagonally directed lane with b, making the body's two pairwise ahead relations true without placing c in the lane shared by a and b.
   the contract's words, per the reviewer: "b is ahead of a in the same lane along the lane direction (rel.ahead_behind_in_lane), their headings are aligned (rel.same_direction, with heading_tolerance the cosine of the largest angle between the headings still counted as aligned), and no third road user of the scene, of whatever class, is ahead of a and behind b in that lane, so that b is the road user immediately ahead of a."
   the reviewer's verdict for the contract: holds
   the body's executed verdict at t=0 ms: fails

### The executed facts

What the harness ran, as the trace states it (numbers in Core units: metres, seconds, m/s, m/s², degrees and degrees per second). The reviewer's situation above is the reviewer's prose, unverified; these facts are what was executed.

- grounding: `a` = track 1, `b` = track 2
- the observation judged: t = 0 ms
- parameters: `heading_tolerance` = 0.9 ratio

Scene t = 0 ms (the observation judged):
- track 1: classes ["motor_vehicle"]; kin.position [0, 0]; kin.heading [1, 0]; kin.extent [1, 0.5, 0.5]
- track 2: classes ["motor_vehicle"]; kin.position [20, 0]; kin.heading [1, 0]; kin.extent [1, 0.5, 0.5]
- track 3: classes ["motor_vehicle"]; kin.position [10, 10]; kin.heading [1, 0]; kin.extent [1, 0.5, 0.5]
- structure 1: kind "lane"; boundary [[-3, -1], [23, -1], [23, 1], [-3, 1]]; lane.direction [1, 0]
- structure 2: kind "lane"; boundary [[-2, 0], [0, -2], [12, 10], [10, 12]]; lane.direction [1, 1]
- structure 3: kind "lane"; boundary [[8, 10], [10, 12], [22, 0], [20, -2]]; lane.direction [1, -1]
- occupancy_observed: true
- occupancy derived from the geometry before running: 1-1, 1-2, 2-1, 2-3, 3-2, 3-3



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
