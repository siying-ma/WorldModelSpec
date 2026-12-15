/-
  LVMC_11_60_030_A4 — LVMC-11-60-030-A4

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    c1 (subject): (A) The operator of a bus
    c2 (subject): other than a tour bus
    c3 (trigger): shall: (4) Enter
    c4 (condition): a bus stop, bus stand, passenger loading zone
    c5 (condition): or origin or destination point
    c6 (condition): on a public
    c7 (condition): street
    c8 (boilerplate): in such a manner that
    c9 (subject): the bus
    c10 (trigger): when stopped
    c11 (trigger): to load or unload passengers or baggage
    c12 (obligation): shall be in a position with the right-hand front wheel of such vehicle not farther than eighteen inches from the curb and the bus approximately parallel to the curb
    c13 (standard): so as not to unduly impede the movement of other vehicular traffic

  Elements (span → atoms, derived):
    c1: atoms ['ru.aggregate=DEF-NRS-484A-030::bus'], derived []
    c2: atoms ['ru.aggregate=DEF-LVMC-11-02-150::tour_bus'], derived []
    c3: atoms ['rel.occupies'], derived []
    c4: atoms ['st.curb_zone'], derived []
    c6: atoms ['rel.occupies', 'st.highway', 'st.travel_region'], derived []
    c9: atoms ['ru.aggregate=DEF-NRS-484A-030::bus'], derived []
    c10: atoms [], derived ['drv.motion.at_rest']
    c11: atoms ['sig.door_open'], derived []
    c12: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle', 'prim.region_lateral_offset', 'kin.extent', 'kin.heading', 'st.road_edge', 'st.region_geometry', 'st.on_way', 'st.lane', 'st.lane_direction', 'rel.occupies'], derived []

  Literals the text states (each written through its Units constructor):
    c12: 18 in — eighteen inches

  How each span is written:
    c1/c9: the binder class, ru_aggregate s "DEF-NRS-484A-030::bus".
    c2: ¬ ru_aggregate s "DEF-LVMC-11-02-150::tour_bus", in the applicability.
    c12 "such vehicle": ru_aggregate s "DEF-NRS-484A-320::vehicle", in the applicability, as the
      record's applicability places it.
    c6/c7: some highway region h with rel_occupies s h; asm.within_city_limits.
    c10: drv_motion_at_rest s (p.halt_speed_tolerance).
    c11: sig_door_open s (any door, no side).
    c3/c4: some curb_zone z with rel_occupies s z and kind bus_stop, bus_stand or passenger_loading;
    c5: or some travel_region r with rel_occupies s r and fact.route_terminus_at_region [s, r].
    c12/c13 obligation: some highway h s occupies and some road_edge e with st_on_way e h,
      prim_region_lateral_offset s e < 0 (on the right) and |offset| − width/2 ≤ 18 in, written
      without a factor literal as 2·(−offset) − width ≤ 18 in + 18 in (kin_extent "width" is the
      full width); and for every lane l s occupies, |heading · direction(l)| ≥
      p.curb_parallel_heading_tolerance (both read normalised by Core).
    No choice beyond the record's own narrowings was made.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.LVMC_11_60_030_A4

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pCurbParallelHeadingTolerance : Term := .param "p.curb_parallel_heading_tolerance"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-- c12: the literal eighteen inches, through its Units constructor. -/
def eighteenInches : Term := .lit (Units.inches 18) .metre

def vZ : Arg := .var "z"
def vR : Arg := .var "r"
def vH : Arg := .var "h"
def vE : Arg := .var "e"
def vL : Arg := .var "l"

/-- Class of `s` (c1, c9): ru.aggregate=DEF-NRS-484A-030::bus -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-030::bus"] []

/-- c2: other than a tour bus. -/
def notTourBus : Formula := .not (.atom "ru_aggregate" [vS, .lit "DEF-LVMC-11-02-150::tour_bus"] [])

/-- c12 "such vehicle": s is a vehicle. -/
def isVehicle : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- c6/c7: on a public street — s's footprint overlaps a highway region; the city limits declared. -/
def onPublicStreet : Formula :=
  .and (.existsRegion (.lit "highway") "h" (.atom "rel_occupies" [vS, vH] []))
       (.asm "asm.within_city_limits")

/-- c10: when stopped. -/
def stopped : Formula := .derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]

/-- c11: to load or unload passengers or baggage — a door of s open. -/
def doorOpen : Formula := .atom "sig_door_open" [vS] []

/-- c3/c4: s has entered (its footprint overlaps) a curb zone of kind bus stop, bus stand or
    passenger loading zone. -/
def atCurbZone : Formula :=
  .existsRegion (.lit "curb_zone") "z"
    (.and (.atom "rel_occupies" [vS, vZ] [])
      (.or (.atom "st_curb_zone_kind" [vZ, .lit "bus_stop"] [])
        (.or (.atom "st_curb_zone_kind" [vZ, .lit "bus_stand"] [])
             (.atom "st_curb_zone_kind" [vZ, .lit "passenger_loading"] []))))

/-- c3/c5/c6: s occupies a travel region the source declares an origin or destination point of
    s's route. -/
def atTerminus : Formula :=
  .existsRegion (.lit "travel_region") "r"
    (.and (.atom "rel_occupies" [vS, vR] [])
          (.fact "fact.route_terminus_at_region" [vS, vR]))

/-- Applicability: c3 (trigger): shall: (4) Enter; c4 (condition): a bus stop, bus stand, passenger loading zone; c5 (condition): or origin or destination point; c6 (condition): on a public; c7 (condition): street; c10 (trigger): when stopped; c11 (trigger): to load or unload passengers or baggage -/
def applicability : Formula :=
  .and notTourBus
    (.and isVehicle
      (.and onPublicStreet
        (.and stopped
          (.and doorOpen (.or atCurbZone atTerminus)))))

/-- The signed lateral offset (m, left positive) of the road edge `e` from s. -/
def offsetE : Term := .quantity "prim_region_lateral_offset" [vS, vE] []

/-- s's full width. -/
def widthS : Term := .measure "kin_extent" [vS, .lit "width"]

/-- c12: some curb (road edge on a highway s occupies) lies on s's right, its clearance from the
    right side of s's body (|offset| − width/2) at most eighteen inches. -/
def nearCurb : Formula :=
  .existsRegion (.lit "highway") "h"
    (.and (.atom "rel_occupies" [vS, vH] [])
      (.existsRegion (.lit "road_edge") "e"
        (.and (.atom "st_on_way" [vE, vH] [])
          (.and (.cmp offsetE .lt zeroMetres)
                (.cmp (.sub (.add (.neg offsetE) (.neg offsetE)) widthS)
                      .le (.add eighteenInches eighteenInches))))))

/-- The dot product of s's normalised heading with lane `l`'s normalised direction. -/
def headingDotLane : Term :=
  .add (.mul (.measure "kin_heading" [vS, .lit "x"]) (.measure "st_lane_direction" [vL, .lit "x"]))
       (.mul (.measure "kin_heading" [vS, .lit "y"]) (.measure "st_lane_direction" [vL, .lit "y"]))

/-- c12/c13: approximately parallel to the curb — for every lane s occupies, |heading · direction|
    is at least the tolerance. -/
def parallelToCurb : Formula :=
  .forallRegion (.lit "lane") "l"
    (.implies (.atom "rel_occupies" [vS, vL] [])
              (.cmp (.abs headingDotLane) .ge pCurbParallelHeadingTolerance))

/-- Obligation: c12 (obligation): shall be in a position with the right-hand front wheel of such vehicle not farther than eighteen inches from the curb and the bus approximately parallel to the curb; c13 (standard): so as not to unduly impede the movement of other vehicular traffic -/
def obligation : Formula := .and nearCurb parallelToCurb

def rule : Rule :=
  { id := "LVMC_11_60_030_A4"
    laws := ["LVMC-11-60-030-A4"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    purposes := [.standingOrParking]
    assumptions := ["asm.within_city_limits"]
    intentions := []
    facts := ["fact.route_terminus_at_region"]
    operationalizations :=
      [ { standard := "so as not to unduly impede the movement of other vehicular traffic"
          concepts := ["kin.extent", "kin.heading", "prim.region_lateral_offset", "st.lane_direction"]
          params := ["p.curb_parallel_heading_tolerance"]
          convention := "the ordinance itself fixes the position that does not unduly impede other traffic: right-hand side within the stated eighteen inches of the curb and parallel to the curb within the residual yaw a curbside stop leaves (p.curb_parallel_heading_tolerance); the standard is bounded by that position and adds no further measure"
          surrogate := false } ]
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.LVMC_11_60_030_A4
