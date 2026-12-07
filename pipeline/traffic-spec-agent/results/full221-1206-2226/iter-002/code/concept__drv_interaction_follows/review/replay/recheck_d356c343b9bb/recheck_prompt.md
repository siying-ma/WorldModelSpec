# Concept recheck — what does the contract decide on these facts?

## Role

A concept's contract states what the concept denotes. You are shown its current contract, what the
names its words use denote, the parameters it names with their values, and the facts of one
situation as the harness executed them. Decide what the contract's words decide on those facts at
the observation judged. You are shown no code and no earlier decision; you do not judge code,
propose a fix, or look for further situations.

## Inputs (injected below)

- **The contract** — the concept's meaning, and the definition it quotes when it has one.
- **The contracts** — what each atom and concept the contract's words use denotes.
- **The parameters** — each parameter the concept names: its unit, its meaning and its value here.
- **The executed facts** — the scenes in time order as the harness ran them, the grounding, the
  regions, the instant judged and the instance, in Core units, with the fields the concept reads
  that a scene leaves unobserved.
- **The question** — whether the concept is a formula or a quantity, and so what to answer.

### Contract

`drv.interaction.follows`: Road user a follows road user b at the observation: b is ahead of a in the same lane along the lane direction (rel.ahead_behind_in_lane), their headings are aligned (rel.same_direction, with heading_tolerance the cosine of the largest angle between the headings still counted as aligned), and no third road user of the scene, of whatever class, is ahead of a and behind b in that lane, so that b is the road user immediately ahead of a. A road user lies between them in that lane where it is ahead of a and b is ahead of it (rel.ahead_behind_in_lane) and its footprint overlaps a lane (st.lane, or a kind refining it) that the footprints of a and b both overlap (rel.occupies); a road user that is ahead of a or behind b only through another lane, its footprint on no lane a and b share, does not lie between them. False where b is not ahead of a in a shared lane, where their headings are not aligned, or where another road user lies between them in that lane; unknown where one of these relations is unobserved and could change the answer. Not denoted: the distance between them or whether it is enough, a road user ahead in another lane, an oncoming road user, or one ahead outside any lane.


### The contracts of the names the contract's words use

| id | contract |
|---|---|
| `rel.ahead_behind_in_lane` | a is ahead of / behind b in the same lane, along the lane direction |
| `rel.occupies` | a road user's footprint overlaps a lane / region (roadway, shoulder, sidewalk, intersection, crosswalk, stop line, safety zone, bicycle lane, median, alley, curb zone, controlled-access lane, structure) |
| `rel.same_direction` | headings aligned: the cosine of the angle between the headings is above its tolerance, which is the cosine of the largest angle allowed, a ratio between -1 and 1 |
| `st.lane` | a longitudinal strip of roadway for one line of vehicles **Not a stand-in for:** a half of the roadway or a lateral position within a lane — lane membership is not an offset from the edge, and lane ordinal equals roadway half only on a two-lane road **Refines:** `st.travel_region` |


### Parameters

- `heading_tolerance` (ratio): the cosine of the largest angle between the two headings still counted as travelling the same way; its value here: 0.9 ratio


### The executed facts

What the harness ran, as the trace states it (numbers in Core units: metres, seconds, m/s, m/s², degrees and degrees per second).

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


### The question

The concept is a formula. Answer whether the contract's words, read on these facts at the observation judged, hold, fail, or leave it undecided.


## How to decide

1. **Read the contract's words on the facts.** Apply them to the grounding, the regions and the
   instance named, at the observation judged, using what the contracts above say each name denotes
   and the parameter values given.
2. **A formula.** Answer `holds` when the contract's words, under every reasonable reading of them,
   say the concept is true of these facts; `fails` when, under every reasonable reading, they say it
   is false.
3. **A quantity.** Answer the interval the contract's words put the value in on these facts: `lo`
   and `hi`, each `[value, unit]` in a unit of the value's dimension, both ends included, `lo` at
   most `hi`; a value the words fix exactly is an interval whose ends are equal. The interval spans
   every value a reasonable reading of the words allows.
4. **undecided** — the words decide nothing here: reasonable readings of them give different
   answers on these facts, or the answer turns on a fact the facts leave unobserved. Never guess an
   answer the words do not give. Say which in `undecided_by`: `facts` when the answer turns on a
   fact the facts leave unobserved, `contract` when the facts are complete and the readings of the
   words still differ.
5. **Facts only.** Decide on the executed facts. Keys listed as unverified annotations are no fact
   of the situation.
6. Quote, verbatim, the words of the contract that decide your answer (for `undecided`, the words
   that leave it open). Do not use knowledge of any law or jurisdiction.

## Output

JSON, this schema and nothing more. For a formula:

```
{"verdict": "holds | fails", "reason": "<one or two sentences>", "quote": "<the contract's deciding words, verbatim>"}
{"verdict": "undecided", "undecided_by": "facts | contract", "reason": "<one or two sentences>", "quote": "<the contract's words that leave it open, verbatim>"}
```

For a quantity, an interval, or `undecided`:

```
{"interval": {"lo": [<value>, "<unit>"], "hi": [<value>, "<unit>"]}, "reason": "<one or two sentences>", "quote": "<the contract's deciding words, verbatim>"}
{"verdict": "undecided", "undecided_by": "facts | contract", "reason": "<one or two sentences>", "quote": "<the contract's words that leave it open, verbatim>"}
```

## Finish

Finish when the JSON is written. No commentary outside it.
