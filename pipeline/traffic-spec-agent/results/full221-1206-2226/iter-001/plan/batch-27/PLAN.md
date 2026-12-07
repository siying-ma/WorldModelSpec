# Plan — batch 27: NRS 484B.450(1)(d)–(k)

All eight lines share the lead-in of subsection 1. Each line has one obligation span, so each gives one node, with its id taken from the law id. Every node segments the lead-in the same way and maps it as the sibling nodes NRS_484B_450_1a/b/c do in the mapping index (rule 7). Only the place condition differs from node to node. No concept records are proposed: every notion is covered by a concept already proposed this iteration (`drv.motion.at_rest`, `drv.motion.standing`, `drv.interaction.in_path_ahead`, `drv.position.halted_short_of_entrance_mark`), reused by id. No gaps, no compositions, no law-local aggregates (`aggregates.jsonl` is empty).

## Shared lead-in (all nodes)

- **Subject.** "1. A person" → `ru.subject`. This is an `observable_reading` of category `agency`: the vehicle's controlled motion is what is checked. "a vehicle" → `ru.aggregate=DEF-NRS-484A-320::vehicle` (admitted). The binder is `s` alone. Other road users are quantified inside the exceptions, so a lone vehicle is still judged.
- **Obligation.** "shall not stop, stand or park" → `drv.motion.at_rest` or `drv.motion.standing`.
  - The definitions table marks "stop" ambiguous between DEF-NRS-484A-255 ("when required") and DEF-NRS-484A-260 ("when prohibited"). Each states its own scope, and this clause prohibits, so the words fall under 260 ("any halting, even momentarily").
  - Park (155) is a kind of standing (250), and standing is a kind of halting (260). The prohibition of all three is therefore a prohibition of any halt.
  - 260's own exception is the same as the lead-in's exception spans, so it is carried whole by them.
  - Declared purpose: `standing_or_parking`, with the paired `purpose_standing_or_parking_halt` and `_move` witnesses.
  - Reversal signal: a reviewer ruling that 255 governs a prohibition. That would not change the formula, since at rest is the same state either way.
- **Exceptions.** All four are `meets_duty` and joined by "or":
  - **Conflict with other traffic** is read both ways, as the ontology's convention requires:
    - a queue: `drv.interaction.in_path_ahead` with `rel.surface_gap` ≤ `p.queue_standstill_gap`;
    - a closest approach from any lane: `prim.closest_approach_*` with `p.conflict_horizon` and `p.conflict_clearance`.
    - Both read road users of `ru.aggregate=DEF-NRS-484A-285::traffic` other than `s`.
  - **"in compliance with law"** names no rule, so it is a rule-set operator: `required_by` with conduct `halt` and who `s`.
  - **Police officer** → `dev.human_direction`, role `police_officer`, indication `stop`, governing a travel region `s` occupies.
  - **Official traffic-control device** → a stop sign, or a traffic signal showing circular_red, red_arrow or flashing_red, read only where `s` is halted at the stopping place of the carrier that device governs (`drv.position.halted_short_of_entrance_mark`); or a railway signal or gate that is active and governs the region `s` is on. "official" is an `observable_reading` of category `status`.
  - Reversal signal: a gate finding that the `requiredBy` library already covers the device halt. In that case alternative (iv) could be dropped as redundant.

## NRS_484B_450_1d — fire hydrant

- **(A)** The ground distance from the body to a hydrant (`st.fire_hydrant`, `st.region_geometry`) is ≤ the literal 15 ft, and parallel parking is permitted at `s`'s place. That is read as:
  - no no_parking/no_standing/no_stopping sign whose conditions hold governs the travel region `s` is on;
  - no curb zone of kind no_parking, no_stopping or fire_lane;
  - the place is not an angle-parking place.
- **(B)** That distance is ≤ the literal 20 ft, angle parking is permitted, and the local ordinance holds.
  - Angle parking is permitted where `s` is in a parking space governed by an angle_parking sign whose conditions hold, or whose `angle_marking` is true.
  - "a local ordinance requires the greater distance" is a jurisdictional fact that the scene does not show. It is carried by the new assumption `asm.local_ordinance_greater_hydrant_distance`, read as a legal region class: the territory of a local authority with such an ordinance.
- The text is applied literally: where parking is prohibited altogether, or angle parking is permitted with no such ordinance, (d) does not apply.
- Reversal signals:
  - the operator classing the ordinance as a map-record fact rather than an assumption;
  - a ruling that "permitted" needs a positive parking_permitted sign.

## NRS_484B_450_1e — on a crosswalk

`rel.occupies` with `st.crosswalk`, marked or unmarked, which matches both limbs of DEF-NRS-484A-065. Reversal signal: none expected.

## NRS_484B_450_1f — within 20 ft of a crosswalk

`st.region_geometry` distance from the body to `st.crosswalk` ≤ the literal 20 ft; this is zero on the crosswalk itself. This mapping is the same as LVMC (12). Branch_3 shows that a halt at the stop line under a stop sign is excepted by alternative (iv).

## NRS_484B_450_1g — approach to a side-mounted signal

- "traffic-control signal" (DEF-NRS-484A-290) is `dev.traffic_signal`, in any state. "located at the side of a highway" is `mounting = roadside`.
- "Upon the approach" means:
  - `s` is on a travel region `c` the head governs, directly or through an intersection the head governs that `c` enters (`st.lane_enters`);
  - the head lies ahead of `s` along `c`'s designated direction.
- "Within 30 feet" is the component along `c` of the vector from `kin.position` to `dev.position`, minus half of `s`'s length (`kin.extent`). That is the distance from `s`'s front to the head, measured along the approach.
- Reversal signals:
  - a label set measuring straight-line distance to the head rather than distance along the approach;
  - a ruling that "side of a highway" means outside the highway's boundary rather than roadside mounting.

## NRS_484B_450_1h — safety zone

- "Safety zone" is `st.safety_zone` (DEF-NRS-484B-057), and "curb" is `st.road_edge`.
- "Between": the zone and the curb lie on opposite sides of `s` (`prim.region_lateral_offset` signs differ), and `s` is abreast of the zone along its carrier (`prim.region_gap_along` = 0).
- "the adjacent curb" is the road edge nearest `s` on its side, provided no edge beyond the zone on the zone's side is nearer the zone. This is computed from the offsets of each region relative to `s`; there is no region–region relation atom.
- "within 30 feet of points on the curb … opposite the ends": the gap along the carrier squared, plus the body's distance to the curb squared, is ≤ (literal 30 ft)².
- Reversal signal: a reviewer reading "between … and the adjacent curb" as satisfied by any curb across from the zone.

## NRS_484B_450_1i — railroad

`st.railway_track` of kind `railroad` (DEF-NRS-484A-200 excludes streetcars). The outline of the track runs along its outermost rails, so the `st.region_geometry` distance to that outline is the distance to the nearest rail, ≤ the literal 50 ft. This matches LVMC (8). Branch_2 shows a halt at an active gate is excepted.

## NRS_484B_450_1j — fire station entrance

- **(A)** The distance to `st.fire_station_entrance` is ≤ the literal 20 ft.
- **(B)** `s` is on the highway the entrance lies on (`st.on_way`) and on the side opposite it, and the distance to that same entrance is ≤ the literal 75 ft. "Opposite side" means some road edge on that highway is at a lateral offset from `s` of the opposite sign to the entrance's and of smaller magnitude.
- "that entrance" is one variable shared by spans p2 and p3.
- "Driveway" (DEF-NRS-484A-190) says "in private ownership". The law's words "any fire station" reach stations whatever their owner, and the atom records the station's own entrance, so the ownership words restrict nothing the scene records.
- Reversal signal: a reviewer requiring the ownership condition. That would be an atom gap, since ownership is not observed.

## NRS_484B_450_1k — excavation or obstruction

- **Place.** `st.obstruction` of any kind (an excavation included), lying on the highway `s` is on, with `s` abreast of it along its carrier (`prim.region_gap_along` = 0). This covers both alongside and opposite.
- **Standard (not a surrogate).** "would obstruct traffic" is operationalized with `p.free_passage_width`, re-proposed with the value and convention NRS_484B_440_1_o2 gave it. The halt would obstruct traffic where the clear ground between `s` and the obstruction, and between `s` and the nearest road edge on its other side, are both narrower than that width.
- A reading narrowing discloses two limits:
  - actual traffic behind `s` is not required;
  - the clear width is not split by direction of travel.
- Reversal signal: labels treating a one-lane remainder on a two-way street as obstructing. That would call for a per-direction width.

## Parameters

Every node re-proposes the parameters that earlier batches proposed and that are still uncatalogued, with the same name, value, unit and convention: `p.halt_speed_tolerance`, `p.queue_standstill_gap`, `p.conflict_horizon`, `p.conflict_clearance` and `p.stop_point_tolerance`. Node (k) also re-proposes `p.free_passage_width`. The statutory distances are literals in feet.

## For the operator

- **New assumption** `asm.local_ordinance_greater_hydrant_distance`, used by (d). A trace near a hydrant at an angle-parking place must declare it, or the (B) branch of (d) is unknown.
- **(d)** reads "parallel parking is permitted" as "no prohibition at the place, and no angle-parking sign or marking". Under this literal reading, (d) does not apply where all parking is prohibited; other rules govern those places.
- **(j)** reads DEF-NRS-484A-190's ownership words as narrowing nothing the scene records.
- **(g)** measures "within 30 feet" along the approach carrier, to the signal head's position.
