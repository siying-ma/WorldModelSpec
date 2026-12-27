/-
  NRS_484B_777_1_o2 — NRS-484B-777-1

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    u1 (subject): 1. Every person operating a bicycle, an electric bicycle or an electric scooter
    u2 (condition): upon a roadway
    u3 (boilerplate): shall, except:
    u4 (exception): (a) When traveling at a lawful rate of speed
    u5 (standard): commensurate with the speed of
    u6 (exception): any nearby traffic;
    u7 (exception): (b) When preparing to turn left;
    u8 (boilerplate): or
    u9 (standard): (c) When doing so would not be safe,
    u10 (sibling): ride as near to the right side of the roadway
    u11 (sibling): as practicable,
    u12 (obligation): exercising
    u13 (standard): due care
    u14 (trigger): when passing
    u15 (trigger): a standing vehicle
    u16 (trigger): or one proceeding in the same direction.
    v1 (definitional): 2. For purposes of paragraph (c) of subsection 1, the conditions under which it is not safe to operate a bicycle, an electric bicycle or an electric scooter as near to the right side of the roadway as practicable include, without limitation:
    v2 (definitional): (a) When fixed or moving objects, parked or moving vehicles, bicycles, pedestrians, animals or surface hazards impede access to the right side of the roadway.
    v3 (definitional): (b) When a lane is too narrow for a bicycle and a vehicle to travel safely side by side within the lane.

  Elements (span → atoms, derived):
    u1: atoms ['ru.aggregate=DEF-NRS-484A-025::bicycle', 'ru.aggregate=DEF-NRS-484B-017::electric_bicycle', 'ru.aggregate=DEF-NRS-484B-018::electric_scooter'], derived ['drv.motion.at_rest']
    u2: atoms ['rel.occupies', 'st.roadway'], derived []
    u4: atoms ['kin.speed', 'dev.speed_limit_sign', 'dev.speed_limit_beacon', 'dev.governs', 'rel.occupies', 'st.travel_region'], derived []
    u6: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic', 'rel.surface_gap', 'rel.same_direction'], derived []
    u12: atoms ['rel.surface_gap'], derived []
    u14: atoms [], derived ['drv.interaction.passes_alongside']
    u15: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived ['drv.motion.standing']
    u16: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle', 'rel.same_direction'], derived ['drv.motion.at_rest']
    v1: atoms ['ru.aggregate=DEF-NRS-484A-025::bicycle', 'ru.aggregate=DEF-NRS-484B-017::electric_bicycle', 'ru.aggregate=DEF-NRS-484B-018::electric_scooter'], derived []
    v2: atoms ['st.obstruction', 'rel.bearing', 'prim.region_lateral_offset', 'st.region_geometry', 'st.road_edge', 'ru.aggregate=DEF-NRS-484A-320::vehicle', 'ru.aggregate=DEF-NRS-484A-025::bicycle', 'ru.aggregate=DEF-NRS-484A-165::pedestrian'], derived []
    v3: atoms ['st.lane_width', 'rel.occupies', 'st.lane'], derived []

  How each is written:
    u1: class = bicycle ∨ electric_bicycle ∨ electric_scooter aggregate; "operating" = ¬drv_motion_at_rest(s).
    u2: some roadway r that s occupies (rel_occupies).
    u14–u16: some road user v of the vehicle aggregate, v ≠ s, with drv_interaction_passes_alongside(s, v)
      and (drv_motion_standing(v) ∨ (¬drv_motion_at_rest(v) ∧ rel_same_direction(s, v))).
    u12/u13 (surrogate duty): for every such v, rel_surface_gap(s, v) (the distance) ≥
      p.bicycle_passing_clearance.
    u4 (meets_duty): for every travel region s occupies and every speed-limit sign governing it that is
      not of kind minimum and is in effect (every speed-limit beacon governing that region flashes),
      kin_speed(s) ≤ the sign's value.
    u5/u6 (meets_duty, with u4): some traffic road user t ≠ s, same direction, surface gap ≤
      p.nearby_traffic_reach; and for every such t, speed(s) ≥ speed(t) − p.commensurate_speed_margin.
    u7 (meets_duty): int.left_turn declared for s at a roadway s occupies (the u2 selection repeated).
    u9/v2/v3 (meets_duty): an obstruction whose lateral offset (prim_region_lateral_offset) is to the
      right of s and greater than that of a road edge on s's right, within p.right_side_access_reach of
      s's body (st_region_geometry_distance); or a road user of the vehicle, bicycle or pedestrian
      aggregate to s's right (rel_bearing "right"), its lateral bearing greater than such a road edge's
      offset, its longitudinal bearing between zero (abreast) and p.right_side_access_reach; or a lane s
      occupies whose width is below p.shared_lane_width.
    "nearer than the right road edge" is read as: there is a road edge on s's right (negative lateral
      offset) and the object's lateral offset is greater (closer to s) than that edge's.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_777_1_o2

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pBicyclePassingClearance : Term := .param "p.bicycle_passing_clearance"
def pCommensurateSpeedMargin : Term := .param "p.commensurate_speed_margin"
def pFollowingHeadingTolerance : Term := .param "p.following_heading_tolerance"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pNearbyTrafficReach : Term := .param "p.nearby_traffic_reach"
def pRightSideAccessReach : Term := .param "p.right_side_access_reach"
def pSharedLaneWidth : Term := .param "p.shared_lane_width"

def zeroMetres : Term := .lit Q.zero .metre

def agg (x : String) (id : String) : Formula := .atom "ru_aggregate" [.var x, .lit id] []
def conj : List Formula → Formula
  | [] => .tt
  | [φ] => φ
  | φ :: rest => .and φ (conj rest)
def disj : List Formula → Formula
  | [] => .ff
  | [φ] => φ
  | φ :: rest => .or φ (disj rest)

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-025::bicycle, ru.aggregate=DEF-NRS-484B-017::electric_bicycle, ru.aggregate=DEF-NRS-484B-018::electric_scooter -/
def clsS : Formula :=
  disj [ agg "s" "DEF-NRS-484A-025::bicycle"
       , agg "s" "DEF-NRS-484B-017::electric_bicycle"
       , agg "s" "DEF-NRS-484B-018::electric_scooter" ]

/-- u1 "operating": the device is not at rest (drv.motion.at_rest negated). -/
def operating : Formula := .not (.derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance])

/-- u2 "upon a roadway": s's footprint overlaps a roadway region r. -/
def onRoadway : Formula :=
  .existsRegion (.lit "roadway") "r" (.atom "rel_occupies" [vS, .var "r"] [])

/-- u14–u16: road user `v` is a vehicle (not s) that s passes alongside, standing or proceeding
    in the same direction. -/
def passedVehicle (v : String) : Formula :=
  conj [ agg v "DEF-NRS-484A-320::vehicle"
       , .not (.same (.var v) vS)
       , .derived "drv_interaction_passes_alongside" [vS, .var v]
           [pFollowingHeadingTolerance, pHaltSpeedTolerance]
       , .or (.derived "drv_motion_standing" [.var v] [pHaltSpeedTolerance])
             (.and (.not (.derived "drv_motion_at_rest" [.var v] [pHaltSpeedTolerance]))
                   (.atom "rel_same_direction" [vS, .var v] [pFollowingHeadingTolerance])) ]

/-- Applicability: u2 (condition): upon a roadway; u14 (trigger): when passing; u15 (trigger): a standing vehicle; u16 (trigger): or one proceeding in the same direction. -/
def applicability : Formula :=
  conj [ operating, onRoadway, .existsUser "v" (passedVehicle "v") ]

/-- u12/u13 "exercising due care" (surrogate): the surface gap to every passed vehicle is at least
    p.bicycle_passing_clearance. -/
def dueCare : Formula :=
  .forallUser "v" (.implies (passedVehicle "v")
    (.cmp (.measure "rel_surface_gap" [vS, .var "v"]) .ge pBicyclePassingClearance))

/-- u4 "a lawful rate of speed": s's speed is at most the value of every non-minimum speed-limit
    sign governing a travel region s occupies, the sign in effect where every speed-limit beacon
    governing that region flashes. -/
def lawfulSpeed : Formula :=
  .forallRegion (.lit "travel_region") "tr" (.implies (.atom "rel_occupies" [vS, .var "tr"] [])
    (.forallDevice (.lit "speed_limit_sign") "d" (.implies
      (conj [ .atom "dev_governs" [.var "d", .var "tr"] []
            , .not (.atom "dev_speed_limit_sign_kind" [.var "d", .lit "minimum"] [])
            , .forallDevice (.lit "speed_limit_beacon") "b" (.implies
                (.atom "dev_governs" [.var "b", .var "tr"] [])
                (.atom "dev_speed_limit_beacon_flashing" [.var "b"] [])) ])
      (.cmp (.measure "kin_speed" [vS]) .le (.measure "dev_speed_limit_sign_value" [.var "d"])))))

/-- u6 "nearby traffic": road user `t` of the traffic aggregate, not s, travelling s's way, within
    p.nearby_traffic_reach of it. -/
def nearbyTraffic (t : String) : Formula :=
  conj [ agg t "DEF-NRS-484A-285::traffic"
       , .not (.same (.var t) vS)
       , .atom "rel_same_direction" [vS, .var t] [pFollowingHeadingTolerance]
       , .cmp (.measure "rel_surface_gap" [vS, .var t]) .le pNearbyTrafficReach ]

/-- u5 "commensurate with the speed of" u6 "any nearby traffic". -/
def commensurate : Formula :=
  .and (.existsUser "t" (nearbyTraffic "t"))
       (.forallUser "t" (.implies (nearbyTraffic "t")
          (.cmp (.measure "kin_speed" [vS]) .ge
                (.sub (.measure "kin_speed" [.var "t"]) pCommensurateSpeedMargin))))

/-- u7 "preparing to turn left": int.left_turn declared for s at the roadway it is upon. -/
def preparingLeft : Formula :=
  .existsRegion (.lit "roadway") "r" (.and (.atom "rel_occupies" [vS, .var "r"] [])
    (.intent "int.left_turn" vS (.var "r")))

def offsetOf (r : String) : Term := .quantity "prim_region_lateral_offset" [vS, .var r] []

/-- A lateral offset `lat` (m, left positive) lies nearer to s than some road edge on s's right. -/
def insideRightEdge (lat : Term) : Formula :=
  .existsRegion (.lit "road_edge") "e"
    (.and (.cmp (offsetOf "e") .lt zeroMetres) (.cmp lat .gt (offsetOf "e")))

/-- u9/v2: an obstruction to s's right, nearer than the right road edge, within
    p.right_side_access_reach of s's body. -/
def obstructionImpedes : Formula :=
  .existsRegion (.lit "obstruction") "o" (conj
    [ .cmp (offsetOf "o") .lt zeroMetres
    , insideRightEdge (offsetOf "o")
    , .cmp (.measure "st_region_geometry_distance" [vS, .var "o"]) .le pRightSideAccessReach ])

/-- u9/v2: a vehicle, bicycle or pedestrian to s's right, nearer than the right road edge, abreast of
    or ahead of s within p.right_side_access_reach. -/
def roadUserImpedes : Formula :=
  .existsUser "u" (conj
    [ disj [ agg "u" "DEF-NRS-484A-320::vehicle"
           , agg "u" "DEF-NRS-484A-025::bicycle"
           , agg "u" "DEF-NRS-484A-165::pedestrian" ]
    , .atom "rel_bearing" [vS, .var "u", .lit "right"] []
    , insideRightEdge (.measure "rel_bearing" [vS, .var "u", .lit "y"])
    , .cmp (.measure "rel_bearing" [vS, .var "u", .lit "x"]) .ge zeroMetres
    , .cmp (.measure "rel_bearing" [vS, .var "u", .lit "x"]) .le pRightSideAccessReach ])

/-- u9/v3: a lane s overlaps narrower than p.shared_lane_width. -/
def narrowLane : Formula :=
  .existsRegion (.lit "lane") "l" (.and (.atom "rel_occupies" [vS, .var "l"] [])
    (.cmp (.measure "st_lane_width" [.var "l"]) .lt pSharedLaneWidth))

def notSafe : Formula := disj [obstructionImpedes, roadUserImpedes, narrowLane]

/-- Obligation: u4 (exception, meets_duty: beside the duty): (a) When traveling at a lawful rate of speed; u5 (standard): commensurate with the speed of; u6 (exception, meets_duty: beside the duty): any nearby traffic;; u7 (exception, meets_duty: beside the duty): (b) When preparing to turn left;; u9 (standard): (c) When doing so would not be safe,; u12 (obligation): exercising; u13 (standard): due care -/
def obligation : Formula :=
  disj [ dueCare, .and lawfulSpeed commensurate, preparingLeft, notSafe ]

def rule : Rule :=
  { id := "NRS_484B_777_1_o2"
    laws := ["NRS-484B-777-1"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := ["int.left_turn"]
    facts := []
    operationalizations :=
      [ { standard := "commensurate with the speed of"
          concepts := ["kin.speed", "rel.same_direction", "rel.surface_gap"]
          params := ["p.commensurate_speed_margin", "p.nearby_traffic_reach", "p.following_heading_tolerance"]
          convention := "As in NRS_484B_777_1_o1: some traffic road user travelling the rider's way lies within p.nearby_traffic_reach, and for every such road user t the rider's speed is at least t's speed less p.commensurate_speed_margin."
          surrogate := false }
      , { standard := "would not be safe"
          concepts := ["prim.region_lateral_offset", "rel.bearing", "rel.occupies", "st.lane", "st.lane_width", "st.obstruction", "st.region_geometry", "st.road_edge"]
          params := ["p.right_side_access_reach", "p.shared_lane_width"]
          convention := "As in NRS_484B_777_1_o1: an obstruction, or a road user of the vehicle, bicycle or pedestrian aggregate, to the right of the rider nearer than the right road edge and abreast of or ahead of it within p.right_side_access_reach; or a lane the rider overlaps narrower than p.shared_lane_width."
          surrogate := false }
      , { standard := "due care"
          concepts := ["rel.surface_gap"]
          params := ["p.bicycle_passing_clearance"]
          convention := "Same reading as LVMC_11_40_100_o2: the rider exercises due care in passing where the surface gap between its body and the passed vehicle's is at least p.bicycle_passing_clearance, the swing of an opened car door (door and mirror zone). Due care is the whole duty: surrogate."
          surrogate := true } ]
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := true
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_777_1_o2
