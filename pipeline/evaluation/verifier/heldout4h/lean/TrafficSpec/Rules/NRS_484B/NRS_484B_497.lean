/-
  NRS_484B_497 — NRS-484B-497

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    x1 (trigger): If a laned roadway is restricted to one direction
    x2 (subject): a person
    x3 (obligation): shall not stand or park
    x4 (subject): a vehicle
    x5 (condition): upon the left-hand side of such one-way roadway
    x6 (exception): unless official traffic-control devices are erected permitting such standing or parking

  Elements (span → atoms, derived):
    x1: atoms ['st.one_way_roadway', 'st.highway', 'st.on_way', 'st.lane', 'st.lane_adjacency'], derived []
    x2: atoms ['ru.subject'], derived []
    x3: atoms [], derived ['drv.motion.standing']
    x4: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    x5: atoms ['rel.occupies', 'st.one_way_roadway', 'st.lane_direction', 'st.road_edge', 'st.region_geometry', 'kin.position', 'st.on_way'], derived []
    x6: atoms ['dev.regulatory_sign', 'prim.conditions_hold', 'dev.governs', 'st.travel_region', 'rel.occupies', 'st.parking_space'], derived []

  How each span is written:
    x2, x4: `s` is the subject (`ru_subject s`, in the applicability) and a member of the aggregate
      DEF-NRS-484A-320::vehicle (`ru_aggregate`, its class).
    x1: some one-way roadway `w` that s's footprint overlaps (`rel_occupies s w`) lies on a highway `h`
      (`st_on_way w h`); laned: some lane `l` lying on `h` has a recorded neighbour `l2` of the same
      direction on its left or on its right (`st_lane_adjacency l left|right l2`).
    x5: with `d` the designated direction of `w` (`st_lane_direction w`), a road edge `e` lying on `h`
      is on the left where d × (ref(e) − pos(s)) > 0 and on the right where it is < 0 (the cross
      product written from the components of `st_lane_direction`, `st_region_geometry` and
      `kin_position`); s is on the left-hand side where some left edge `eL` is nearer to s's body
      (`st_region_geometry_distance s eL`) than every right edge `eR` — the nearest left edge is then
      nearer than every right edge.
    x6 (lifts_duty, negated in the applicability): some regulatory sign `d` of code
      parking_permitted whose conditions hold for s (`prim_conditions_hold d s`) governs a travel
      region `r` s's footprint overlaps; or s's footprint overlaps a parking space `p` of designation
      general.
    x3: the obligation is that s is not standing (`drv_motion_standing s` with
      p.halt_speed_tolerance).

  No choice beyond the record's own mapping was made; no narrowing is declared.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_497

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- Quantifier variables. -/
def vW : Arg := .var "w"
def vH : Arg := .var "h"
def vL : Arg := .var "l"
def vL2 : Arg := .var "l2"
def vEL : Arg := .var "eL"
def vER : Arg := .var "eR"
def vD : Arg := .var "d"
def vR : Arg := .var "r"
def vP : Arg := .var "p"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- A region lies on the highway `h` (st.on_way). -/
def onWay (r : Arg) : Formula := .atom "st_on_way" [r, vH] []

/-- x1 (laned): a lane lying on `h` has a recorded neighbour of the same direction on its left or
    on its right (st.lane, st.lane_adjacency). -/
def laned : Formula :=
  .existsRegion (.lit "lane") "l"
    (.and (onWay vL)
      (.existsRegion (.lit "lane") "l2"
        (.or (.atom "st_lane_adjacency" [vL, .lit "left", vL2] [])
             (.atom "st_lane_adjacency" [vL, .lit "right", vL2] []))))

/-- x5: the cross product of `w`'s designated direction with the vector from s's position to the
    reference point of road edge `e` (positive: `e` on the left of `w`'s direction). -/
def crossToEdge (e : Arg) : Term :=
  .sub
    (.mul (.measure "st_lane_direction" [vW, .lit "x"])
          (.sub (.measure "st_region_geometry" [e, .lit "y"]) (.measure "kin_position" [vS, .lit "y"])))
    (.mul (.measure "st_lane_direction" [vW, .lit "y"])
          (.sub (.measure "st_region_geometry" [e, .lit "x"]) (.measure "kin_position" [vS, .lit "x"])))

/-- x5: the ground distance from s's body to road edge `e` (st.region_geometry). -/
def edgeDistance (e : Arg) : Term := .measure "st_region_geometry_distance" [vS, e]

/-- x5: s is upon the left-hand side of `w`: some road edge on `h`, on the left of `w`'s direction,
    is nearer to s's body than every road edge on `h` on the right of it. -/
def leftHandSide : Formula :=
  .existsRegion (.lit "road_edge") "eL"
    (.and (.and (onWay vEL) (.cmp (crossToEdge vEL) .gt zeroMetres))
      (.forallRegion (.lit "road_edge") "eR"
        (.implies (.and (onWay vER) (.cmp (crossToEdge vER) .lt zeroMetres))
          (.cmp (edgeDistance vEL) .lt (edgeDistance vER)))))

/-- x6: an official traffic-control device permits standing or parking where s is: a
    parking_permitted regulatory sign whose conditions hold for s governs a travel region s
    overlaps, or s overlaps a parking space of designation general. -/
def permitted : Formula :=
  .or
    (.existsDevice (.lit "regulatory_sign") "d"
      (.and (.and (.atom "dev_regulatory_sign_code" [vD, .lit "parking_permitted"] [])
                  (.derived "prim_conditions_hold" [vD, vS] []))
        (.existsRegion (.lit "travel_region") "r"
          (.and (.atom "dev_governs" [vD, vR] []) (.atom "rel_occupies" [vS, vR] [])))))
    (.existsRegion (.lit "parking_space") "p"
      (.and (.atom "rel_occupies" [vS, vP] [])
            (.atom "st_parking_space_designation" [vP, .lit "general"] [])))

/-- Applicability: x1 (trigger): If a laned roadway is restricted to one direction; x5 (condition): upon the left-hand side of such one-way roadway; x6 (exception, lifts_duty: negated): unless official traffic-control devices are erected permitting such standing or parking -/
def applicability : Formula :=
  .and (.atom "ru_subject" [vS] [])
    (.and
      (.existsRegion (.lit "one_way_roadway") "w"
        (.and (.atom "rel_occupies" [vS, vW] [])
          (.existsRegion (.lit "highway") "h"
            (.and (onWay vW) (.and laned leftHandSide)))))
      (.not permitted))

/-- Obligation: x3 (obligation): shall not stand or park -/
def obligation : Formula :=
  .not (.derived "drv_motion_standing" [vS] [pHaltSpeedTolerance])

def rule : Rule :=
  { id := "NRS_484B_497"
    laws := ["NRS-484B-497"]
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

end TrafficSpec.Rules.NRS_484B_497
