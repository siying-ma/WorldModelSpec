/-
  NRS_484B_440_1_o2 — NRS-484B-440-1

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    g1 (boilerplate): 1.
    g2 (condition): Upon any highway
    g3 (condition): outside of a business or residence district
    g4 (sibling): no person
    g5 (sibling): shall stop, park or leave standing
    g6 (sibling): any vehicle
    g7 (sibling): whether attended or unattended
    g8 (condition): upon the paved or main-traveled part of the highway
    g9 (sibling): when it is practicable to stop, park or so leave such vehicle off such part of the highway
    g10 (boilerplate): but in every event
    g11 (obligation): an unobstructed width of the highway opposite a standing vehicle shall be left
    g12 (standard): for the free passage of other vehicles
    g13 (sibling): and a clear view of such stopped vehicles shall be available from a distance of 200 feet in each direction upon such highway
    g14 (boilerplate): 2.
    g15 (exception): This section shall not apply to the driver of any vehicle which is disabled while on the paved or main-traveled portion of a highway in such manner and to such extent that it is impossible to avoid stopping and temporarily leaving such disabled vehicle in such position

  Elements (span → atoms, derived):
    g2: atoms ['rel.occupies', 'st.highway'], derived []
    g8: atoms ['rel.occupies', 'st.on_way', 'st.roadway'], derived []
    g11: atoms ['dev.governs', 'dev.human_direction', 'dev.railway_signal_or_gate', 'dev.stop_sign', 'dev.traffic_signal', 'kin.extent', 'prim.closest_approach_distance', 'prim.closest_approach_within', 'prim.region_lateral_offset', 'rel.bearing', 'rel.longitudinal_overlap', 'rel.occupies', 'rel.surface_gap', 'ru.aggregate=DEF-NRS-484A-285::traffic', 'ru.aggregate=DEF-NRS-484A-320::vehicle', 'st.crosswalk', 'st.entrance_of', 'st.intersection', 'st.lane_enters', 'st.obstruction', 'st.region_geometry', 'st.road_edge', 'st.stop_line', 'st.travel_region'], derived ['drv.motion.standing', 'drv.interaction.in_path_ahead']
    g15: atoms ['rel.occupies', 'ru.aggregate=DEF-NRS-484A-320::vehicle', 'ru.disabled', 'st.highway', 'st.on_way', 'st.roadway'], derived []

  How each is written.
    Class of s: ru_aggregate s DEF-NRS-484A-320::vehicle.
    g2/g8: s occupies (rel_occupies) a region of kind roadway that lies (st_on_way) on a region of
      kind highway.
    g3: the declared assumption asm.in_business_or_residence_district is false.
    g11 "a standing vehicle": drv_motion_standing s (p.halt_speed_tolerance), and not a halt the
      definition of stopping excepts (the record's applicability):
        - a road user of the traffic aggregate in s's path ahead (drv_interaction_in_path_ahead)
          with the gap between the bodies (rel_surface_gap) at most p.queue_standstill_gap;
        - a road user of the traffic aggregate whose centre approaches s's within
          p.conflict_horizon (prim_closest_approach_within) to a centre distance below
          p.conflict_clearance (prim_closest_approach_distance);
        - a human_direction device of role police_officer indicating stop that governs a travel
          region s occupies;
        - a travel region s occupies that enters (st_lane_enters) an intersection, governed by a
          stop sign, a traffic signal showing circular red, a red arrow (any direction) or flashing
          red, or a railway signal or gate with lights flashing or gate lowering or down, with s's
          body within p.stop_point_tolerance (st_region_geometry_distance) of a stop line or a
          crosswalk marking that carrier's entrance (st_entrance_of) or of the intersection.
    g15 (lifts_duty): ru_disabled s, negated in the applicability (the roadway/highway part of its
      words is the g2/g8 selection the applicability already requires).
    g11/g12 obligation: no violation, a violation being a road edge e that is s's open-side edge
      and a clear width on its side below p.free_passage_width:
        - side of a region: the sign of prim_region_lateral_offset (left positive);
        - e is the open-side edge: e is the nearest road edge on its side, and some road edge on
          the other side is no farther from s than e;
        - the clear width to e is |offset| less half s's width (kin_extent); every comparison with
          half a width is written doubled (twice the offset, the full width, twice the bound), so no
          number enters the rule;
        - an obstruction b on e's side: its clear width is |offset(s,b)| less half s's width, and it
          is abreast of s where the ground distance from s's body to b (st_region_geometry_distance)
          is no more than that clear width (the nearest separation lies across s's heading);
        - another standing vehicle (ru_aggregate vehicle, drv_motion_standing) abreast of s
          (rel_longitudinal_overlap above zero) on e's side (rel_bearing lateral component) with the
          lateral gap between the bodies (rel_surface_gap lateral) below the bound.
    Narrowing (g11, reading): the open side is decided by the nearest road edge on each side of s;
      an obstruction is abreast where its ground distance from s's body is not more than its
      clear distance across s's heading.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_440_1_o2

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pFreePassageWidth : Term := .param "p.free_passage_width"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pQueueStandstillGap : Term := .param "p.queue_standstill_gap"
def pStopPointTolerance : Term := .param "p.stop_point_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

def aggVehicle : String := "DEF-NRS-484A-320::vehicle"
def aggTraffic : String := "DEF-NRS-484A-285::traffic"

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit aggVehicle] []

-- ---------------------------------------------------------------------------------------------
-- Applicability
-- ---------------------------------------------------------------------------------------------

/-- s is standing (drv.motion.standing). -/
def standingS : Formula := .derived "drv_motion_standing" [vS] [pHaltSpeedTolerance]

/-- g2/g8: s's footprint on a roadway lying on a highway. -/
def onRoadway : Formula :=
  .existsRegion (.lit "roadway") "rd"
    (.and (.atom "rel_occupies" [vS, .var "rd"] [])
      (.existsRegion (.lit "highway") "hw" (.atom "st_on_way" [.var "rd", .var "hw"] [])))

/-- A road user of the traffic aggregate in s's path ahead within the queue standstill gap. -/
def heldInQueue : Formula :=
  .existsUser "q"
    (.and (.atom "ru_aggregate" [.var "q", .lit aggTraffic] [])
      (.and (.derived "drv_interaction_in_path_ahead" [vS, .var "q"] [])
        (.cmp (.measure "rel_surface_gap" [vS, .var "q"]) .le pQueueStandstillGap)))

/-- A road user of the traffic aggregate approaching s within the horizon below the clearance. -/
def avoidingConflict : Formula :=
  .existsUser "k"
    (.and (.atom "ru_aggregate" [.var "k", .lit aggTraffic] [])
      (.and (.derived "prim_closest_approach_within" [vS, .var "k"] [pConflictHorizon])
        (.cmp (.quantity "prim_closest_approach_distance" [vS, .var "k"] [pConflictHorizon]) .lt
          pConflictClearance)))

/-- A police officer's stop direction governing a travel region s occupies. -/
def policeStop : Formula :=
  .existsDevice (.lit "human_direction") "dp"
    (.and (.atom "dev_human_direction_role" [.var "dp", .lit "police_officer"] [])
      (.and (.atom "dev_human_direction_indication" [.var "dp", .lit "stop"] [])
        (.existsRegion (.lit "travel_region") "rp"
          (.and (.atom "rel_occupies" [vS, .var "rp"] [])
            (.atom "dev_governs" [.var "dp", .var "rp"] [])))))

def shows (d : String) (i : String) : Formula := .atom "dev_traffic_signal_shows" [.var d, .lit i] []

/-- A device requiring a halt that governs carrier `c`. -/
def haltDevice (c : String) : Formula :=
  .or
    (.existsDevice (.lit "stop_sign") "ds" (.atom "dev_governs" [.var "ds", .var c] []))
    (.or
      (.existsDevice (.lit "traffic_signal") "dt"
        (.and (.atom "dev_governs" [.var "dt", .var c] [])
          (.or (shows "dt" "circular_red")
            (.or (shows "dt" "red_arrow(left)")
              (.or (shows "dt" "red_arrow(right)")
                (.or (shows "dt" "red_arrow(straight)")
                  (.or (shows "dt" "red_arrow(u_turn)") (shows "dt" "flashing_red"))))))))
      (.existsDevice (.lit "railway_signal_or_gate") "dr"
        (.and (.atom "dev_governs" [.var "dr", .var c] [])
          (.or (.atom "dev_railway_signal_or_gate_lights" [.var "dr", .lit "flashing"] [])
            (.or (.atom "dev_railway_signal_or_gate_gate" [.var "dr", .lit "lowering"] [])
              (.atom "dev_railway_signal_or_gate_gate" [.var "dr", .lit "down"] []))))))

def distS (r : String) : Term := .measure "st_region_geometry_distance" [vS, .var r]

/-- s's body within the stop-point tolerance of the stop line or crosswalk marking carrier `c`'s
    entrance, or of the intersection `i` it enters. -/
def atStopPoint (c i : String) : Formula :=
  .or
    (.existsRegion (.lit "stop_line") "sl"
      (.and (.atom "st_entrance_of" [.var "sl", .var c] [])
        (.cmp (distS "sl") .le pStopPointTolerance)))
    (.or
      (.existsRegion (.lit "crosswalk") "cw"
        (.and (.atom "st_entrance_of" [.var "cw", .var c] [])
          (.cmp (distS "cw") .le pStopPointTolerance)))
      (.cmp (distS i) .le pStopPointTolerance))

/-- A device's halt at an approach carrier s occupies. -/
def deviceHalt : Formula :=
  .existsRegion (.lit "travel_region") "c"
    (.and (.atom "rel_occupies" [vS, .var "c"] [])
      (.existsRegion (.lit "intersection") "i"
        (.and (.atom "st_lane_enters" [.var "c", .var "i"] [])
          (.and laneFirst
            (.and (haltDevice "c") (atStopPoint "c" "i"))))))
where
  /-- The lane-first guard of st.lane_enters: the carrier is a lane, or s occupies no lane that
      enters the intersection. -/
  laneFirst : Formula :=
    .or (.atom "st_lane" [.var "c"] [])
      (.not (.existsRegion (.lit "lane") "ln"
        (.and (.atom "rel_occupies" [vS, .var "ln"] [])
          (.atom "st_lane_enters" [.var "ln", .var "i"] []))))

/-- The halts the definition of stopping excepts. -/
def exceptedHalt : Formula :=
  .or heldInQueue (.or avoidingConflict (.or policeStop deviceHalt))

/-- Applicability: g2 (condition): Upon any highway; g3 (condition): outside of a business or residence district; g8 (condition): upon the paved or main-traveled part of the highway; g15 (exception, lifts_duty: negated): This section shall not apply to the driver of any vehicle which is disabled while on the paved or main-traveled portion of a highway in such manner and to such extent that it is impossible to avoid stopping and temporarily leaving such disabled vehicle in such position -/
def applicability : Formula :=
  .and standingS
    (.and onRoadway
      (.and (.not (.asm "asm.in_business_or_residence_district"))
        (.and (.not (.atom "ru_disabled" [vS] []))
          (.not exceptedHalt))))

-- ---------------------------------------------------------------------------------------------
-- Obligation
-- ---------------------------------------------------------------------------------------------

/-- Signed lateral offset of region `r` from s (left positive). -/
def off (r : String) : Term := .quantity "prim_region_lateral_offset" [vS, .var r] []
def absOff (r : String) : Term := .abs (off r)
def widthS : Term := .measure "kin_extent" [vS, .lit "width"]
/-- Twice the free passage width. -/
def twoFree : Term := .add pFreePassageWidth pFreePassageWidth
/-- Twice the clear width across s's heading from s's body to region `r`. -/
def clear2 (r : String) : Term := .sub (.add (absOff r) (absOff r)) widthS

/-- `e` lies on the left of s. -/
def leftOf (e : String) : Formula := .cmp (off e) .gt zeroMetres
/-- Quantity `t` (signed, left positive) lies on `e`'s side. -/
def onSideOf (e : String) (t : Term) : Formula := .cmp (.cond (leftOf e) t (.neg t)) .gt zeroMetres
/-- Quantity `t` (signed, left positive) lies on the side opposite `e`'s. -/
def opposite (e : String) (t : Term) : Formula := .cmp (.cond (leftOf e) (.neg t) t) .gt zeroMetres

/-- `e` is s's open-side road edge: the nearest road edge on its side, no nearer than a road
    edge on the other side. -/
def openEdge (e : String) : Formula :=
  .and
    (.forallRegion (.lit "road_edge") "e2"
      (.implies (onSideOf e (off "e2")) (.cmp (absOff "e2") .ge (absOff e))))
    (.existsRegion (.lit "road_edge") "e3"
      (.and (opposite e (off "e3")) (.cmp (absOff "e3") .le (absOff e))))

/-- The clear width on `e`'s side is below the free passage width. -/
def narrowSide (e : String) : Formula :=
  .or (.cmp (clear2 e) .lt twoFree)
    (.or
      (.existsRegion (.lit "obstruction") "b"
        (.and (onSideOf e (off "b"))
          (.and (.cmp (.add (distS "b") (distS "b")) .le (clear2 "b"))
            (.cmp (clear2 "b") .lt twoFree))))
      (.existsUser "o"
        (.and (.atom "ru_aggregate" [.var "o", .lit aggVehicle] [])
          (.and (.derived "drv_motion_standing" [.var "o"] [pHaltSpeedTolerance])
            (.and (.cmp (.measure "rel_longitudinal_overlap" [vS, .var "o"]) .gt zeroMetres)
              (.and (onSideOf e (.measure "rel_bearing" [vS, .var "o", .lit "y"]))
                (.cmp (.measure "rel_surface_gap" [vS, .var "o", .lit "lateral"]) .lt
                  pFreePassageWidth)))))))

/-- Obligation: g11 (obligation): an unobstructed width of the highway opposite a standing vehicle shall be left; g12 (standard): for the free passage of other vehicles -/
def obligation : Formula :=
  .not (.existsRegion (.lit "road_edge") "e" (.and (openEdge "e") (narrowSide "e")))

def rule : Rule :=
  { id := "NRS_484B_440_1_o2"
    laws := ["NRS-484B-440-1"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    purposes := [.standingOrParking]
    assumptions := ["asm.in_business_or_residence_district"]
    intentions := []
    facts := []
    operationalizations :=
      [ { standard := "for the free passage of other vehicles"
          concepts := ["kin.extent", "prim.region_lateral_offset", "rel.surface_gap", "st.obstruction", "st.road_edge"]
          params := ["p.free_passage_width"]
          convention := "Free passage width: the clear width beside a standing vehicle that a passing vehicle needs to pass it freely, a design passenger vehicle's width plus lateral clearances; a clear width on the open side below p.free_passage_width does not leave free passage."
          surrogate := false } ]
    residues := []  -- the node's, verbatim; not yours to change
    narrowings :=
      [ { span := "g11"
          why := "The open side is decided by the nearest road edge on each side of s (prim.region_lateral_offset sign and magnitude); an obstruction is abreast of s where the ground distance from s's body to it (st.region_geometry) is not more than its clear distance across s's heading."
          kind := "reading" } ]
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_440_1_o2
