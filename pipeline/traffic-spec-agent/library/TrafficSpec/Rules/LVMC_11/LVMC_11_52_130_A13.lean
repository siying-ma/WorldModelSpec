/-
  LVMC_11_52_130_A13 — LVMC-11-52-130-A13

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    e1 (subject): (A) No person
    e2 (obligation): shall stop, stand or park
    e3 (subject): a vehicle
    e4 (exception): except when necessary to avoid conflict with other traffic
    e5 (exception): in compliance with law
    e6 (exception): or the directions of a police officer
    e7 (exception): or a traffic control device
    e8 (boilerplate): in any of the following places
    e9 (condition): (13) Within thirty feet
    e10 (condition): of any official traffic control signal or device
    e11 (condition): located at the side of any roadway, highway, street or other public thoroughfare

  Elements (span → atoms, derived):
    e1: atoms ['ru.subject'], derived []
    e2: atoms [], derived ['drv.motion.at_rest']
    e3: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    e4: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic', 'prim.closest_approach_within', 'prim.closest_approach_distance', 'rel.surface_gap'], derived ['drv.interaction.in_path_ahead']
    e6: atoms ['dev.governs', 'dev.human_direction', 'rel.occupies', 'st.travel_region'], derived []
    e7: atoms ['dev.governs', 'dev.railway_signal_or_gate', 'dev.stop_sign', 'dev.traffic_signal', 'rel.occupies', 'st.crosswalk', 'st.entrance_of', 'st.intersection', 'st.lane', 'st.lane_enters', 'st.railway_crossing', 'st.region_geometry', 'st.stop_line', 'st.travel_region'], derived []
    e9: atoms ['dev.position', 'kin.position', 'kin.heading', 'kin.extent'], derived []
    e10: atoms ['dev.traffic_signal', 'dev.lane_control_signal', 'dev.speed_limit_beacon', 'dev.crossing_warning_signal', 'dev.stop_sign', 'dev.yield_sign', 'dev.speed_limit_sign', 'dev.regulatory_sign', 'dev.zone_sign', 'dev.railway_signal_or_gate', 'dev.temporary_traffic_control', 'dev.governs', 'rel.occupies', 'st.on_way', 'st.highway', 'st.travel_region'], derived []
    e11: atoms ['dev.mounting'], derived []

  Literals the text states (each written through its Units constructor):
    e9: 30 ft — thirty feet

  How each span is written:
    e1, e3 (class of s): `ru_subject s` and `ru_aggregate s DEF-NRS-484A-320::vehicle`.
    e9–e11 (applicability): some highway h s occupies (`rel_occupies`) and some travel region r
      lying on it (`st_on_way`), and, for one of the eleven device kinds e10 lists, some device d
      of that kind that governs r (`dev_governs`), is mounted at the roadside
      (`dev_mounting d roadside`, e11), and lies within thirty feet of s's body (e9): the ground
      distance from s's oriented body box (kin.position, kin.heading, kin.extent) to d's recorded
      position (`dev_position`). That distance is computed exactly in s's frame: the device offset
      along s's heading (lon) and across it (lat); e = 2|lon| − length is twice the signed excess
      outside the box along, and e + |e| four times the outside distance along (zero inside);
      likewise across with the width; the sum of the squares of those is compared with the
      square of four times thirty feet. No `cond` is used (each would be split into cases before
      evaluation), and no literal other than the text's thirty feet.
    e2 (duty): `not (drv_motion_at_rest s p.halt_speed_tolerance)`, joined by `or` with the four
      meets_duty exceptions:
    e4: some road user u, not s, of DEF-NRS-484A-285::traffic, either in s's path ahead
      (`drv_interaction_in_path_ahead s u`) with the body gap (`rel_surface_gap s u`, the
      distance read) at most p.queue_standstill_gap, or with
      `prim_closest_approach_within s u p.conflict_horizon` and the closest-approach centre
      distance below p.conflict_clearance.
    e5: `requiredBy halt s`.
    e6: some human_direction device of role police_officer with indication stop governing a
      travel region s occupies.
    e7: a halt-directing device (a stop sign; a traffic signal head showing circular_red, a
      red_arrow of any direction or flashing_red; a railway signal or gate with lights flashing or
      gate lowering, down or raising) governing a carrier c (travel region) s occupies; c enters
      an intersection i (`st_lane_enters c i`) and is an approach carrier per the st.lane_enters
      contract (c is a lane, `st_lane c`, or no lane s occupies enters i); and s's body lies within
      p.stop_point_tolerance (`st_region_geometry_distance`) of a stop line or crosswalk marking
      c's entrance (`st_entrance_of`), or of i. For a railway device, also: s's body within
      p.crossing_queue_reach of a railway crossing, with the device governing a carrier s
      occupies.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.LVMC_11_52_130_A13

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pCrossingQueueReach : Term := .param "p.crossing_queue_reach"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pQueueStandstillGap : Term := .param "p.queue_standstill_gap"
def pStopPointTolerance : Term := .param "p.stop_point_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-- e9: the literal thirty feet. -/
def thirtyFeet : Term := .lit (Units.feet 30) .metre

/-- Class of `s`: ru.subject, ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula :=
  .and (.atom "ru_subject" [vS] [])
       (.atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] [])

-- ---------------------------------------------------------------------------------------------
-- e9: ground distance from s's body outline to a device's position, at most thirty feet
-- ---------------------------------------------------------------------------------------------

/-- The device offset from s's reference point, along and across s's heading, and the test that
    the oriented box of s lies within thirty feet of the device position. -/
def withinThirtyFeetOf (d : String) : Formula :=
  let dx : Term := .sub (.measure "dev_position" [.var d, .lit "x"]) (.measure "kin_position" [vS, .lit "x"])
  let dy : Term := .sub (.measure "dev_position" [.var d, .lit "y"]) (.measure "kin_position" [vS, .lit "y"])
  let hx : Term := .measure "kin_heading" [vS, .lit "x"]
  let hy : Term := .measure "kin_heading" [vS, .lit "y"]
  let lon : Term := .add (.mul dx hx) (.mul dy hy)
  let lat : Term := .sub (.mul dy hx) (.mul dx hy)
  let len : Term := .measure "kin_extent" [vS, .lit "length"]
  let wid : Term := .measure "kin_extent" [vS, .lit "width"]
  -- signed excess of twice the offset over the full extent: twice the outside distance where
  -- positive; x + |x| is four times the outside distance (zero where the offset is inside)
  let exLon : Term := .sub (.add (.abs lon) (.abs lon)) len
  let exLat : Term := .sub (.add (.abs lat) (.abs lat)) wid
  let outLon4 : Term := .add exLon (.abs exLon)
  let outLat4 : Term := .add exLat (.abs exLat)
  let reach4 : Term := .add (.add thirtyFeet thirtyFeet) (.add thirtyFeet thirtyFeet)
  .cmp (.add (.mul outLon4 outLon4) (.mul outLat4 outLat4)) .le (.mul reach4 reach4)

/-- e11, e9: device d of the travel region r is mounted at the roadside and s's body is within
    thirty feet of it. -/
def roadsideDeviceNear (d : String) : Formula :=
  .and (.atom "dev_governs" [.var d, .var "r"] [])
    (.and (.atom "dev_mounting" [.var d, .lit "roadside"] [])
          (withinThirtyFeetOf d))

/-- e10: the kinds of official traffic control signal or device. -/
def deviceKinds : List String :=
  [ "traffic_signal", "lane_control_signal", "speed_limit_beacon", "crossing_warning_signal",
    "stop_sign", "yield_sign", "speed_limit_sign", "regulatory_sign", "zone_sign",
    "railway_signal_or_gate", "temporary_traffic_control" ]

/-- The disjunction of the formulas, as a balanced tree (shallow nesting). -/
def anyOf (φs : List Formula) : Formula :=
  go φs.length φs
where
  go : Nat → List Formula → Formula
  | 0, _ => .ff
  | _, [] => .ff
  | _, [φ] => φ
  | fuel + 1, φs =>
    let h := φs.length / 2
    .or (go fuel (φs.take h)) (go fuel (φs.drop h))

/-- Applicability: e9 (condition): (13) Within thirty feet; e10 (condition): of any official traffic control signal or device; e11 (condition): located at the side of any roadway, highway, street or other public thoroughfare -/
def applicability : Formula :=
  .existsRegion (.lit "highway") "h"
    (.and (.atom "rel_occupies" [vS, .var "h"] [])
      (.existsRegion (.lit "travel_region") "r"
        (.and (.atom "st_on_way" [.var "r", .var "h"] [])
          (anyOf (deviceKinds.map fun k => Formula.existsDevice (.lit k) "d" (roadsideDeviceNear "d"))))))

-- ---------------------------------------------------------------------------------------------
-- The obligation and its meets_duty exceptions
-- ---------------------------------------------------------------------------------------------

/-- e2: s at rest. -/
def atRest : Formula := .derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]

/-- e4: some other road user u of the traffic aggregate holds s in place or is in conflict with it. -/
def avoidConflict : Formula :=
  .existsUser "u"
    (.and (.not (.same (.var "u") vS))
      (.and (.atom "ru_aggregate" [.var "u", .lit "DEF-NRS-484A-285::traffic"] [])
        (.or
          (.and (.derived "drv_interaction_in_path_ahead" [vS, .var "u"] [])
                (.cmp (.measure "rel_surface_gap" [vS, .var "u"]) .le pQueueStandstillGap))
          (.and (.derived "prim_closest_approach_within" [vS, .var "u"] [pConflictHorizon])
                (.cmp (.quantity "prim_closest_approach_distance" [vS, .var "u"] [pConflictHorizon])
                      .lt pConflictClearance)))))

/-- e5: a halt some rule of the library requires of s. -/
def inComplianceWithLaw : Formula := .requiredBy .halt "s"

/-- e6: a police officer's direction to stop governing a travel region s occupies. -/
def policeDirection : Formula :=
  .existsDevice (.lit "human_direction") "p"
    (.and (.atom "dev_human_direction_role" [.var "p", .lit "police_officer"] [])
      (.and (.atom "dev_human_direction_indication" [.var "p", .lit "stop"] [])
        (.existsRegion (.lit "travel_region") "c"
          (.and (.atom "dev_governs" [.var "p", .var "c"] [])
                (.atom "rel_occupies" [vS, .var "c"] [])))))

/-- s's body lies within the tolerance of region `r`. -/
def bodyWithin (r : String) (tol : Term) : Formula :=
  .cmp (.measure "st_region_geometry_distance" [vS, .var r]) .le tol

/-- e7: carrier c, which s occupies, is an approach carrier to an intersection i, and s's body
    lies within the stop-point tolerance of the stop line or crosswalk marking c's entrance, or of
    i. -/
def atMarkOf (c : String) : Formula :=
  .existsRegion (.lit "intersection") "i"
    (.and (.atom "st_lane_enters" [.var c, .var "i"] [])
      (.and
        (.or (.atom "st_lane" [.var c] [])
             (.not (.existsRegion (.lit "lane") "k"
                     (.and (.atom "rel_occupies" [vS, .var "k"] [])
                           (.atom "st_lane_enters" [.var "k", .var "i"] [])))))
        (.or (.existsRegion (.lit "stop_line") "l"
               (.and (.atom "st_entrance_of" [.var "l", .var c] []) (bodyWithin "l" pStopPointTolerance)))
          (.or (.existsRegion (.lit "crosswalk") "w"
                 (.and (.atom "st_entrance_of" [.var "w", .var c] []) (bodyWithin "w" pStopPointTolerance)))
               (bodyWithin "i" pStopPointTolerance)))))

/-- A railway signal or gate directing a halt: lights flashing, or gate lowering, down or raising. -/
def railwayActive (d : String) : Formula :=
  anyOf
    [ .atom "dev_railway_signal_or_gate_lights" [.var d, .lit "flashing"] [],
      .atom "dev_railway_signal_or_gate_gate" [.var d, .lit "lowering"] [],
      .atom "dev_railway_signal_or_gate_gate" [.var d, .lit "down"] [],
      .atom "dev_railway_signal_or_gate_gate" [.var d, .lit "raising"] [] ]

/-- A traffic signal head showing an indication to halt: circular_red, a red_arrow, flashing_red. -/
def signalRed (d : String) : Formula :=
  anyOf
    [ .atom "dev_traffic_signal_shows" [.var d, .lit "circular_red"] [],
      .atom "dev_traffic_signal_shows" [.var d, .lit "red_arrow(left)"] [],
      .atom "dev_traffic_signal_shows" [.var d, .lit "red_arrow(right)"] [],
      .atom "dev_traffic_signal_shows" [.var d, .lit "red_arrow(straight)"] [],
      .atom "dev_traffic_signal_shows" [.var d, .lit "red_arrow(u_turn)"] [],
      .atom "dev_traffic_signal_shows" [.var d, .lit "flashing_red"] [] ]

/-- e7: some device directing a halt governs carrier `c`: a stop sign, a red signal head, or an
    active railway signal or gate. -/
def haltDeviceGoverns (c : String) : Formula :=
  .or (.existsDevice (.lit "stop_sign") "d" (.atom "dev_governs" [.var "d", .var c] []))
    (.or (.existsDevice (.lit "traffic_signal") "d"
           (.and (.atom "dev_governs" [.var "d", .var c] []) (signalRed "d")))
         (.existsDevice (.lit "railway_signal_or_gate") "d"
           (.and (.atom "dev_governs" [.var "d", .var c] []) (railwayActive "d"))))

/-- e7: a traffic control device directing s to halt, s at the place it directs: at the mark of
    a carrier s occupies that such a device governs, or, for a railway device governing a carrier
    s occupies, within the crossing queue reach of a railway crossing. -/
def deviceDirection : Formula :=
  .or (.existsRegion (.lit "travel_region") "c"
        (.and (.atom "rel_occupies" [vS, .var "c"] [])
          (.and (haltDeviceGoverns "c") (atMarkOf "c"))))
    (.and (.existsRegion (.lit "travel_region") "c"
            (.and (.atom "rel_occupies" [vS, .var "c"] [])
              (.existsDevice (.lit "railway_signal_or_gate") "d"
                (.and (.atom "dev_governs" [.var "d", .var "c"] []) (railwayActive "d")))))
          (.existsRegion (.lit "railway_crossing") "x" (bodyWithin "x" pCrossingQueueReach)))

/-- Obligation: e2 (obligation): shall stop, stand or park; e4 (exception, meets_duty: beside the duty): except when necessary to avoid conflict with other traffic; e5 (exception, meets_duty: beside the duty): in compliance with law; e6 (exception, meets_duty: beside the duty): or the directions of a police officer; e7 (exception, meets_duty: beside the duty): or a traffic control device -/
def obligation : Formula :=
  .or (.not atRest)
    (.or avoidConflict
      (.or inComplianceWithLaw
        (.or policeDirection deviceDirection)))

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
    residues := []
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.LVMC_11_52_130_A13
