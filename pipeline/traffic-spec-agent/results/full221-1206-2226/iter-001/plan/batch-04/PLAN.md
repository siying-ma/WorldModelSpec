# Plan — batch 04 (LVMC 11.30.020–11.30.100, pedestrian rules)

There are nine nodes and five new concept records. No law-local aggregates (`aggregates.jsonl` is empty) and no gaps. The validator accepts every node and every concept.

## New concepts

- **`drv.control.stop_go_signal_operating(r)`** comes from DEF-NRS-484A-290: a signal "by which traffic is alternately directed to stop or proceed". It holds when a head is associated with region r and is showing a stop-and-go indication. A head counts as associated when it governs r, governs a carrier that enters r, governs a carrier whose entrance r marks, or directs crossing on r. A head showing only flashing_red, flashing_yellow or dark, or one that is covered or inoperative, is not operating. Three nodes use it: 020_o1, 020_o2 and 070_A.
  - *Reversal:* if reviewers hold that a head in flashing mode is "in operation", move flashing_red and flashing_yellow into the operating set.
- **`drv.interaction.passes_from_behind(a, b)`** is an event. It fires when a draws wholly ahead of b along b's heading, having been wholly behind b earlier and never wholly behind since, with the two headings aligned. It is written as an event, not an `act`, because the pass is the moment of drawing ahead. The history before that moment only qualifies the event.
  - *Reversal:* if the concept review requires `act`, declare it with boundary `event`: onset is the last observation with a wholly behind, recognition is the draw-ahead.
- **`drv.motion.moves_along_carrier`, `moves_across_carrier` and `moves_against_carrier`** compare a road user's velocity with a carrier's designated direction:
  - along: aligned in either sense;
  - across: near perpendicular;
  - against: aligned and opposed.

  They are three separate concepts because each band is a different notion. They give one shared reading of "cross", "walk along" and "facing traffic" for 050, 070-A, 070-B, 090 and 100.

## Nodes

**LVMC_11_30_020_o1 (driver yields to a crossing pedestrian).**
- **Applicability:** the vehicle and a pedestrian share a roadway, and no stop-and-go signal operates at the crosswalks or intersections the pedestrian occupies. "Signals in place" is read at the crossing, not on the vehicle's lane, so a mid-block crossing on a signalised corridor still falls under the duty.
- **Obligation:** when there is a conflict, the vehicle must be at rest or decelerating by at least `p.conflict_response_deceleration`. A conflict is a centre approach within `p.pedestrian_crossing_conflict_horizon` to below `p.pedestrian_crossing_conflict_clearance`. These are the same bounds LVMC_11_30_060_A uses in the opposite direction.
- **Opposite-half alternative:** carried as a residue of scope none. It describes a pedestrian already on the roadway, so the "crossing" alternative already covers it.
- **Reference to 11.30.060:** composed as two `exception` compositions with `reads: rule`, mapping s↦p. Wherever 060-A or 060-B applies to a pedestrian, that pedestrian owes the right-of-way to vehicles. This is the same right in the opposite direction, so the whole applicability of each node is the situation in which it provides otherwise.
  - The validator notes that both targets declare `conflict_with_vehicle_on_roadway`. I kept `rule` because that case covers only the conflict instant. Reading only the case would leave the driver owing a yield before the conflict to a pedestrian whom the words make yield to vehicles.
  - *Reversal:* if the gate holds that "in a crosswalk" limits the modification to crosswalk crossings (060-A is about crossings outside one), switch 060-A to a `no_effect` entry with reason `disjoint`.

**LVMC_11_30_020_o2 (no darting).**
- **Event:** the pedestrian enters a roadway, or steps off a safety zone while on a roadway.
- **Violation:** all of the following hold for some vehicle on that roadway:
  - "suddenly": the pedestrian was not at rest at any observation within `p.pedestrian_sudden_departure_window`;
  - "path": a conflict-bounded closest approach;
  - "impossible to yield": the vehicle's stopping distance, speed × `p.perception_reaction_time` + speed²/(2·`p.emergency_braking_deceleration`), exceeds the surface gap.
- **Trigger:** the opening when-clause is read as conditioning this "but" clause too.
  - *Reversal:* if a labelled darting case under an operating signal is marked violated, drop the trigger from o2.

**LVMC_11_30_030 (do not pass a vehicle stopped at a crosswalk).**
- **Situation:** a vehicle w is at rest within `p.stop_point_tolerance` of a crosswalk that a pedestrian occupies.
- **Prohibition:** s must not trigger `passes_from_behind(s, w)`. The halt and the pedestrian are read at the observation of the pass.
- **Purpose:** the purpose ("to permit a pedestrian to cross") is read through a pedestrian on that crosswalk (`observable_reading` of category purpose). A pedestrian still waiting on the curb is not read.
  - *Reversal:* labels that count a waiting pedestrian.

**LVMC_11_30_040 (right half of crosswalks).**
- **Subject span:** "Pedestrians shall move", the same pattern as the run's "nor shall any person". It restricts the duty to a moving pedestrian.
- **Right half:** the pedestrian's position must lie to the right of the line through the crosswalk's reference point, parallel to the pedestrian's heading.
- **"Whenever practicable":** read through the room on the pedestrian's right. The right half is impracticable when another road user or an obstruction lies on the right within `p.pedestrian_passing_clearance`.
- *Reversal:* a source whose crosswalk reference point is not its centre. That would need a crosswalk-axis primitive (see below).

**LVMC_11_30_050 (route of crossing).**
- **Crossing:** on a roadway, outside every crosswalk, moving, and not moving along any lane occupied.
- **Duty:** for every lane occupied, motion across it within `p.crossing_route_angle_tolerance` of the perpendicular. "Right angles to the curb" and "shortest route to the opposite curb" are both read as that perpendicular.
- **"Except in a crosswalk":** `lifts_duty`.

**LVMC_11_30_070_A (crosswalk use between signalised adjacent intersections).**
- **Adjacency:** the ontology's convention for adjacent intersections, read on the lane the pedestrian occupies: offsets along that lane to two intersections on the same way, with none between.
- **Signals:** both intersections must satisfy `stop_go_signal_operating`.
- **Crossing:** the reading from 050, except that a pedestrian halted on the roadway also counts as crossing.
- **Duty:** occupy a crosswalk. "Except in a crosswalk" is `meets_duty`.

**LVMC_11_30_070_B (business district).**
- The same crossing reading and the same crosswalk duty as 070-A.
- "In any business district" is the new assumption `asm.in_business_district`. The catalogue's `asm.in_business_or_residence_district` has a wider meaning, so it was not reused.

**LVMC_11_30_090 (sidewalk use).**
- **"Sidewalks are provided":** a sidewalk on the same way as the pedestrian's roadway, within `p.sidewalk_reach` of the pedestrian. This is a reach from the road user, so it is not a region-to-region relation.
- **Prohibition:** moving along a lane the pedestrian occupies.

**LVMC_11_30_100 (walking along a roadway).**
- **Applicability:** inside city limits (reused `asm.within_city_limits`), no sidewalk within reach, and moving along a lane or shoulder.
- **Duty:** move against the designated direction of every lane and shoulder occupied, or walking on the left side is impracticable. It is impracticable when an impassable section lies on the pedestrian's left within `p.walkway_practicability_reach`.
- **Span shape:** "shall, when practicable" is the standard span, because the validator allows only one obligation span.
- **"Traffic which may approach":** this names potential traffic. It is read through the carriers' designated direction, so the admitted aggregate `DEF-NRS-484A-285::traffic` is not claimed.
  - *Reversal:* if the gate requires the aggregate claim, read it as an extra condition that no traffic member is oncoming. This would not replace the direction reading.

## For the operator

- **Parameter values:** the run has not yet reviewed any parameter value these nodes use. Reused names are proposed again with the earlier batches' values. The new parameters are:
  - `p.perception_reaction_time`
  - `p.emergency_braking_deceleration`
  - `p.pedestrian_sudden_departure_window`
  - `p.pedestrian_passing_clearance`
  - `p.pedestrian_along_way_tolerance`
  - `p.crossing_route_angle_tolerance`
  - `p.sidewalk_reach`
  - `p.walkway_practicability_reach`
- **Pedestrian standstill tolerance:** `p.halt_speed_tolerance`, defined for vehicles, also serves as the pedestrian's speed resolution. Give pedestrians a parameter of their own if the source's pedestrian speed noise is larger.
- **Crosswalk axis:** the right half of a crosswalk (040) assumes the crosswalk's reference point is its centre and uses the pedestrian's heading as the crossing axis. No atom gives a crosswalk's own axis. Consider a crosswalk-axis attribute if labels disagree.
- **"Walk" covers wheelchairs:** "walk" and "walk or run" (020_o2, 090, 100) are read as any pedestrian movement, including in a wheelchair or on a device, because no atom tells gaits apart.
- **Pending dependencies:** 020_o1 depends on LVMC_11_30_060_A and LVMC_11_30_060_B, which are not yet published. It waits for them.

## Concept defects

None.
