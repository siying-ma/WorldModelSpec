/-
  NRS_484B_777_1_o1 — NRS-484B-777-1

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
    u10 (obligation): ride as near to the right side of the roadway
    u11 (standard): as practicable,
    u12 (sibling): exercising
    u13 (sibling): due care
    u14 (sibling): when passing
    u15 (sibling): a standing vehicle
    u16 (sibling): or one proceeding in the same direction.
    v1 (definitional): 2. For purposes of paragraph (c) of subsection 1, the conditions under which it is not safe to operate a bicycle, an electric bicycle or an electric scooter as near to the right side of the roadway as practicable include, without limitation:
    v2 (definitional): (a) When fixed or moving objects, parked or moving vehicles, bicycles, pedestrians, animals or surface hazards impede access to the right side of the roadway.
    v3 (definitional): (b) When a lane is too narrow for a bicycle and a vehicle to travel safely side by side within the lane.

  Elements (span → atoms, derived):
    u1: atoms ['ru.aggregate=DEF-NRS-484A-025::bicycle', 'ru.aggregate=DEF-NRS-484B-017::electric_bicycle', 'ru.aggregate=DEF-NRS-484B-018::electric_scooter'], derived ['drv.motion.at_rest']
    u2: atoms ['rel.occupies', 'st.roadway'], derived []
    u4: atoms ['kin.speed', 'dev.speed_limit_sign', 'dev.speed_limit_beacon', 'dev.governs', 'rel.occupies', 'st.travel_region'], derived []
    u6: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic', 'rel.surface_gap', 'rel.same_direction'], derived []
    u10: atoms ['prim.region_lateral_offset', 'st.road_edge', 'rel.occupies', 'st.roadway'], derived ['drv.motion.at_rest']
    v1: atoms ['ru.aggregate=DEF-NRS-484A-025::bicycle', 'ru.aggregate=DEF-NRS-484B-017::electric_bicycle', 'ru.aggregate=DEF-NRS-484B-018::electric_scooter'], derived []
    v2: atoms ['st.obstruction', 'rel.bearing', 'prim.region_lateral_offset', 'st.region_geometry', 'st.road_edge', 'ru.aggregate=DEF-NRS-484A-320::vehicle', 'ru.aggregate=DEF-NRS-484A-025::bicycle', 'ru.aggregate=DEF-NRS-484A-165::pedestrian'], derived []
    v3: atoms ['st.lane_width', 'rel.occupies', 'st.lane'], derived []

  How each span is written.
    u1/v1  class of s: ru_aggregate of s with the bicycle, electric bicycle or electric scooter
           aggregate; "operating" (and u10's "ride"): not drv_motion_at_rest (p.halt_speed_tolerance).
    u2     some st.roadway r with rel_occupies s r (applicability).
    u10/u11 the duty: some st.road_edge e lying to the rider's right
           (prim_region_lateral_offset s e ≤ 0) whose offset magnitude is at most
           p.bicycle_right_edge_offset. "The nearest right edge within the bound" and "some right
           edge within the bound" are the same statement, so the nearest edge is not singled out.
    u4     lawful speed: for every travel region r1 s occupies, every maximum speed limit sign d
           governing r1 and in effect there has a value at least s's speed. "In effect by the beacon
           reading": the sign is out of effect on r1 where a speed limit beacon governing r1 is
           observed not flashing (no device-to-device relation exists to tie a beacon to its own
           sign, so the beacon is tied to the sign through the region both govern).
    u5/u6  commensurate with nearby traffic: some road user t ≠ s of the traffic aggregate,
           rel_same_direction (p.following_heading_tolerance), rel_surface_gap ≤ p.nearby_traffic_reach;
           and for every such t, s's speed ≥ t's speed − p.commensurate_speed_margin.
    u7     some roadway r s occupies (the region of u2, re-selected) with int.left_turn of s at r.
    u9/v2  a road user u ≠ s of the vehicle, bicycle or pedestrian aggregate with rel_bearing s u
           lateral (component "y") negative, greater than the offset of every road edge lying to
           s's right (nearer across the heading than the right edge), longitudinal (component "x")
           at least zero and at most p.right_side_access_reach; or an st.obstruction o whose
           prim_region_lateral_offset is negative, greater than that of every right road edge,
           with st_region_geometry_distance s o ≤ p.right_side_access_reach.
    u9/v3  some st.lane l with rel_occupies s l and st_lane_width l < p.shared_lane_width.
    The three exceptions are meets_duty: each is disjoined with the duty in the obligation.

  Choices the record left open (declared as narrowings):
    u9  "abreast of or ahead of" a road user is read on rel.bearing's longitudinal component of
        the other road user's reference point: not behind the rider's reference point (≥ 0).

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_777_1_o1

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pBicycleRightEdgeOffset : Term := .param "p.bicycle_right_edge_offset"
def pCommensurateSpeedMargin : Term := .param "p.commensurate_speed_margin"
def pFollowingHeadingTolerance : Term := .param "p.following_heading_tolerance"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pNearbyTrafficReach : Term := .param "p.nearby_traffic_reach"
def pRightSideAccessReach : Term := .param "p.right_side_access_reach"
def pSharedLaneWidth : Term := .param "p.shared_lane_width"

def zeroMetres : Term := .lit Q.zero .metre

/-- Membership of the road user `x` in an admitted aggregate. -/
def agg (x : String) (id : String) : Formula := .atom "ru_aggregate" [.var x, .lit id] []

/-- `x`'s footprint overlaps region `r`. -/
def occ (x r : String) : Formula := .atom "rel_occupies" [.var x, .var r] []

/-- The signed lateral offset (left positive) of region `r` from s. -/
def offset (r : String) : Term := .quantity "prim_region_lateral_offset" [vS, .var r] []

def speedOf (x : String) : Term := .measure "kin_speed" [.var x]

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-025::bicycle, ru.aggregate=DEF-NRS-484B-017::electric_bicycle, ru.aggregate=DEF-NRS-484B-018::electric_scooter -/
def clsS : Formula :=
  .or (agg "s" "DEF-NRS-484A-025::bicycle")
    (.or (agg "s" "DEF-NRS-484B-017::electric_bicycle") (agg "s" "DEF-NRS-484B-018::electric_scooter"))

/-- u1 "operating", u10 "ride": the device is not at rest. -/
def atRest : Formula := .derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]

/-- Applicability: u1 operating; u2 (condition): upon a roadway -/
def applicability : Formula :=
  .and (.not atRest) (.existsRegion (.lit "roadway") "r" (occ "s" "r"))

/-- u10/u11: a road edge lying to s's right within p.bicycle_right_edge_offset of its reference point. -/
def duty : Formula :=
  .existsRegion (.lit "road_edge") "e"
    (.and (.cmp (offset "e") .le zeroMetres)
      (.cmp (.abs (offset "e")) .le pBicycleRightEdgeOffset))

/-- u4: a maximum speed limit sign in effect on a travel region s occupies — not on a region a
    speed limit beacon governs and is observed not flashing. -/
def signInEffect (r : String) : Formula :=
  .not (.existsDevice (.lit "speed_limit_beacon") "b"
    (.and (.atom "dev_governs" [.var "b", .var r] [])
      (.not (.atom "dev_speed_limit_beacon_flashing" [.var "b"] []))))

/-- u4 (exception): traveling at a lawful rate of speed. -/
def lawfulSpeed : Formula :=
  .forallRegion (.lit "travel_region") "r1"
    (.implies (occ "s" "r1")
      (.forallDevice (.lit "speed_limit_sign") "d"
        (.implies
          (.and (.atom "dev_governs" [.var "d", .var "r1"] [])
            (.and (.atom "dev_speed_limit_sign_kind" [.var "d", .lit "maximum"] [])
              (signInEffect "r1")))
          (.cmp (speedOf "s") .le (.measure "dev_speed_limit_sign_value" [.var "d"])))))

/-- u6: road user `t` is nearby traffic travelling s's way. -/
def nearbyTraffic (t : String) : Formula :=
  .and (.not (.same (.var t) vS))
    (.and (agg t "DEF-NRS-484A-285::traffic")
      (.and (.atom "rel_same_direction" [vS, .var t] [pFollowingHeadingTolerance])
        (.cmp (.measure "rel_surface_gap" [vS, .var t]) .le pNearbyTrafficReach)))

/-- u5: some nearby traffic, and s's speed commensurate with every nearby road user's. -/
def commensurate : Formula :=
  .and (.existsUser "t" (nearbyTraffic "t"))
    (.forallUser "t2"
      (.implies (nearbyTraffic "t2")
        (.cmp (speedOf "s") .ge (.sub (speedOf "t2") pCommensurateSpeedMargin))))

/-- Exception (a): u4, u5, u6. -/
def exceptionSpeed : Formula := .and lawfulSpeed commensurate

/-- Exception (b): u7, the declared left-turn plan of s at the roadway it occupies. -/
def exceptionLeftTurn : Formula :=
  .existsRegion (.lit "roadway") "r" (.and (occ "s" "r") (.intent "int.left_turn" vS (.var "r")))

/-- A lateral position `lat` (left positive, from s) nearer to s across its heading than every
    road edge lying to its right. -/
def nearerThanRightEdge (e : String) (lat : Term) : Formula :=
  .forallRegion (.lit "road_edge") e
    (.implies (.cmp (offset e) .le zeroMetres) (.cmp lat .gt (offset e)))

def bearingLat (u : String) : Term := .measure "rel_bearing" [vS, .var u, .lit "y"]
def bearingLong (u : String) : Term := .measure "rel_bearing" [vS, .var u, .lit "x"]

/-- v2: a vehicle, bicycle or pedestrian to s's right, nearer than the right edge, abreast or ahead
    within p.right_side_access_reach. -/
def userImpedes : Formula :=
  .existsUser "u"
    (.and (.not (.same (.var "u") vS))
      (.and (.or (agg "u" "DEF-NRS-484A-320::vehicle")
              (.or (agg "u" "DEF-NRS-484A-025::bicycle") (agg "u" "DEF-NRS-484A-165::pedestrian")))
        (.and (.cmp (bearingLat "u") .lt zeroMetres)
          (.and (nearerThanRightEdge "eu" (bearingLat "u"))
            (.and (.cmp (bearingLong "u") .ge zeroMetres)
              (.cmp (bearingLong "u") .le pRightSideAccessReach))))))

/-- v2: an obstruction to s's right, nearer than the right edge, within p.right_side_access_reach. -/
def obstructionImpedes : Formula :=
  .existsRegion (.lit "obstruction") "o"
    (.and (.cmp (offset "o") .lt zeroMetres)
      (.and (nearerThanRightEdge "eo" (offset "o"))
        (.cmp (.measure "st_region_geometry_distance" [vS, .var "o"]) .le pRightSideAccessReach)))

/-- v3: a lane s occupies is narrower than p.shared_lane_width. -/
def laneTooNarrow : Formula :=
  .existsRegion (.lit "lane") "l"
    (.and (occ "s" "l") (.cmp (.measure "st_lane_width" [.var "l"]) .lt pSharedLaneWidth))

/-- Exception (c): u9 read through v2 and v3. -/
def exceptionUnsafe : Formula := .or userImpedes (.or obstructionImpedes laneTooNarrow)

/-- Obligation: u10/u11 the duty, or (each meets_duty) u4–u6, u7, u9. -/
def obligation : Formula :=
  .or duty (.or exceptionSpeed (.or exceptionLeftTurn exceptionUnsafe))

def rule : Rule :=
  { id := "NRS_484B_777_1_o1"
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
          convention := "Speed matching: the rider's speed is commensurate with nearby traffic where at least one traffic road user travelling its way lies within p.nearby_traffic_reach and, for every such road user t, the rider's speed is at least t's speed less p.commensurate_speed_margin (the speed differential below which no platoon forms behind it). The bound moves with each nearby road user's speed."
          surrogate := false }
      , { standard := "would not be safe"
          concepts := ["prim.region_lateral_offset", "rel.bearing", "rel.occupies", "st.lane", "st.lane_width", "st.obstruction", "st.region_geometry", "st.road_edge"]
          params := ["p.right_side_access_reach", "p.shared_lane_width"]
          convention := "Read through the listed conditions of subsection 2: access to the right side is impeded where an obstruction or a road user of the vehicle, bicycle or pedestrian aggregate lies to the right of the rider, nearer to it across its heading than the right road edge (prim.region_lateral_offset, rel.bearing lateral component), abreast of or ahead of it within p.right_side_access_reach (rel.bearing longitudinal component; st.region_geometry ground distance for an obstruction); a lane is too narrow where a lane the rider's footprint overlaps has a width (st.lane_width) below p.shared_lane_width, the width a bicycle and a car need side by side with their clearances."
          surrogate := false }
      , { standard := "as practicable"
          concepts := ["prim.region_lateral_offset", "st.road_edge"]
          params := ["p.bicycle_right_edge_offset"]
          convention := "Same reading as LVMC_11_40_100_o1: the magnitude of the lateral offset from the rider's reference point to the right road edge is at most p.bicycle_right_edge_offset, a gutter and edge shy distance plus half a bicycle's operating width."
          surrogate := false } ]
    residues := []  -- the node's, verbatim; not yours to change
    narrowings :=
      [ { span := "u9"
          why := "\"Abreast of or ahead of\" a road user is read on rel.bearing's longitudinal component: the other road user's reference point is not behind the rider's (component at least zero)."
          kind := "reading" } ]
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_777_1_o1
