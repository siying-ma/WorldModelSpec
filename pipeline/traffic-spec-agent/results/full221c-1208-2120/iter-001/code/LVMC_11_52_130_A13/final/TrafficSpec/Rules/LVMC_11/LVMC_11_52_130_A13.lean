/-
  LVMC_11_52_130_A13 — LVMC-11-52-130-A13

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    h1 (subject): (A) No person
    h2 (obligation): shall stop, stand or park
    h3 (subject): a vehicle
    h4 (exception): except when necessary to avoid conflict with other traffic
    h5 (exception): in compliance with law
    h6 (exception): or the directions of a police officer or a traffic control device
    h7 (boilerplate): in any of the following places
    h8 (condition): (13) Within thirty feet of any official traffic control signal or device
    h9 (condition): located at the side of any roadway, highway, street or other public thoroughfare

  Elements (span → atoms, derived):
    h1: atoms ['ru.subject'], derived []
    h2: atoms [], derived ['drv.motion.at_rest']
    h3: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    h4: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic', 'rel.surface_gap', 'prim.closest_approach_within', 'prim.closest_approach_distance'], derived ['drv.interaction.in_path_ahead']
    h6: atoms ['dev.human_direction', 'dev.governs', 'dev.stop_sign', 'dev.traffic_signal', 'dev.railway_signal_or_gate', 'rel.occupies', 'st.travel_region', 'st.intersection', 'st.railway_crossing', 'st.region_geometry'], derived ['drv.position.halted_short_of_entrance_mark']
    h8: atoms ['dev.position', 'kin.position', 'kin.heading', 'kin.extent', 'dev.traffic_signal', 'dev.pedestrian_signal', 'dev.lane_control_signal', 'dev.speed_limit_beacon', 'dev.crossing_warning_signal', 'dev.stop_sign', 'dev.yield_sign', 'dev.speed_limit_sign', 'dev.regulatory_sign', 'dev.zone_sign', 'dev.railway_signal_or_gate', 'dev.temporary_traffic_control'], derived []
    h9: atoms ['dev.mounting'], derived []

  Literals the text states (each written through its Units constructor):
    h8: 30 ft — thirty feet

  How each span is written.
    h1, h3: the binder `s` is the judged road user (`ru_subject`) and a member of the admitted
      aggregate DEF-NRS-484A-320::vehicle (`ru_aggregate`).
    h8, h9: for each control-device kind the record lists, some device `d` of that kind (one
      `existsDevice` per kind, joined by `or`) is mounted `roadside` (`dev_mounting`) and lies within
      the literal 30 ft of s's body outline. The outline is the rectangle `kin_position`,
      `kin_heading` and `kin_extent` place; the device point (`dev_position`) is resolved in s's
      frame (lon, lat) and the ground distance from the rectangle is
      √(max(|lon|−L/2,0)² + max(|lat|−W/2,0)²). It is compared squared and scaled by four, with
      E = 2|a| − F and 2·max(E,0) = E + |E| (no `cond`, no literal other than the text's 30 ft):
      (E_lon + |E_lon|)² + (E_lat + |E_lat|)² ≤ (4 · 30 ft)². A person directing traffic is no
      kind quantified here, as the record says.
      OPEN: the gate returns UNANCHORED_VARIABLE on `d`: it accepts no comparison of the device's
      location with s's as an anchor, and no claimed atom relates a device to a road user
      (see task_result.md).
    h2: the duty is that s is not at rest (`drv_motion_at_rest`, p.halt_speed_tolerance).
    h4 (meets_duty, beside the duty): some road user `o` other than s, of the aggregate
      DEF-NRS-484A-285::traffic, either lies in s's path ahead (`drv_interaction_in_path_ahead s o`)
      with the gap between the bodies (`rel_surface_gap`, its distance read) at most
      p.queue_standstill_gap, or approaches s within p.conflict_horizon
      (`prim_closest_approach_within`) to a closest-approach centre distance below
      p.conflict_clearance (`prim_closest_approach_distance`).
    h5 (meets_duty): `requiredBy .halt "s"`.
    h6 (meets_duty): three limbs, as the record states them —
      (a) a `human_direction` device with role police_officer and indication stop governs
          (`dev_governs`) a travel region s's footprint overlaps (`rel_occupies`);
      (b) s is halted short of the entrance mark of a carrier c (a `travel_region`) into an
          intersection x (`drv_position_halted_short_of_entrance_mark`, p.halt_speed_tolerance,
          p.stop_point_tolerance), and c is governed by a stop sign, or by a traffic signal head
          showing circular_red, red_arrow (any direction), flashing_red or circular_yellow;
      (c) a railway signal or gate whose lights are flashing or whose gate is not up (lowering,
          down or raising: a crossing with no gate, `none`, has no gate that is down) governs a
          travel region s overlaps, and s's body lies within p.stop_point_tolerance of a railway
          crossing (`st_region_geometry_distance`).

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.LVMC_11_52_130_A13

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pQueueStandstillGap : Term := .param "p.queue_standstill_gap"
def pStopPointTolerance : Term := .param "p.stop_point_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-- h8: the text's thirty feet. -/
def thirtyFeet : Term := .lit (Units.feet 30) .metre

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula :=
  .and (.atom "ru_subject" [vS] [])
    (.atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] [])

-- ---------------------------------------------------------------------------------------------
-- h8: the ground distance between s's body outline and a device's location.
-- ---------------------------------------------------------------------------------------------

/-- The device's offset from s's reference point, world frame. -/
def devDx (d : String) : Term :=
  .sub (.measure "dev_position" [.var d, .lit "x"]) (.measure "kin_position" [vS, .lit "x"])
def devDy (d : String) : Term :=
  .sub (.measure "dev_position" [.var d, .lit "y"]) (.measure "kin_position" [vS, .lit "y"])

def headX : Term := .measure "kin_heading" [vS, .lit "x"]
def headY : Term := .measure "kin_heading" [vS, .lit "y"]

/-- The offset along s's heading and across it. -/
def devLon (d : String) : Term := .add (.mul (devDx d) headX) (.mul (devDy d) headY)
def devLat (d : String) : Term := .sub (.mul (devDy d) headX) (.mul (devDx d) headY)

def bodyLength : Term := .measure "kin_extent" [vS, .lit "length"]
def bodyWidth : Term := .measure "kin_extent" [vS, .lit "width"]
/-- Twice the thirty feet. -/
def reach2 : Term := .add thirtyFeet thirtyFeet

/-- Four times the excess of an offset beyond the body's half-size along that axis, never
    negative: with E = 2|a| − full (twice the signed excess), E + |E| = 2·max(E, 0). -/
def quadExcess (a full : Term) : Term :=
  let e : Term := .sub (.add (.abs a) (.abs a)) full
  .add e (.abs e)

def exLon (d : String) : Term := quadExcess (devLon d) bodyLength
def exLat (d : String) : Term := quadExcess (devLat d) bodyWidth

/-- The device lies within thirty feet of s's body outline: the ground distance from the
    rectangle, taken four times, at most four times thirty feet, compared squared. -/
def withinThirtyFeet (d : String) : Formula :=
  let reach4 : Term := .add reach2 reach2
  .cmp (.add (.mul (exLon d) (exLon d)) (.mul (exLat d) (exLat d))) .le (.mul reach4 reach4)

/-- h9: mounted at the side of the roadway. -/
def roadside (d : String) : Formula := .atom "dev_mounting" [.var d, .lit "roadside"] []

/-- The control-device kinds of h8. -/
def controlKinds : List String :=
  [ "traffic_signal", "pedestrian_signal", "lane_control_signal", "speed_limit_beacon",
    "crossing_warning_signal", "stop_sign", "yield_sign", "speed_limit_sign", "regulatory_sign",
    "zone_sign", "railway_signal_or_gate", "temporary_traffic_control" ]

def nearRoadsideDevice (k : String) : Formula :=
  .existsDevice (.lit k) "d" (.and (roadside "d") (withinThirtyFeet "d"))

def anyOf : List Formula → Formula
  | [] => .ff
  | [φ] => φ
  | φ :: rest => .or φ (anyOf rest)

/-- Applicability: h8 (condition): (13) Within thirty feet of any official traffic control signal or device; h9 (condition): located at the side of any roadway, highway, street or other public thoroughfare -/
def applicability : Formula := anyOf (controlKinds.map nearRoadsideDevice)

-- ---------------------------------------------------------------------------------------------
-- Obligation.
-- ---------------------------------------------------------------------------------------------

/-- h2: s at rest. -/
def atRest : Formula := .derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]

/-- h4: a halt necessary to avoid conflict with other traffic. -/
def avoidsConflict : Formula :=
  let o : Arg := .var "o"
  .existsUser "o"
    (.and (.not (.same o vS))
      (.and (.atom "ru_aggregate" [o, .lit "DEF-NRS-484A-285::traffic"] [])
        (.or
          (.and (.derived "drv_interaction_in_path_ahead" [vS, o] [])
            (.cmp (.measure "rel_surface_gap" [vS, o]) .le pQueueStandstillGap))
          (.and (.derived "prim_closest_approach_within" [vS, o] [pConflictHorizon])
            (.cmp (.quantity "prim_closest_approach_distance" [vS, o] [pConflictHorizon]) .lt
              pConflictClearance)))))

/-- h5: a halt some rule of the library requires of s. -/
def requiredHalt : Formula := .requiredBy .halt "s"

/-- h6 (a): a police officer's stop direction governs a travel region s overlaps. -/
def policeStop : Formula :=
  .existsDevice (.lit "human_direction") "p"
    (.and (.atom "dev_human_direction_role" [.var "p", .lit "police_officer"] [])
      (.and (.atom "dev_human_direction_indication" [.var "p", .lit "stop"] [])
        (.existsRegion (.lit "travel_region") "r"
          (.and (.atom "dev_governs" [.var "p", .var "r"] [])
            (.atom "rel_occupies" [vS, .var "r"] [])))))

/-- The red-type indications of h6 (b). -/
def haltIndication (g : String) : Formula :=
  anyOf ([ "circular_red", "red_arrow(left)", "red_arrow(right)", "red_arrow(straight)",
           "red_arrow(u_turn)", "flashing_red", "circular_yellow" ].map fun i =>
    .atom "dev_traffic_signal_shows" [.var g, .lit i] [])

/-- h6 (b): halted at the stopping place of an approach a stop sign or a red-type signal governs. -/
def deviceHaltAtEntrance : Formula :=
  .existsRegion (.lit "travel_region") "c"
    (.existsRegion (.lit "intersection") "x"
      (.and (.derived "drv_position_halted_short_of_entrance_mark" [vS, .var "c", .var "x"]
              [pHaltSpeedTolerance, pStopPointTolerance])
        (.or
          (.existsDevice (.lit "stop_sign") "g" (.atom "dev_governs" [.var "g", .var "c"] []))
          (.existsDevice (.lit "traffic_signal") "g"
            (.and (.atom "dev_governs" [.var "g", .var "c"] []) (haltIndication "g"))))))

/-- h6 (c): a railway signal or gate active over a travel region s overlaps, s near a crossing. -/
def railwayHalt : Formula :=
  .and
    (.existsDevice (.lit "railway_signal_or_gate") "w"
      (.and
        (.or (.atom "dev_railway_signal_or_gate_lights" [.var "w", .lit "flashing"] [])
          (anyOf ([ "lowering", "down", "raising" ].map fun k =>
            .atom "dev_railway_signal_or_gate_gate" [.var "w", .lit k] [])))
        (.existsRegion (.lit "travel_region") "r"
          (.and (.atom "dev_governs" [.var "w", .var "r"] [])
            (.atom "rel_occupies" [vS, .var "r"] [])))))
    (.existsRegion (.lit "railway_crossing") "k"
      (.cmp (.measure "st_region_geometry_distance" [vS, .var "k"]) .le pStopPointTolerance))

/-- Obligation: h2 (obligation): shall stop, stand or park; h4 (exception, meets_duty: beside the duty): except when necessary to avoid conflict with other traffic; h5 (exception, meets_duty: beside the duty): in compliance with law; h6 (exception, meets_duty: beside the duty): or the directions of a police officer or a traffic control device -/
def obligation : Formula :=
  anyOf [ .not atRest, avoidsConflict, requiredHalt, policeStop, deviceHaltAtEntrance, railwayHalt ]

def rule : Rule :=
  { id := "LVMC_11_52_130_A13"
    laws := ["LVMC-11-52-130-A13"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    purposes := [.standingOrParking]
    assumptions := []
    intentions := []
    facts := []
    operationalizations := []
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.LVMC_11_52_130_A13
