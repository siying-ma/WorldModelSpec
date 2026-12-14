/-
  LVMC_11_30_070_A — LVMC-11-30-070-A

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    d1 (condition): (A) Between adjacent intersections
    d2 (condition): at which traffic-control signals are in operation
    d3 (subject): pedestrians
    d4 (obligation): shall not cross at any place
    d5 (exception): except in a crosswalk

  Elements (span → atoms, derived):
    d1: atoms ['rel.occupies', 'st.lane', 'st.intersection', 'st.highway', 'st.on_way', 'prim.region_offset_along'], derived []
    d2: atoms [], derived ['drv.control.stop_go_signal_operating']
    d3: atoms ['ru.aggregate=DEF-NRS-484A-165::pedestrian'], derived []
    d4: atoms ['rel.occupies', 'st.roadway'], derived ['drv.motion.moves_along_carrier']
    d5: atoms ['rel.occupies', 'st.crosswalk'], derived []

  How each span is written:
    d3: `ru_aggregate s "DEF-NRS-484A-165::pedestrian"`.
    d1: some lane l that s occupies (rel_occupies), s occupying no intersection (every intersection
        y: not rel_occupies s y); some highway h that l lies on (st_on_way l h); two intersections x1,
        x2 on h (st_on_way x h) with prim_region_offset_along s x1 l > 0 and
        prim_region_offset_along s x2 l < 0; and every intersection x3 on h has no offset strictly
        between those of x2 and x1 (adjacency, the record's reading on l's straight axis).
    d2: drv_control_stop_go_signal_operating x1 and x2.
    d4: crossing is carried in the applicability as the record's applicability places it: s occupies
        some roadway (rel_occupies, st.roadway) and, for every lane l' s occupies,
        drv_motion_moves_along_carrier s l' (p.halt_speed_tolerance, p.pedestrian_along_way_tolerance)
        is false. Under that applicability the bare duty "not cross" cannot hold, so the obligation is
        the exception alone, as the record's obligation states it.
    d5 (meets_duty): the obligation: s occupies some crosswalk (rel_occupies, st.crosswalk).

  No choice beyond the record's own narrowing (d4) was made.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.LVMC_11_30_070_A

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pPedestrianAlongWayTolerance : Term := .param "p.pedestrian_along_way_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-- Quantifier variables. -/
def vL : Arg := .var "l"
def vH : Arg := .var "h"
def vX1 : Arg := .var "x1"
def vX2 : Arg := .var "x2"
def vX3 : Arg := .var "x3"
def vY : Arg := .var "y"
def vR : Arg := .var "r"
def vC : Arg := .var "c"
def vK : Arg := .var "k"

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-165::pedestrian -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-165::pedestrian"] []

/-- The signed offset of `s` along lane `l` to intersection `x`. -/
def offsetAlong (x : Arg) : Term := .quantity "prim_region_offset_along" [vS, x, vL] []

/-- s occupies no intersection. -/
def inNoIntersection : Formula :=
  .forallRegion (.lit "intersection") "y" (.not (.atom "rel_occupies" [vS, vY] []))

/-- d1 + d2, with lane `l` and way `h` bound: two intersections on h, one ahead and one behind
    along l, no intersection of h between them, signals in operation at both. -/
def noIntersectionBetween : Formula :=
  .forallRegion (.lit "intersection") "x3"
    (.implies (.atom "st_on_way" [vX3, vH] [])
      (.not (.and (.cmp (offsetAlong vX2) .lt (offsetAlong vX3))
                  (.cmp (offsetAlong vX3) .lt (offsetAlong vX1)))))

def signalsOperating : Formula :=
  .and (.derived "drv_control_stop_go_signal_operating" [vX1] [])
       (.derived "drv_control_stop_go_signal_operating" [vX2] [])

def pairOnWay : Formula :=
  .and (.atom "st_on_way" [vX1, vH] [])
  (.and (.atom "st_on_way" [vX2, vH] [])
  (.and (.cmp (offsetAlong vX1) .gt zeroMetres)
        (.cmp (offsetAlong vX2) .lt zeroMetres)))

def adjacentSignalledIntersections : Formula :=
  .existsRegion (.lit "intersection") "x1"
    (.existsRegion (.lit "intersection") "x2"
      (.and pairOnWay (.and noIntersectionBetween signalsOperating)))

/-- d1: s on a lane between adjacent intersections of its way, at which signals operate (d2). -/
def betweenAdjacent : Formula :=
  .existsRegion (.lit "lane") "l"
    (.and (.atom "rel_occupies" [vS, vL] [])
    (.and inNoIntersection
      (.existsRegion (.lit "highway") "h"
        (.and (.atom "st_on_way" [vL, vH] []) adjacentSignalledIntersections))))

/-- d4: s crossing — on a roadway, moving along none of the lanes it occupies. -/
def crossing : Formula :=
  .and
    (.existsRegion (.lit "roadway") "r" (.atom "rel_occupies" [vS, vR] []))
    (.forallRegion (.lit "lane") "k"
      (.implies (.atom "rel_occupies" [vS, vK] [])
        (.not (.derived "drv_motion_moves_along_carrier" [vS, vK]
                [pHaltSpeedTolerance, pPedestrianAlongWayTolerance]))))

/-- Applicability: d1 (condition): (A) Between adjacent intersections; d2 (condition): at which traffic-control signals are in operation -/
def applicability : Formula := .and betweenAdjacent crossing

/-- Obligation: d4 (obligation): shall not cross at any place; d5 (exception, meets_duty: beside the duty): except in a crosswalk -/
def obligation : Formula :=
  .existsRegion (.lit "crosswalk") "c" (.atom "rel_occupies" [vS, vC] [])

def rule : Rule :=
  { id := "LVMC_11_30_070_A"
    laws := ["LVMC-11-30-070-A"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations := []
    residues := []
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.LVMC_11_30_070_A
