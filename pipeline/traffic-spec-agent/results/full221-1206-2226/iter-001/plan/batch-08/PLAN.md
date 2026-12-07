# Plan — batch 08 (LVMC 11.52: parking, standing and stopping)

No law-local aggregates (`aggregates.jsonl` is empty). No new concepts: every node reuses the
concepts already proposed this iteration, `drv.motion.at_rest` and `drv.motion.standing`.

**Shared reading of "stand", "park" and "stop".** "Stand" (DEF-NRS-484A-250) is `drv.motion.standing`.
That concept treats an open door as receiving or discharging passengers. "Park" (DEF-NRS-484A-155) is
"the standing of a vehicle … otherwise than temporarily … loading or unloading of merchandise or
passengers". So every parked vehicle stands, and "stand or park" is standing. Where "park" stands
alone (030(B), 050), it is also read through `drv.motion.standing`: loading or unloading shows as an
open door (an `observable_reading`, category `purpose`), and "temporarily" is not bounded. "Stop" has
two definitions. In 130(A)(3) the word is prohibited, so DEF-NRS-484A-260 applies within its own
scope: any halt, `drv.motion.at_rest`. Its exceptions are the ones the text itself states.
- **Reversal signal:** a labelled case where a vehicle with an open door is judged parked.

**Defined term "traffic".** In 040(A), 050, 070 and 130(A)(3), "direction of lawful traffic
movement" and "free movement of (vehicular) traffic" name a lane direction or a width, not road
users. So the traffic aggregate is claimed only where road users are actually read (130(A)(3) s4).
- **Reversal signal:** a validator or reviewer requiring the aggregate on those words.

## LVMC_11_52_030_B
**Decision:** a duty node, not a permission node. The lead-in "The parking of vehicles is prohibited
or restricted in certain zones" is the obligation; the yellow curb zone (`st.curb_zone` colour
yellow, anchored by `rel.occupies`) is the trigger. The commercial-vehicle and taxicab uses are
`meets_duty` exceptions:
- **Commercial vehicle** loading or unloading freight is read through an open door (`sig.door_open`).
- **Taxicab** loading, unloading or waiting for passengers is read through its halt.
- **"In accordance with the conditions and times posted on an accompanying sign"** means every
  `parking_restricted` zone sign that governs a travel region the vehicle occupies has its
  conditions holding for it (`prim.conditions_hold`). This is vacuous where no such sign is present.

**Reason:** the words restrict the zone, so a permission-only reading would drop the restriction.

**Reversal signals:**
- A labelled yellow-zone case outside the posted hours where an ordinary vehicle is held compliant.
  That would move the sign's conditions from the exceptions into the applicability.
- A commercial vehicle with its doors closed whose driver is unloading out of view, labelled
  compliant.

## LVMC_11_52_040_A
**Decision:**
- **Obligation:** not standing in a roadway.
- **Exception (`meets_duty`):** "other than parallel … headed in the direction of lawful traffic
  movement". It is read as the normalised heading having a component along the designated direction
  of each lane or roadway occupied of at least `p.parallel_parking_heading_tolerance` (proposed).
- **"Except as otherwise provided in this Chapter"** is composed as an exception, `reads: rule`, on
  `LVMC_11_52_070`. Where angle parking is permitted, a standing vehicle cannot be parallel, so
  070's whole applicability provides otherwise.

The validator refuses `no_effect` entries on this span because it names no law by id. So the other
chapter nodes (030(A), 030(B), 050, 060, 110, 130(A)(3)) are recorded here as cumulative: none of them
permits a non-parallel alignment.

**Reversal signals:**
- The reference resolving to law ids. That would require the `no_effect` entries.
- Labels showing vehicles halted in traffic at an angle in a lane being excused.

## LVMC_11_52_040_B
**Decision:**
- **Trigger:** "shall stand or park" — a vehicle standing in a roadway.
- **Obligation:** "with the wheels … farther than eighteen inches from the curb or edge of the
  roadway". Violated where every road edge (`st.road_edge`) lies more than the literal 18 in from
  the body (`st.region_geometry`).
- **Exception:** `LVMC_11_52_070` composed as in 040(A).

No atom gives the position of the wheels, so the body outline is read in their place. This is a
narrowing on the obligation span: a body farther than 18 in means the wheels are farther still. It
misses only wheels set in from the body side by more than the remaining margin.

**Reversal signal:** labels where a vehicle's body is within 18 in of the curb but its wheels are
judged beyond it. That would call for a wheel-position atom gap.

## LVMC_11_52_050
**Decision:**
- **Trigger:** parking (standing) on a street or alley (`st.highway`, `st.alley`).
- **Obligation:** the width-left span, with the literal 10 ft. On each side of the vehicle, the
  available width is the distance from its body to the nearest road edge on that side (side from
  `prim.region_lateral_offset`). It is reduced to the lateral `rel.surface_gap` to any other road
  user at rest abreast of it on that side ("under such conditions"). One side free is compliant.

**Reversal signal:** labels counting moving traffic or non-road-user objects as narrowing the width.

## LVMC_11_52_060
**Decision:** the whole sentence is one obligation span, with the literal 15 ft. The projection from
a road edge is:
- the body's ground distance to that edge, plus
- the full length times |cross(d, h)|, plus
- the full width times |dot(d, h)|,

where d is the designated direction of the lane or roadway occupied (running with the curb) and h is
the heading. The rule is violated where the vehicle is at rest and the projection from every road
edge exceeds 15 ft. Three readings are disclosed:
- "project" is read for a vehicle at rest;
- the load counts only as far as the source's recorded extent includes it;
- the curb is the nearest road edge.

An attached trailer is a vehicle (DEF-LVMC-11-02-170 "a vehicle …"), so it is judged as its own
subject or as part of a combination body. The trailer aggregate is therefore not claimed separately.

**Reversal signal:** a vehicle halted in traffic far from the curb (for example at a red light) being
labelled not applicable. The rule now judges it violated. That would restrict the rule to a vehicle
at the curb.

## LVMC_11_52_070
**Decision:**
- **Trigger:** "Where angle parking is permitted" — the vehicle overlaps a parking space whose
  `angle_marking` is true or that an `angle_parking` regulatory sign governs
  (`dev.governs_parking_space`). The engineer's determination and signage clauses are conditions
  read through that sign or marking (status readings).
- **Obligation:** not standing.
- **Exception (`meets_duty`):** the front points toward lawful traffic. This holds where at least one
  lane lies within `p.angle_parking_lane_reach` (proposed) of the body, and the heading has a positive
  component along each such lane's direction.

**Reversal signal:** stalls opening onto a lane farther than the reach, or two-way lanes both within
reach.

## LVMC_11_52_110
**Decision:**
- **Obligation:** not standing unattended (`drv.motion.standing`, `ru.occupant_count` zero).
- **Exceptions (`meets_duty`):** the required acts — engine stopped (`kin.engine_running`), brake
  set (`kin.parking_brake`), and on a grade (`st.grade` beyond `p.grade_resolution`) the front wheels
  turned toward the nearest road edge's side (`kin.steer_angle` sign against
  `prim.region_lateral_offset`, beyond `p.steer_angle_resolution`).
- **"locking the ignition, removing the key"** has no atom. An exception span that cannot be carried
  is never dropped, so it is filed as **atom gap `kin.ignition_secured`**. The node is not coded, and
  the law is blocked until that atom exists.

The validator first refused this law with several obligation spans: exactly one is allowed, and an
obligation-side residue may not be that span. That is why the required acts are exceptions.

**Reversal signal:** the operator adding the atom, or approving key removal as an abstraction.

## LVMC_11_52_130_A3
**Decision:**
- **Obligation:** "shall stop, stand or park", read against what the posting restricts. A
  `no_stopping` sign or a red `no_stopping`/`restricted_parking` curb zone forbids any halt. A
  `no_standing`/`no_parking` sign forbids standing.
- **Place (conditions):**
  - vehicle on a highway;
  - a regulatory sign governing a region it occupies, with conditions holding (`prim.conditions_hold`);
  - or a red curb zone. For a `restricted_parking` red zone ("EMERGENCY VEHICLES ONLY" / "ARMORED
    CARS ONLY") the duty binds vehicles that are neither `ru.emergency_vehicle` nor an
    `ru.official_vehicle` of kind `armored_car`, because the zone kind does not tell the two legends
    apart.
- **Exceptions (`meets_duty`):**
  - the conflict exception, read through `prim.closest_approach_*` against other traffic
    (`p.conflict_horizon`, `p.conflict_clearance`);
  - "in compliance with law" as `required_by halt`;
  - officer or device directions: officer showing stop, a red or flashing-red signal head governing
    the occupied region, or a stop sign whose stop line marks the occupied carrier, within
    `p.stop_point_tolerance`.

**Reversal signal:** an armored car labelled violated at an emergency-only red zone. That would need a
zone-legend attribute (an atom gap).

## For the operator
- **Atom gap `kin.ignition_secured` (LVMC-11-52-110, span "locking the ignition, removing the
  key"):** the law is blocked until this atom is added, or key removal is approved as an omitted
  qualification.
- **`kin.steer_angle` has no stated sign convention.** 110 reads it left-positive, as `kin.yaw_rate`
  is. Please confirm, or add the convention to the contract.
- **"Except as otherwise provided in this Chapter" (040(A), 040(B)) names no law by id.** Only 070,
  which provides otherwise, is composed. The other chapter nodes are cumulative, and `no_effect`
  entries on them are refused by the validator.
- **`st.curb_zone` cannot tell an "EMERGENCY VEHICLES ONLY" red zone from an "ARMORED CARS ONLY"
  one.** A legend or class attribute would let 130(A)(3) bind each class exactly.
- **Proposed parameters (values await review):** `p.parallel_parking_heading_tolerance`,
  `p.angle_parking_lane_reach`, `p.grade_resolution`, `p.steer_angle_resolution`. Re-proposed with
  their catalogued values: `p.halt_speed_tolerance`, `p.conflict_clearance`, `p.conflict_horizon`,
  `p.stop_point_tolerance`.
