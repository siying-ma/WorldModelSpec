# Plan — batch 02 (LVMC 11.52.040(A), 11.52.060, 11.52.130(A)(1), (10)–(14))

Each law line has one obligation, so each has one node. No concept is proposed and no law-local aggregate is written (`aggregates.jsonl` is empty). No gaps. The validator accepts all eight nodes.

## Shared reading of the 11.52.130(A) prohibition (A1, A10–A14)

These paragraphs share the lead-in "No person shall stop, stand or park a vehicle except when necessary to avoid conflict with other traffic in compliance with law or the directions of a police officer or a traffic control device". "Stop" is ambiguous between DEF-NRS-484A-255 and DEF-NRS-484A-260. Each definition states its own scope, and the words here *prohibit*, so DEF-NRS-484A-260 ("when prohibited", "any halting, even momentarily") applies. Every standing and every parking is a halting, so forbidding all three acts in a place means s must not be at rest there (`drv.motion.at_rest`). A1 is the exception, because there the posting decides which act is forbidden (see below).

The exceptions are read as four alternatives joined by "or". The definition attaches the same exceptions to "stop", and they are carried whole:
- **(a) conflict:** a road user of the traffic aggregate approaches s, measured by closest approach under `p.conflict_horizon` and `p.conflict_clearance`, or lies in s's path ahead within `p.queue_standstill_gap`.
- **(b) "in compliance with law":** `required_by halt s`.
- **(c) police officer:** a police officer's stop direction governs a region s occupies.
- **(d) traffic control device:** s halts within `p.stop_point_tolerance` of the stop line or crosswalk at the entrance of a carrier governed by a stop sign or a red signal, or on a carrier governed by a warning railway signal or gate.

This mirrors the atoms LVMC_11_52_130_A3 claims for the same words. Because the nodes read a rule-set operator, they declare no `requires` case. Each declares the purpose `standing_or_parking`.

*Reversal signal:* a label where a queued vehicle beside a stop line is judged violated, or a device-directed halt that is not at the entrance mark, would widen (d).

## LVMC_11_52_040_A

**Decision:** "stand or park" is the trigger, read as `drv.motion.standing` (parking is a kind of standing). "In a roadway" is a condition. The obligation is that s's heading lies along the designated direction of each lane it occupies, within `p.curb_parallel_heading_tolerance`. One cosine bound carries both "parallel" and "headed in the direction".

**Choices:**
- Where s occupies no lane (a curb parking strip), the carrier is the lane of the same highway nearest its body. The edge carries no direction of its own, so it is read through the lanes.
- "Except as otherwise provided in this Chapter" is composed `exception`/`reads: rule` with LVMC_11_52_070. That rule's whole applicability, where angle parking is permitted, is the situation in which the Chapter provides otherwise.
- The admitted traffic aggregate is not claimed: "direction of lawful traffic movement" names the carrier's designated direction, not any road user.

**Reversal signal:** another node of Chapter 11.52 shown to relieve the parallel-parking duty, or the gate requiring the traffic aggregate to be claimed.

## LVMC_11_52_060

**Decision:** the subject is a vehicle or a trailer, both admitted aggregates. "Any part ... part of the load" is read through `kin.extent`, the tracked body outline including any carried load.

**Choices:**
- "Project into the street" is judged only of a vehicle at rest whose body lies within `p.curb_standing_reach` of its nearest road edge. This parameter is newly proposed. Without it, every vehicle driving or halted mid-street would "project" more than fifteen feet. This is disclosed as a reading.
- The reach is measured at right angles to the curb axis toward the street side, to the farthest point of the outline. The curb axis is the direction of the nearest lane of the same highway. The literal is fifteen feet.
- "In no case" is a scope-none residue.

**Reversal signal:** a label judging a moving or mid-street vehicle under this section, or a source that records a curb direction.

## LVMC_11_52_130_A1

**Decision:** the place is any region s occupies that is governed by a no_stopping, no_standing or no_parking sign whose conditions hold, or by a sign with a posted duration limit, or any curb zone of kind no_stopping, no_parking, passenger_loading or freight_loading.

**The forbidden act follows the posting:**
- a halt under no_stopping;
- standing under no_standing;
- parking under no_parking, meaning standing, or a door-open halt that has lasted the whole `p.commercial_loading_dwell_time` (the definition's "temporarily");
- a halt beyond the posted duration limit (time since coming to rest compared with `dev_zone_sign_duration_limit`);
- standing with no door open in a loading zone (the purpose reading).

**Choices:**
- "Except as otherwise described in Paragraph (3) [LVMC-11-52-130-A3]" is the referring span. It is composed `unless` with LVMC_11_52_130_A3 (`reads: rule`) and scopes the place condition s10, so places A3 governs leave (1).
- Supplementary (B) lifts the duty for an official vehicle of kind postal that is declared `fact.on_official_business`. That fact id is reused from the catalogue.
- Curb zones that restrict by vehicle class (bus stop, bus stand, taxicab stand, tour bus loading) are outside "period or purpose" and are read by the laws that name them.

**Reversal signal:** a labelled no_parking halt with a door open longer than the dwell window judged compliant.

## LVMC_11_52_130_A10

**Decision:** "on the street side of any vehicle which is stopped, standing or parked at the edge or curb of a highway" is read as follows:
- some other vehicle v is at rest on a highway, within `p.pull_over_edge_offset` (lateral) of a road edge lying on it;
- s is abreast of v (longitudinal overlap greater than zero);
- s is on the side of v away from that edge (opposite signs of the bearing's lateral component and the edge's lateral offset);
- the gap between the bodies is at most `p.free_passage_width`, so no vehicle could pass between them.

"(i.e., to "double park")" is a scope-none residue. The blind scenario masks `kin.speed` because Core recomputes `rel.bearing` from other atoms.

**Reversal signal:** a label counting a vehicle a full lane further out as double parked.

## LVMC_11_52_130_A11 / A12 / A14

- **A11:** the body is within the literal fifteen feet of an intersection (`st.region_geometry` ground distance). `st.intersection` already carries the definition's alley exclusion.
- **A12:** the body is within twenty feet of a crosswalk whose `marked` attribute is true. "Marked" leaves out the unmarked sidewalk prolongations.
- **A14:** the footprint is on a `st.bicycle_lane_or_path`. "Designated and posted" is a status reading. The kind does not tell a lane from a separate path, which is disclosed.

**Reversal signal:** a source that tells a bicycle lane from a separate path.

## LVMC_11_52_130_A13

**Decision:** the body is within thirty feet of the position of any roadside-mounted signal or sign of the listed device kinds. The distance is computed from the footprint rectangle (position, heading, full extent) to `dev.position`, squared and compared with the square of thirty feet. "Located at the side of any roadway…" is `dev.mounting` roadside. "Official" is a status reading.

Cones, barricades and persons directing traffic carry no mounting record and are not read.

**Reversal signal:** a source that records a mounting for temporary traffic control devices.

## For the operator

- **Proposed parameter `p.curb_standing_reach`** (m, provisional value 0.6) for LVMC_11_52_060. It is the largest body-to-curb distance at which a halted vehicle stands at the curb. It is entered as a value awaiting your review.
- **The traffic-control-device exception** (A1, A10–A14) is read only as a halt at the entrance mark of a carrier governed by a stop sign or red signal, or on a carrier governed by a warning railway device. Every other device-caused halt relies on the conflict or queue exception, or on `required_by`. `required_by` is only as complete as the library's declared halt cases.
- **"Except as otherwise provided in this Chapter" (040(A))** is disposed of only through LVMC_11_52_070. No bracketed id names the Chapter's other nodes, and none of them provides otherwise for the parallel-parking duty.
