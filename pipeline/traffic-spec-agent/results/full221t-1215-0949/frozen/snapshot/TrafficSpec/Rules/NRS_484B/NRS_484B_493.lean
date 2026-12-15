/-
  NRS_484B_493 — NRS-484B-493

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    w1 (trigger): When official traffic-control devices are erected giving notice thereof
    w2 (subject): a person
    w3 (obligation): shall not stand or park
    w4 (subject): a vehicle
    w5 (condition): upon the left-hand side of a one-way
    w6 (condition): street

  Elements (span → atoms, derived):
    w1: atoms ['dev.regulatory_sign', 'prim.conditions_hold', 'dev.governs', 'st.travel_region', 'st.curb_zone', 'rel.occupies'], derived []
    w2: atoms ['ru.subject'], derived []
    w3: atoms [], derived ['drv.motion.standing']
    w4: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    w5: atoms ['rel.occupies', 'st.one_way_roadway', 'st.highway', 'st.on_way', 'st.lane_direction', 'st.road_edge', 'st.region_geometry', 'kin.position'], derived []

  How each is written:
    w2, w4 (class of s): `ru_subject s` and `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
    w6: the declared assumption `asm.within_city_limits`.
    w5: some one_way_roadway w that s occupies (`rel_occupies`), lying (`st_on_way`) on some highway
        h; with d = `st_lane_direction w` (x, y), the side of a road edge e lying on h is the sign of
        the cross product d × (ref(e) − pos(s)), ref(e) = `st_region_geometry e` (x, y), pos(s) =
        `kin_position s` (x, y): positive is left, negative right. s is upon the left-hand side
        where some left edge eL on h has a body distance (`st_region_geometry_distance s eL`)
        smaller than that to every right edge eR on h.
    w1: inside the same highway h: a regulatory_sign d of code no_standing, no_parking or
        no_stopping whose conditions hold for s (`prim_conditions_hold d s`) governs
        (`dev_governs`) a travel_region r that s occupies; or a curb_zone c of kind no_parking or
        no_stopping lying on h that s occupies.
    w3: `not (drv_motion_standing s [p.halt_speed_tolerance])`.

  No choice beyond the record's: no narrowing is declared.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_493

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

def vW : Arg := .var "w"
def vH : Arg := .var "h"

/-- The cross product of w's designated direction with the vector from s's position to the
    reference point of road edge `e`: positive where e lies on the left of w's direction. -/
def sideCross (e : String) : Term :=
  .sub
    (.mul (.measure "st_lane_direction" [vW, .lit "x"])
      (.sub (.measure "st_region_geometry" [.var e, .lit "y"]) (.measure "kin_position" [vS, .lit "y"])))
    (.mul (.measure "st_lane_direction" [vW, .lit "y"])
      (.sub (.measure "st_region_geometry" [.var e, .lit "x"]) (.measure "kin_position" [vS, .lit "x"])))

/-- Ground distance from s's body to road edge `e`. -/
def edgeDistance (e : String) : Term := .measure "st_region_geometry_distance" [vS, .var e]

/-- w5: s is upon the left-hand side of w (on highway h): some left edge on h is nearer to s's
    body than every right edge on h. -/
def leftHandSide : Formula :=
  .existsRegion (.lit "road_edge") "eL"
    (.and (.atom "st_on_way" [.var "eL", vH] [])
      (.and (.cmp (sideCross "eL") .gt zeroMetres)
        (.forallRegion (.lit "road_edge") "eR"
          (.implies
            (.and (.atom "st_on_way" [.var "eR", vH] []) (.cmp (sideCross "eR") .lt zeroMetres))
            (.cmp (edgeDistance "eL") .lt (edgeDistance "eR"))))))

/-- w1: devices giving notice of the prohibition of standing or parking at the region s overlaps. -/
def notice : Formula :=
  .or
    (.existsDevice (.lit "regulatory_sign") "d"
      (.and
        (.or (.atom "dev_regulatory_sign_code" [.var "d", .lit "no_standing"] [])
          (.or (.atom "dev_regulatory_sign_code" [.var "d", .lit "no_parking"] [])
            (.atom "dev_regulatory_sign_code" [.var "d", .lit "no_stopping"] [])))
        (.and (.derived "prim_conditions_hold" [.var "d", vS] [])
          (.existsRegion (.lit "travel_region") "r"
            (.and (.atom "dev_governs" [.var "d", .var "r"] [])
              (.atom "rel_occupies" [vS, .var "r"] []))))))
    (.existsRegion (.lit "curb_zone") "c"
      (.and
        (.or (.atom "st_curb_zone_kind" [.var "c", .lit "no_parking"] [])
          (.atom "st_curb_zone_kind" [.var "c", .lit "no_stopping"] []))
        (.and (.atom "st_on_way" [.var "c", vH] [])
          (.atom "rel_occupies" [vS, .var "c"] []))))

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula :=
  .and (.atom "ru_subject" [vS] [])
    (.atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] [])

/-- Applicability: w1 (trigger): When official traffic-control devices are erected giving notice thereof; w5 (condition): upon the left-hand side of a one-way; w6 (condition): street -/
def applicability : Formula :=
  .and (.asm "asm.within_city_limits")
    (.existsRegion (.lit "one_way_roadway") "w"
      (.and (.atom "rel_occupies" [vS, vW] [])
        (.existsRegion (.lit "highway") "h"
          (.and (.atom "st_on_way" [vW, vH] [])
            (.and leftHandSide notice)))))

/-- Obligation: w3 (obligation): shall not stand or park -/
def obligation : Formula :=
  .not (.derived "drv_motion_standing" [vS] [pHaltSpeedTolerance])

def rule : Rule :=
  { id := "NRS_484B_493"
    laws := ["NRS-484B-493"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    purposes := [.standingOrParking, .deviceInstruction]
    assumptions := ["asm.within_city_limits"]
    intentions := []
    facts := []
    operationalizations := []
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_493
