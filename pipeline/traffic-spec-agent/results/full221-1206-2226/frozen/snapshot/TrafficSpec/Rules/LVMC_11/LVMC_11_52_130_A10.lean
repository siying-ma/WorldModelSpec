/-
  LVMC_11_52_130_A10 — LVMC-11-52-130-A10

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (subject): (A) No person
    s2 (obligation): shall stop, stand or park
    s3 (subject): a vehicle
    s4 (exception): except when necessary to avoid conflict with other traffic
    s5 (exception): in compliance with law
    s6 (exception): or the directions of a police officer or a traffic control device
    s7 (boilerplate): in any of the following places:
    s8 (condition): (10) On the street side of
    s9 (condition): any vehicle
    s10 (condition): which is stopped, standing or parked
    s11 (condition): at the edge or curb of a highway
    s12 (condition): (i.e., to "double park")

  Elements (span → atoms, derived):
    s1: atoms ['ru.subject'], derived []
    s2: atoms [], derived ['drv.motion.at_rest', 'drv.motion.standing']
    s3: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s4: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic', 'rel.surface_gap'], derived ['drv.interaction.in_path_ahead']
    s6: atoms ['dev.human_direction', 'dev.governs', 'rel.occupies', 'st.travel_region', 'dev.stop_sign', 'dev.traffic_signal', 'dev.railway_signal_or_gate', 'st.stop_line', 'st.crosswalk', 'st.entrance_of', 'st.lane_enters', 'st.intersection', 'st.railway_crossing', 'st.region_geometry'], derived []
    s8: atoms ['rel.longitudinal_overlap', 'rel.surface_gap', 'st.region_geometry'], derived []
    s9: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s10: atoms [], derived ['drv.motion.at_rest']
    s11: atoms ['st.road_edge', 'st.region_geometry', 'st.on_way', 'st.highway'], derived []

  How each span is written:
    s1, s3  the class of `s`: the judged road user (`ru_subject s`) and a member of the admitted
            aggregate DEF-NRS-484A-320::vehicle (`ru_aggregate`). The agency reading is the record's.
    s9–s11  `curbsideVehicle`: some road user b, not s, of the vehicle aggregate, at rest
            (drv.motion.at_rest b, p.halt_speed_tolerance), and some road-edge region e lying on a
            highway region h (st_on_way e h, st_highway h) with the ground distance from b's body to
            e (st_region_geometry_distance) at most p.curb_adjacency_reach.
    s8      inside the same quantifiers: s beside b (rel_longitudinal_overlap s b > 0), the gap
            between the bodies (rel_surface_gap s b, read without a component: the distance) at most
            p.double_parking_lateral_gap, and s farther from the same edge e than b (street side).
    s4      `conflictAhead`: some road user o, not s, of the traffic aggregate, in s's path ahead
            (drv.interaction.in_path_ahead s o) with rel_surface_gap s o at most
            p.queue_standstill_gap. lifts_duty: negated in the applicability.
    s5      `.requiredBy .halt "s"` (the record's rule_sets entry). lifts_duty: negated.
    s6      `directed`: (i) a human_direction device of role police_officer and indication stop
            governing a travel region s occupies; or (ii) a travel region c s occupies, governed by
            a stop sign, by a traffic signal head showing circular_red, red_arrow(any direction) or
            flashing_red, or by a railway signal or gate with lights flashing or gate lowering/down,
            with s's body within p.stop_point_tolerance of a stop line or crosswalk recorded as
            marking c's entrance (st_entrance_of) or of the intersection c enters (st_lane_enters);
            or (iii) such a railway device governing c, with s's body within
            p.stop_point_tolerance of a railway crossing. Every kind quantified is also stated by its
            kind atom. lifts_duty: negated.
    s2      the obligation: neither drv.motion.at_rest s nor drv.motion.standing s, both with
            p.halt_speed_tolerance, joined by `or` as the record reads 'stop, stand or park'.
    s12     residue (the record's).

  No choice the record left open was taken: no narrowing is declared.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.LVMC_11_52_130_A10

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- Quantifier variables. -/
def vB : Arg := .var "b"
def vE : Arg := .var "e"
def vH : Arg := .var "h"
def vO : Arg := .var "o"
def vC : Arg := .var "c"
def vD : Arg := .var "d"
def vL : Arg := .var "l"
def vW : Arg := .var "w"
def vI : Arg := .var "i"
def vX : Arg := .var "x"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pCurbAdjacencyReach : Term := .param "p.curb_adjacency_reach"
def pDoubleParkingLateralGap : Term := .param "p.double_parking_lateral_gap"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pQueueStandstillGap : Term := .param "p.queue_standstill_gap"
def pStopPointTolerance : Term := .param "p.stop_point_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

def vehicleAgg : Arg := .lit "DEF-NRS-484A-320::vehicle"
def trafficAgg : Arg := .lit "DEF-NRS-484A-285::traffic"

/-- Conjunction of a list. -/
def conj : List Formula → Formula
  | [] => .tt
  | [φ] => φ
  | φ :: rest => .and φ (conj rest)

/-- Disjunction of a list. -/
def disj : List Formula → Formula
  | [] => .ff
  | [φ] => φ
  | φ :: rest => .or φ (disj rest)

/-- st.region_geometry: ground distance from road user `x`'s body to region `r`. -/
def groundDist (x r : Arg) : Term := .measure "st_region_geometry_distance" [x, r]

/-- rel.surface_gap read without a component: the distance between the bodies. -/
def surfaceGap (a b : Arg) : Term := .measure "rel_surface_gap" [a, b]

/-- drv.motion.at_rest with the halt tolerance. -/
def atRest (x : Arg) : Formula := .derived "drv_motion_at_rest" [x] [pHaltSpeedTolerance]

/-- Class of `s`: ru.subject (s1) and ru.aggregate=DEF-NRS-484A-320::vehicle (s3). -/
def clsS : Formula :=
  .and (.atom "ru_subject" [vS] []) (.atom "ru_aggregate" [vS, vehicleAgg] [])

/-- s8–s11: s on the street side of a vehicle b halted at the edge or curb of a highway. -/
def curbsideVehicle : Formula :=
  .existsUser "b" (conj
    [ .not (.same vS vB)
    , .atom "ru_aggregate" [vB, vehicleAgg] []
    , atRest vB
    , .cmp (.measure "rel_longitudinal_overlap" [vS, vB]) .gt zeroMetres
    , .cmp (surfaceGap vS vB) .le pDoubleParkingLateralGap
    , .existsRegion (.lit "road_edge") "e" (conj
        [ .atom "st_road_edge" [vE] []
        , .existsRegion (.lit "highway") "h"
            (.and (.atom "st_highway" [vH] []) (.atom "st_on_way" [vE, vH] []))
        , .cmp (groundDist vB vE) .le pCurbAdjacencyReach
        , .cmp (groundDist vS vE) .gt (groundDist vB vE) ]) ])

/-- s4: a road user of traffic in s's path ahead within the standstill gap. -/
def conflictAhead : Formula :=
  .existsUser "o" (conj
    [ .not (.same vS vO)
    , .atom "ru_aggregate" [vO, trafficAgg] []
    , .derived "drv_interaction_in_path_ahead" [vS, vO] []
    , .cmp (surfaceGap vS vO) .le pQueueStandstillGap ])

/-- s6 (i): a police officer directing stop, governing a travel region s occupies. -/
def policeStop : Formula :=
  .existsDevice (.lit "human_direction") "d" (conj
    [ .atom "dev_human_direction" [vD] []
    , .atom "dev_human_direction_role" [vD, .lit "police_officer"] []
    , .atom "dev_human_direction_indication" [vD, .lit "stop"] []
    , .existsRegion (.lit "travel_region") "c" (conj
        [ .atom "st_travel_region" [vC] []
        , .atom "rel_occupies" [vS, vC] []
        , .atom "dev_governs" [vD, vC] [] ]) ])

/-- A railway signal or gate governing c with lights flashing or gate lowering or down. -/
def railHalt : Formula :=
  .existsDevice (.lit "railway_signal_or_gate") "d" (conj
    [ .atom "dev_railway_signal_or_gate" [vD] []
    , .atom "dev_governs" [vD, vC] []
    , disj
        [ .atom "dev_railway_signal_or_gate_lights" [vD, .lit "flashing"] []
        , .atom "dev_railway_signal_or_gate_gate" [vD, .lit "lowering"] []
        , .atom "dev_railway_signal_or_gate_gate" [vD, .lit "down"] [] ] ])

/-- A device directing a halt that governs c: a stop sign, a traffic signal head showing a red
    indication, or a railway signal or gate active. -/
def haltDevice : Formula :=
  disj
    [ .existsDevice (.lit "stop_sign") "d"
        (.and (.atom "dev_stop_sign" [vD] []) (.atom "dev_governs" [vD, vC] []))
    , .existsDevice (.lit "traffic_signal") "d" (conj
        [ .atom "dev_traffic_signal" [vD] []
        , .atom "dev_governs" [vD, vC] []
        , disj
            [ .atom "dev_traffic_signal_shows" [vD, .lit "circular_red"] []
            , .atom "dev_traffic_signal_shows" [vD, .lit "red_arrow(left)"] []
            , .atom "dev_traffic_signal_shows" [vD, .lit "red_arrow(right)"] []
            , .atom "dev_traffic_signal_shows" [vD, .lit "red_arrow(straight)"] []
            , .atom "dev_traffic_signal_shows" [vD, .lit "red_arrow(u_turn)"] []
            , .atom "dev_traffic_signal_shows" [vD, .lit "flashing_red"] [] ] ])
    , railHalt ]

/-- s's body within the stop-point tolerance of the mark of c's entrance: a stop line or crosswalk
    recorded as marking it, or the intersection c enters. -/
def atEntranceMark : Formula :=
  disj
    [ .existsRegion (.lit "stop_line") "l" (conj
        [ .atom "st_stop_line" [vL] []
        , .atom "st_entrance_of" [vL, vC] []
        , .cmp (groundDist vS vL) .le pStopPointTolerance ])
    , .existsRegion (.lit "crosswalk") "w" (conj
        [ .atom "st_crosswalk" [vW] []
        , .atom "st_entrance_of" [vW, vC] []
        , .cmp (groundDist vS vW) .le pStopPointTolerance ])
    , .existsRegion (.lit "intersection") "i" (conj
        [ .atom "st_intersection" [vI] []
        , .atom "st_lane_enters" [vC, vI] []
        , .cmp (groundDist vS vI) .le pStopPointTolerance ]) ]

/-- s's body within the stop-point tolerance of a railway crossing. -/
def atRailwayCrossing : Formula :=
  .existsRegion (.lit "railway_crossing") "x"
    (.and (.atom "st_railway_crossing" [vX] []) (.cmp (groundDist vS vX) .le pStopPointTolerance))

/-- s6 (ii)/(iii): a traffic control device directing the halt where s is. -/
def deviceStop : Formula :=
  .existsRegion (.lit "travel_region") "c" (conj
    [ .atom "st_travel_region" [vC] []
    , .atom "rel_occupies" [vS, vC] []
    , .or (.and haltDevice atEntranceMark) (.and railHalt atRailwayCrossing) ])

/-- s6: the directions of a police officer or a traffic control device. -/
def directed : Formula := .or policeStop deviceStop

/-- Applicability: s4 (exception, lifts_duty: negated): except when necessary to avoid conflict with other traffic; s5 (exception, lifts_duty: negated): in compliance with law; s6 (exception, lifts_duty: negated): or the directions of a police officer or a traffic control device; s8 (condition): (10) On the street side of; s9 (condition): any vehicle; s10 (condition): which is stopped, standing or parked; s11 (condition): at the edge or curb of a highway; s12 (condition): (i.e., to "double park") -/
def applicability : Formula :=
  .and curbsideVehicle
    (.not (disj [ conflictAhead, .requiredBy .halt "s", directed ]))

/-- Obligation: s2 (obligation): shall stop, stand or park -/
def obligation : Formula :=
  .not (.or (atRest vS) (.derived "drv_motion_standing" [vS] [pHaltSpeedTolerance]))

def rule : Rule :=
  { id := "LVMC_11_52_130_A10"
    laws := ["LVMC-11-52-130-A10"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    purposes := [.standingOrParking]
    assumptions := []
    intentions := []
    facts := []
    operationalizations := []
    residues := ["a gloss naming the conduct the paragraph describes: the duty is the same whether or not the word double park is used"]  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.LVMC_11_52_130_A10
