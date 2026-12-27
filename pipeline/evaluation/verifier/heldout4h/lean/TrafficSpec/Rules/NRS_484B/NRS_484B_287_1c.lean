/-
  NRS_484B_287_1c — NRS-484B-287-1c

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    r1 (reference): 1. Except as provided in NRS 484B.290 [NRS-484B-290]
    r2 (condition): (c) Between adjacent intersections
    r3 (condition): at which official traffic-control devices are in operation
    r4 (subject): pedestrians
    r5 (obligation): shall not cross at any place
    r6 (exception): except in a marked crosswalk

  Elements (span → atoms, derived):
    r2: atoms ['rel.occupies', 'st.lane', 'st.on_way', 'st.highway', 'st.intersection', 'st.crosswalk', 'prim.region_offset_along'], derived []
    r3: atoms ['dev.traffic_signal', 'dev.governs', 'st.lane_enters', 'st.travel_region', 'st.intersection'], derived ['drv.control.stop_go_signal_operating', 'drv.road.yield_controlled_carrier']
    r4: atoms ['ru.aggregate=DEF-NRS-484A-165::pedestrian'], derived []
    r5: atoms ['rel.occupies', 'st.roadway', 'st.lane'], derived ['drv.motion.moves_along_carrier']
    r6: atoms ['rel.occupies', 'st.crosswalk'], derived []

  Compositions (span → node, as, map):
    r1: NRS_484B_290_o1 as exception map {'p': 's', 's': 'v'}

  No effect (span → node, reason; no formula reads it, its witnesses evaluate it beside this rule):
    r1: NRS_484B_290_o2 disjoint map {'p': 's'} — witnesses no_effect_1_target, no_effect_1_node
    r1: NRS_484B_290_o3 disjoint map {'p': 's'} — witnesses no_effect_2_target, no_effect_2_node

  How each span is written:
    r4: `ru_aggregate s "DEF-NRS-484A-165::pedestrian"` as s's class.
    r2: s overlaps some lane c (rel_occupies), overlaps no intersection, and every crosswalk it
        overlaps is marked (st_crosswalk_marked, the marked attribute of st.crosswalk): an unmarked
        crosswalk lies at an intersection, not between two. c lies on a highway h (st_on_way); two
        intersections x1, x2 lie on h, x1 ahead of s along c's designated direction
        (prim_region_offset_along > 0) and x2 behind it (< 0), and every intersection y on h has
        an offset not strictly between theirs (adjacency). The straight axis of c is assumed to
        keep the intersections' order along the way, as the record discloses.
    r3: `inOperation x` for x1 and for x2: stop_go_signal_operating(x), or some travel region r
        that st_lane_enters x is yield_controlled_carrier, or some traffic signal head d showing
        flashing_yellow governs x or such an entering travel region (dev_governs).
    r1: `.not (.existsUser "v" (.ruleApplies "NRS_484B_290_o1" [p ↦ s, s ↦ v]))` in the
        applicability (an exception composition); v is the vehicle binder the node has no variable
        for.
    r5: where s overlaps some roadway, s moves along some lane it overlaps
        (moves_along_carrier with p.halt_speed_tolerance and p.pedestrian_along_way_tolerance).
    r6 (meets_duty): `.or <duty> (s overlaps a crosswalk whose marked attribute is true)`.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_287_1c

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pPedestrianAlongWayTolerance : Term := .param "p.pedestrian_along_way_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-- s's footprint overlaps region `r`. -/
def occ (r : String) : Formula := .atom "rel_occupies" [vS, .var r] []

/-- Region `r` lies on way `h`. -/
def onWay (r h : String) : Formula := .atom "st_on_way" [.var r, .var h] []

/-- The crosswalk `w`'s marked attribute. -/
def marked (w : String) : Formula := .atom "st_crosswalk_marked" [.var w] []

/-- The signed offset of intersection `y` from s along carrier `c`'s designated direction. -/
def offsetAlong (y c : String) : Term :=
  .quantity "prim_region_offset_along" [vS, .var y, .var c] []

/-- r3: official traffic-control devices are in operation at intersection `x`; `tag` keeps the
    quantifier variables apart between the two intersections. -/
def inOperation (x tag : String) : Formula :=
  let ra := "ra_" ++ tag
  let rb := "rb_" ++ tag
  let d := "d_" ++ tag
  .or (.derived "drv_control_stop_go_signal_operating" [.var x] [])
    (.or
      (.existsRegion (.lit "travel_region") ra
        (.and (.atom "st_lane_enters" [.var ra, .var x] [])
              (.derived "drv_road_yield_controlled_carrier" [.var ra] [])))
      (.existsDevice (.lit "traffic_signal") d
        (.and (.atom "dev_traffic_signal_shows" [.var d, .lit "flashing_yellow"] [])
              (.or (.atom "dev_governs" [.var d, .var x] [])
                   (.existsRegion (.lit "travel_region") rb
                     (.and (.atom "st_lane_enters" [.var rb, .var x] [])
                           (.atom "dev_governs" [.var d, .var rb] [])))))))

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-165::pedestrian -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-165::pedestrian"] []

/-- r2: s overlaps no intersection and no unmarked crosswalk. -/
def offJunctions : Formula :=
  .and (.forallRegion (.lit "intersection") "i" (.not (occ "i")))
       (.forallRegion (.lit "crosswalk") "u" (.implies (occ "u") (marked "u")))

/-- r2 + r3: s overlaps a lane c on a highway h, between adjacent intersections x1 (ahead) and
    x2 (behind) of h, at each of which devices are in operation. -/
def betweenOperatedIntersections : Formula :=
  .existsRegion (.lit "lane") "c"
    (.and (occ "c")
      (.existsRegion (.lit "highway") "h"
        (.and (onWay "c" "h")
          (.existsRegion (.lit "intersection") "x1"
            (.and (onWay "x1" "h")
              (.and (.cmp (offsetAlong "x1" "c") .gt zeroMetres)
                (.and (inOperation "x1" "x1")
                  (.existsRegion (.lit "intersection") "x2"
                    (.and (onWay "x2" "h")
                      (.and (.cmp (offsetAlong "x2" "c") .lt zeroMetres)
                        (.and (inOperation "x2" "x2")
                          (.forallRegion (.lit "intersection") "y"
                            (.implies (onWay "y" "h")
                              (.not (.and (.cmp (offsetAlong "y" "c") .gt (offsetAlong "x2" "c"))
                                          (.cmp (offsetAlong "y" "c") .lt (offsetAlong "x1" "c")))))))))))))))))

/-- r1: NRS 484B.290 (o1) applies to no vehicle with s as its protected person. -/
def notBlindPedestrianException : Formula :=
  .not (.existsUser "v" (.ruleApplies "NRS_484B_290_o1" [("p", "s"), ("s", "v")]))

/-- Applicability: r2 (condition): (c) Between adjacent intersections; r3 (condition): at which official traffic-control devices are in operation -/
def applicability : Formula :=
  .and offJunctions (.and betweenOperatedIntersections notBlindPedestrianException)

/-- r5: s does not cross: on a roadway, it moves along some lane it overlaps. -/
def doesNotCross : Formula :=
  .implies (.existsRegion (.lit "roadway") "rw" (occ "rw"))
    (.existsRegion (.lit "lane") "l"
      (.and (occ "l")
        (.derived "drv_motion_moves_along_carrier" [vS, .var "l"]
          [pHaltSpeedTolerance, pPedestrianAlongWayTolerance])))

/-- r6: s is in a marked crosswalk. -/
def inMarkedCrosswalk : Formula :=
  .existsRegion (.lit "crosswalk") "w" (.and (occ "w") (marked "w"))

/-- Obligation: r5 (obligation): shall not cross at any place; r6 (exception, meets_duty: beside the duty): except in a marked crosswalk -/
def obligation : Formula := .or doesNotCross inMarkedCrosswalk

def rule : Rule :=
  { id := "NRS_484B_287_1c"
    laws := ["NRS-484B-287-1c"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations := []
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_287_1c
