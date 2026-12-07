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
    d3: `ru_aggregate s "DEF-NRS-484A-165::pedestrian"`, the binder's class.
    d1: some lane l that s occupies (rel_occupies) while s occupies no intersection; some highway h
        that l lies on (st_on_way l h); intersections x1 and x2 on h (st_on_way x1 h, st_on_way x2 h)
        with prim_region_offset_along(s, x1, l) > 0 and prim_region_offset_along(s, x2, l) < 0; and no
        intersection x3 on h whose offset along l lies strictly between those of x2 and x1.
    d2: drv_control_stop_go_signal_operating at x1 and at x2, inside the same selection.
    d4: crossing, in the applicability as the record places it: s occupies some roadway, and for
        every lane l' s occupies, drv_motion_moves_along_carrier(s, l') with p.halt_speed_tolerance
        and p.pedestrian_along_way_tolerance is false. The duty "shall not cross" is therefore never
        met where the rule applies; the obligation is the record's: what meets it is d5.
    d5 (meets_duty): the obligation, s occupies some crosswalk (rel_occupies, st.crosswalk).
  No choice beyond the record's readings was made; no narrowing is declared.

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

/-- The signed offset of `s` to intersection `x` along lane `l`. -/
def offsetAlong (x l : String) : Term :=
  .quantity "prim_region_offset_along" [vS, .var x, .var l] []

def occ (r : String) : Formula := .atom "rel_occupies" [vS, .var r] []

def onWay (r h : String) : Formula := .atom "st_on_way" [.var r, .var h] []

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-165::pedestrian -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-165::pedestrian"] []

/-- d1 + d2: s on a lane of a way between two adjacent intersections of that way, ahead and behind
    along the lane, at each of which a stop-and-go signal is in operation; s in no intersection. -/
def betweenSignalledIntersections : Formula :=
  .and (.not (.existsRegion (.lit "intersection") "y" (occ "y")))
    (.existsRegion (.lit "lane") "l"
      (.and (occ "l")
        (.existsRegion (.lit "highway") "h"
          (.and (onWay "l" "h")
            (.existsRegion (.lit "intersection") "x1"
              (.and (onWay "x1" "h")
                (.and (.cmp (offsetAlong "x1" "l") .gt zeroMetres)
                  (.existsRegion (.lit "intersection") "x2"
                    (.and (onWay "x2" "h")
                      (.and (.cmp (offsetAlong "x2" "l") .lt zeroMetres)
                        (.and
                          (.not (.existsRegion (.lit "intersection") "x3"
                            (.and (onWay "x3" "h")
                              (.and (.cmp (offsetAlong "x3" "l") .gt (offsetAlong "x2" "l"))
                                    (.cmp (offsetAlong "x3" "l") .lt (offsetAlong "x1" "l"))))))
                          (.and (.derived "drv_control_stop_go_signal_operating" [.var "x1"] [])
                                (.derived "drv_control_stop_go_signal_operating" [.var "x2"] [])))))))))))))

/-- d4: s is crossing: it occupies a roadway and moves along no lane it occupies. -/
def crossing : Formula :=
  .and (.existsRegion (.lit "roadway") "r" (occ "r"))
    (.forallRegion (.lit "lane") "c"
      (.implies (occ "c")
        (.not (.derived "drv_motion_moves_along_carrier" [vS, .var "c"]
          [pHaltSpeedTolerance, pPedestrianAlongWayTolerance]))))

/-- Applicability: d1 (condition): (A) Between adjacent intersections; d2 (condition): at which traffic-control signals are in operation -/
def applicability : Formula := .and betweenSignalledIntersections crossing

/-- Obligation: d4 (obligation): shall not cross at any place; d5 (exception, meets_duty: beside the duty): except in a crosswalk -/
def obligation : Formula := .existsRegion (.lit "crosswalk") "w" (occ "w")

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
