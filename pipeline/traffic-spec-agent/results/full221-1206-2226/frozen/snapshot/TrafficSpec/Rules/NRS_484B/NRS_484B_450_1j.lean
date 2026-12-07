/-
  NRS_484B_450_1j — NRS-484B-450-1j

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (subject): 1. A person
    s2 (obligation): shall not stop, stand or park
    s3 (subject): a vehicle
    s4 (exception): except when necessary to avoid conflict with other traffic
    s5 (exception): or in compliance with law
    s6 (exception): or the directions of a police officer
    s7 (exception): or official traffic-control device
    s8 (boilerplate): in any of the following places:
    p1 (condition): (j) Within 20 feet of a driveway entrance to any fire station
    p2 (condition): and, on the side of a highway opposite the entrance to any fire station,
    p3 (condition): within 75 feet of that entrance;

  Elements (span → atoms, derived):
    s1: atoms ['ru.subject'], derived []
    s2: atoms [], derived ['drv.motion.at_rest', 'drv.motion.standing']
    s3: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s4: atoms ['rel.surface_gap', 'prim.closest_approach_within', 'prim.closest_approach_distance', 'ru.aggregate=DEF-NRS-484A-285::traffic'], derived ['drv.interaction.in_path_ahead']
    s6: atoms ['dev.governs', 'dev.human_direction', 'rel.occupies', 'st.travel_region'], derived []
    s7: atoms ['dev.governs', 'dev.railway_signal_or_gate', 'dev.stop_sign', 'dev.traffic_signal', 'rel.occupies', 'st.intersection', 'st.travel_region'], derived ['drv.position.halted_short_of_entrance_mark']
    p1: atoms ['st.fire_station_entrance', 'st.region_geometry'], derived []
    p2: atoms ['st.fire_station_entrance', 'st.highway', 'st.on_way', 'rel.occupies', 'prim.region_lateral_offset', 'st.road_edge'], derived []
    p3: atoms ['st.region_geometry'], derived []

  Literals the text states (each written through its Units constructor):
    p1: 20 ft — 20 feet
    p3: 75 ft — 75 feet

  How each span is written:
    s1, s3  the class of s: s is the judged road user (ru_subject) and a member of the aggregate
            DEF-NRS-484A-320::vehicle (ru_aggregate with the aggregate id).
    p1      some fire station entrance f (region quantifier over `fire_station_entrance`) whose
            ground distance from s's body (st_region_geometry_distance, the distance accessor of
            st.region_geometry) is at most 20 ft.
    p2, p3  some fire station entrance f and some highway h that s occupies (rel_occupies) and f
            lies on (st_on_way f h); f's signed lateral offset from s (prim_region_lateral_offset)
            is not zero; some road edge e lying on h has an offset of the opposite sign (written as
            the two sign cases, so no product of offsets is formed) and of a smaller magnitude than
            f's; and the distance from s's body to the same f is at most 75 ft. The applicability
            is p1 or (p2 and p3), one quantifier over f in each limb.
    s2      the duty: s neither at rest nor standing (drv_motion_at_rest, drv_motion_standing with
            p.halt_speed_tolerance).
    s4      meets_duty, beside the duty: some road user t of DEF-NRS-484A-285::traffic other than s
            either lies in s's path ahead (drv_interaction_in_path_ahead s t) with the surface gap
            (rel_surface_gap, read without a component: the distance) at most
            p.queue_standstill_gap, or approaches s within p.conflict_horizon
            (prim_closest_approach_within) to a closest-approach centre distance
            (prim_closest_approach_distance) below p.conflict_clearance.
    s5      meets_duty: requiredBy halt s (the node's rule_sets entry).
    s6      meets_duty: a human_direction device of role police_officer and indication stop that
            governs a travel region s occupies.
    s7      meets_duty: s at the stopping place of its approach through a travel region c into an
            intersection x (drv_position_halted_short_of_entrance_mark s c x with
            p.halt_speed_tolerance and p.stop_point_tolerance) while a stop sign, or a traffic
            signal showing circular_red, red_arrow (any direction) or flashing_red, governs c; or a
            railway signal or gate with lights flashing or gate lowering or down governing a travel
            region s occupies.
    Purpose: standing_or_parking (s2).

  No narrowing is chosen here: every span is written as the record maps it.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_450_1j

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pQueueStandstillGap : Term := .param "p.queue_standstill_gap"
def pStopPointTolerance : Term := .param "p.stop_point_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-- The text's literals: p1 "20 feet", p3 "75 feet". -/
def p1Distance : Term := .lit (Units.feet 20) .metre
def p3Distance : Term := .lit (Units.feet 75) .metre

/-- Ground distance from s's body outline to region `r` (st.region_geometry). -/
def distTo (r : String) : Term := .measure "st_region_geometry_distance" [vS, .var r]

/-- Signed lateral offset of region `r` from s, left positive (prim.region_lateral_offset). -/
def latOff (r : String) : Term := .quantity "prim_region_lateral_offset" [vS, .var r] []

def occupies (r : String) : Formula := .atom "rel_occupies" [vS, .var r] []

def governs (d r : String) : Formula := .atom "dev_governs" [.var d, .var r] []

/-- Class of `s`: ru.subject (s1) and ru.aggregate=DEF-NRS-484A-320::vehicle (s3). -/
def clsS : Formula :=
  .and (.atom "ru_subject" [vS] [])
       (.atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] [])

/-- p1: within 20 feet of a fire station driveway entrance. -/
def withinP1 : Formula :=
  .existsRegion (.lit "fire_station_entrance") "f" (.cmp (distTo "f") .le p1Distance)

/-- p2 + p3: on the side of a highway opposite the entrance, within 75 feet of that entrance. -/
def oppositeWithinP3 : Formula :=
  .existsRegion (.lit "fire_station_entrance") "f"
    (.existsRegion (.lit "highway") "h"
      (.and (occupies "h")
      (.and (.atom "st_on_way" [.var "f", .var "h"] [])
      (.and (.not (.cmp (latOff "f") .eq zeroMetres))
      (.and (.existsRegion (.lit "road_edge") "e"
              (.and (.atom "st_on_way" [.var "e", .var "h"] [])
              (.and (.or (.and (.cmp (latOff "f") .gt zeroMetres) (.cmp (latOff "e") .lt zeroMetres))
                         (.and (.cmp (latOff "f") .lt zeroMetres) (.cmp (latOff "e") .gt zeroMetres)))
                    (.cmp (.abs (latOff "e")) .lt (.abs (latOff "f"))))))
            (.cmp (distTo "f") .le p3Distance))))))

/-- Applicability: p1 (condition): (j) Within 20 feet of a driveway entrance to any fire station; p2 (condition): and, on the side of a highway opposite the entrance to any fire station,; p3 (condition): within 75 feet of that entrance; -/
def applicability : Formula := .or withinP1 oppositeWithinP3

/-- s2: neither stopped (at rest) nor standing (which covers parking). -/
def duty : Formula :=
  .and (.not (.derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]))
       (.not (.derived "drv_motion_standing" [vS] [pHaltSpeedTolerance]))

/-- s4: necessary to avoid conflict with other traffic. -/
def avoidConflict : Formula :=
  .existsUser "t"
    (.and (.atom "ru_aggregate" [.var "t", .lit "DEF-NRS-484A-285::traffic"] [])
    (.and (.not (.same (.var "t") vS))
      (.or (.and (.derived "drv_interaction_in_path_ahead" [vS, .var "t"] [])
                 (.cmp (.measure "rel_surface_gap" [vS, .var "t"]) .le pQueueStandstillGap))
           (.and (.derived "prim_closest_approach_within" [vS, .var "t"] [pConflictHorizon])
                 (.cmp (.quantity "prim_closest_approach_distance" [vS, .var "t"] [pConflictHorizon])
                   .lt pConflictClearance)))))

/-- s5: in compliance with law — some rule of the library requires s to halt here. -/
def complianceWithLaw : Formula := .requiredBy .halt "s"

/-- s6: the directions of a police officer to stop, governing a travel region s occupies. -/
def policeDirection : Formula :=
  .existsDevice (.lit "human_direction") "d"
    (.and (.atom "dev_human_direction_role" [.var "d", .lit "police_officer"] [])
    (.and (.atom "dev_human_direction_indication" [.var "d", .lit "stop"] [])
          (.existsRegion (.lit "travel_region") "r" (.and (governs "d" "r") (occupies "r")))))

/-- A traffic signal head `d` showing a halting indication. -/
def signalShowsHalt (d : String) : Formula :=
  .or (.atom "dev_traffic_signal_shows" [.var d, .lit "circular_red"] [])
  (.or (.atom "dev_traffic_signal_shows" [.var d, .lit "red_arrow(left)"] [])
  (.or (.atom "dev_traffic_signal_shows" [.var d, .lit "red_arrow(right)"] [])
  (.or (.atom "dev_traffic_signal_shows" [.var d, .lit "red_arrow(straight)"] [])
  (.or (.atom "dev_traffic_signal_shows" [.var d, .lit "red_arrow(u_turn)"] [])
       (.atom "dev_traffic_signal_shows" [.var d, .lit "flashing_red"] [])))))

/-- s7: an official traffic-control device directing the halt. -/
def deviceDirection : Formula :=
  .or
    (.existsRegion (.lit "travel_region") "c"
      (.existsRegion (.lit "intersection") "x"
        (.and (.derived "drv_position_halted_short_of_entrance_mark" [vS, .var "c", .var "x"]
                [pHaltSpeedTolerance, pStopPointTolerance])
              (.or (.existsDevice (.lit "stop_sign") "d" (governs "d" "c"))
                   (.existsDevice (.lit "traffic_signal") "d"
                     (.and (governs "d" "c") (signalShowsHalt "d")))))))
    (.existsDevice (.lit "railway_signal_or_gate") "d"
      (.and (.or (.atom "dev_railway_signal_or_gate_lights" [.var "d", .lit "flashing"] [])
            (.or (.atom "dev_railway_signal_or_gate_gate" [.var "d", .lit "lowering"] [])
                 (.atom "dev_railway_signal_or_gate_gate" [.var "d", .lit "down"] [])))
            (.existsRegion (.lit "travel_region") "r" (.and (governs "d" "r") (occupies "r")))))

/-- Obligation: s2 (obligation): shall not stop, stand or park; s4 (exception, meets_duty: beside the duty): except when necessary to avoid conflict with other traffic; s5 (exception, meets_duty: beside the duty): or in compliance with law; s6 (exception, meets_duty: beside the duty): or the directions of a police officer; s7 (exception, meets_duty: beside the duty): or official traffic-control device -/
def obligation : Formula :=
  .or duty (.or avoidConflict (.or complianceWithLaw (.or policeDirection deviceDirection)))

def rule : Rule :=
  { id := "NRS_484B_450_1j"
    laws := ["NRS-484B-450-1j"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    purposes := [.standingOrParking]
    assumptions := []
    intentions := []
    facts := []
    operationalizations := []
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_450_1j
