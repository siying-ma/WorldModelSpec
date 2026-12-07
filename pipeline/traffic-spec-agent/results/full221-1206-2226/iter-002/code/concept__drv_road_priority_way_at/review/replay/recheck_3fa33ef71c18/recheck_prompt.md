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

`drv.road.priority_way_at`: At the observation, the way h (a highway region) is the way with priority at the intersection x as the devices show it: x lies on h (st.on_way); an approach into x being a travel region other than an intersection that enters x (st.lane_enters), and an approach of h being one that lies on h (st.on_way), at least one approach of h enters x; no approach of h into x is a yield-controlled carrier (drv.road.yield_controlled_carrier); and at least one approach into x that does not lie on h is one. False where one of these fails decidedly, so false where h has no approach into x and where every approach into x is yield-controlled; unknown where a region's way, its entry or a device it depends on is unobserved and could change the answer. Not denoted: a designation of the way recorded anywhere but in its devices, an intersection where every approach or none is yield-controlled, or the alternating priority a steady signal gives.


### The contracts of the names the contract's words use

| id | contract |
|---|---|
| `dev.governs` | relation: the travel regions whose traffic the device controls — a lane, reserved lane, turn lane, centre turn lane, bicycle lane or path, roadway, one-way roadway or shoulder — or an intersection, read as control of the junction itself and of nothing else (no closure to the lanes that enter it); never a highway, a controlled-access region or a region no vehicle travels in. Unknown where the source does not observe what a device governs. A source may list only the carriers a device governs and never the intersection, so control of an intersection is read through a governed carrier that enters it (`st.lane_enters`); a rule reads a device's governance of the intersection itself only beside that reading, never in its place **Not a stand-in for:** a position — the region a device governs is not where a halt is required |
| `drv.road.yield_controlled_carrier` | The travel region c is a carrier whose traffic a device directs to halt or to give way before going on, at the observation: a stop sign (dev.stop_sign), a yield sign (dev.yield_sign), or a traffic signal head (dev.traffic_signal) displaying the state flashing_red governs c (dev.governs). False where no device of these kinds, in that state, is recorded as governing c and what each device present governs is observed; unknown where what a device present governs, or a governing head's state, is unobserved. Not denoted: where a halt is to be made, whether a road user on c halted or gave way, a steady red or any other signal indication, or which intersection c enters. |
| `st.highway` | the entire public way between its boundary lines, including sidewalks and shoulders **Not a stand-in for:** the roadway |
| `st.intersection` | the region where two roadways meet, bounded by the prolongation of their edges; a junction where an alley meets another way (a street, road, highway or alley) is no intersection but a `st.driveway_or_alley_entrance` **Not a stand-in for:** a crosswalk or a stop line — a stop before the crossing is earlier than a stop before the intersection **Refines:** `st.travel_region` |
| `st.lane_enters` | relation: the intersection region a directed approach carrier runs into at its entrance end — the carrier is an approach to that intersection. A carrier is a lane or a kind refining it, or a roadway, one-way roadway, shoulder or bicycle lane or path that the source records as a directed approach segment: the stretch one direction of travel uses to reach one junction, its entrance end at that junction. A bicycle lane or path stays its own kind, not a lane, and a mark or a device's governance on it does not pass to an adjacent lane, nor theirs to it.  Writing the relation on a roadway, one-way roadway, shoulder or bicycle lane or path asserts that it is such a segment: a whole two-way roadway or bicycle path, with an end at each junction, carries no record of the relation, and which junction it is an approach to stays unknown. A carrier enters one intersection at most. The source records for a carrier either the intersection it enters, and then it enters no other, or that it enters no intersection, and then the relation is false for every region; where it records neither, the relation is unknown. That a carrier enters no intersection is recorded only where the source observes it, never for a whole two-way roadway or bicycle path and never for a carrier whose entrance the source cannot tell. The relation is entry topology: it is decided where the source records it, whether or not the carrier's direction (`st.lane_direction`) is observed. It is the source's record, never inferred from distance, overlap or a road user's velocity, and a carrier never takes the entrance of a carrier it overlaps. **Which carrier a road user approaches through:** a road user's approach to an intersection is a carrier it occupies (`rel.occupies`) whose entrance end is that intersection, and the mark that governs that approach is one the source records as marking that carrier (`st.entrance_of`). The intersection is fixed by the event the rule reads (the intersection entered, or the one the words name), never by the road user's velocity or heading, by distance or by overlap. A road user occupying one such carrier approaches through it whatever its motion: forward, at rest, backing, or with its velocity or heading unobserved. Overlapping carriers that enter different intersections are told apart by the intersection, not by motion. Where it occupies several carriers entering the same intersection, the duty is owed through each of them: it is met where it is met through every one, violated where it is violated through any, and unknown otherwise (a mark's association unobserved on one carrier leaves that carrier unknown); a rule never picks the carrier that favours the road user. Travel against a carrier's direction does not change which intersection the carrier enters, and reaching a carrier's far (exit) end is no entry through it **Not a stand-in for:** the lane a lane leads into (`st.lane_connectivity`), the subject's presence in the intersection (`rel.occupies`), or the region a device governs (`dev.governs`) — a device governs a lane and the lane enters an intersection; which intersection a device controls is read through both, or directly where the device governs the intersection |
| `st.on_way` | relation: the public way (a `highway` region) a structure region lies on — a lane, roadway, shoulder, crosswalk, stop line, median or any other part of it; an intersection lies on every way that meets there **Not a stand-in for:** nearness to a way (`st.region_geometry`), or the lane a lane leads into (`st.lane_connectivity`) |
| `st.travel_region` | **Abstract.** the union of the kinds a device can govern (`dev.governs`): a lane and the kinds that refine it, a bicycle lane or path, a roadway and the kinds that refine it, a shoulder, or an intersection; a region is a travel region exactly when it is of one of them **Not a stand-in for:** the extent of a highway (`st.highway`, `st.on_way`) — a sidewalk, a crosswalk, a stop line or the way as a whole is no travel region; travel along or across a way, which the road user's motion and the region's direction state, never the kind of the region occupied; or which entry into an intersection a region is (`st.lane_enters`, `st.entrance_of`) |


### Parameters

(none)


### The executed facts

What the harness ran, as the trace states it (numbers in Core units: metres, seconds, m/s, m/s², degrees and degrees per second).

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
