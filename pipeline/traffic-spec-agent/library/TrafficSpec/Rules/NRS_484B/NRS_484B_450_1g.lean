/-
  NRS_484B_450_1g — NRS-484B-450-1g

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    g1 (subject): 1. A person
    g2 (obligation): shall not stop, stand or park
    g3 (subject): a vehicle
    g4 (exception): except when necessary to avoid conflict with other traffic
    g5 (exception): or in compliance with law
    g6 (exception): or the directions of a police officer
    g7 (exception): or official traffic-control device
    g8 (boilerplate): in any of the following places:
    g9 (trigger): (g) Within 30 feet upon the approach to
    g10 (trigger): any official traffic-control signal
    g11 (trigger): located at the side of a highway;

  Elements (span → atoms, derived):
    g1: atoms ['ru.subject'], derived []
    g2: atoms [], derived ['drv.motion.at_rest', 'drv.motion.standing']
    g3: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    g4: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic', 'rel.surface_gap'], derived ['drv.interaction.in_path_ahead', 'prim.closest_approach_within', 'prim.closest_approach_distance']
    g6: atoms ['dev.human_direction', 'dev.governs', 'rel.occupies', 'st.travel_region'], derived []
    g7: atoms ['dev.governs', 'dev.stop_sign', 'dev.traffic_signal', 'dev.railway_signal_or_gate', 'rel.occupies', 'st.intersection', 'st.travel_region'], derived ['drv.position.halted_short_of_entrance_mark']
    g9: atoms ['dev.governs', 'dev.position', 'kin.extent', 'kin.position', 'rel.occupies', 'st.intersection', 'st.lane_direction', 'st.lane_enters', 'st.travel_region'], derived []
    g10: atoms ['dev.traffic_signal'], derived []
    g11: atoms ['dev.mounting', 'st.highway', 'st.on_way'], derived []

  Literals the text states (each written through its Units constructor):
    g9: 30 ft — 30 feet

  How each span is written:
    g1  ru_subject(s): s is the road user whose conduct is judged (the person read through the
        vehicle's own halt), conjoined to the applicability.
    g3  class: ru_aggregate(s, DEF-NRS-484A-320::vehicle).
    g9–g11 applicability: some travel region c s's footprint overlaps (rel_occupies) lies on a
        highway (st_on_way to a `highway` region); some traffic signal head h (g10) mounted
        roadside (g11) governs c, or governs an intersection x that c enters (st_lane_enters);
        the along-c distance a = (dev_position h − kin_position s) · st_lane_direction c is
        positive ("upon the approach": the head ahead), and a − length(s)/2 ≤ 30 ft, written
        2a − length(s) ≤ 30 ft + 30 ft so that no figure but the text's literal enters.
    g2  duty: not (at_rest s ∨ standing s), p.halt_speed_tolerance; standing implies at rest, so
        the duty is "s is not at rest", as the record reads it.
    g4  meets_duty: some other road user o of DEF-NRS-484A-285::traffic either in s's path ahead
        (drv_interaction_in_path_ahead) with rel_surface_gap ≤ p.queue_standstill_gap, or
        approaching within p.conflict_horizon (prim_closest_approach_within) to a closest-approach
        distance < p.conflict_clearance.
    g5  meets_duty: requiredBy halt s.
    g6  meets_duty: a human_direction device with role police_officer and indication stop governs
        a travel region s overlaps.
    g7  meets_duty: s halted short of the entrance mark of a carrier c2 into an intersection x2
        (drv_position_halted_short_of_entrance_mark) with c2 governed by a stop sign or by a
        traffic signal head showing circular_red, flashing_red or red_arrow (any direction); or
        a railway signal or gate with lights flashing or gate lowering/down governs a travel
        region s overlaps.
  All exceptions are joined beside the duty with `.or`, as `exception_kinds` (meets_duty) records.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_450_1g

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pQueueStandstillGap : Term := .param "p.queue_standstill_gap"
def pStopPointTolerance : Term := .param "p.stop_point_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-- g9: the literal 30 feet. -/
def thirtyFeet : Term := .lit (Units.feet 30) .metre

def v (n : String) : Arg := .var n

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- g9: the along-direction distance of the head `h` ahead of `s`'s reference point, measured
    along the designated direction of the carrier `c`. -/
def along (h c : String) : Term :=
  .add
    (.mul (.sub (.measure "dev_position" [v h, .lit "x"]) (.measure "kin_position" [vS, .lit "x"]))
          (.measure "st_lane_direction" [v c, .lit "x"]))
    (.mul (.sub (.measure "dev_position" [v h, .lit "y"]) (.measure "kin_position" [vS, .lit "y"]))
          (.measure "st_lane_direction" [v c, .lit "y"]))

/-- s's full length (kin.extent). -/
def lengthS : Term := .measure "kin_extent" [vS, .lit "length"]

/-- g9 "upon the approach … within 30 feet": the head lies ahead of s along c's direction, and that
    distance less half s's length is at most 30 ft; written doubled (2·along − length ≤ 2·30 ft) so
    that no figure but the text's literal enters. -/
def withinApproach (h c : String) : Formula :=
  .and (.cmp (along h c) .gt zeroMetres)
       (.cmp (.sub (.add (along h c) (along h c)) lengthS) .le (.add thirtyFeet thirtyFeet))

/-- g9/g10: the head governs the carrier, or an intersection the carrier enters. -/
def headControlsApproach (h c : String) : Formula :=
  .or (.atom "dev_governs" [v h, v c] [])
      (.existsRegion (.lit "intersection") "x"
        (.and (.atom "st_lane_enters" [v c, v "x"] []) (.atom "dev_governs" [v h, v "x"] [])))

/-- Applicability: g9 (trigger): (g) Within 30 feet upon the approach to; g10 (trigger): any official traffic-control signal; g11 (trigger): located at the side of a highway; -/
def applicability : Formula :=
  .and (.atom "ru_subject" [vS] []) <|
  .existsRegion (.lit "travel_region") "c"
    (.and (.atom "rel_occupies" [vS, v "c"] [])
      (.and (.existsRegion (.lit "highway") "w" (.atom "st_on_way" [v "c", v "w"] []))
        (.existsDevice (.lit "traffic_signal") "h"
          (.and (.atom "dev_mounting" [v "h", .lit "roadside"] [])
            (.and (headControlsApproach "h" "c") (withinApproach "h" "c"))))))

/-- g2: s at rest (stopped), or standing / parked — every standing is a halt. -/
def halted : Formula :=
  .or (.derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance])
      (.derived "drv_motion_standing" [vS] [pHaltSpeedTolerance])

/-- g4: another road user of the traffic aggregate in s's path ahead at a gap within the queue
    standstill gap, or approaching s within the conflict horizon to below the conflict clearance. -/
def avoidConflict : Formula :=
  .existsUser "o"
    (.and (.not (.same (v "o") vS))
      (.and (.atom "ru_aggregate" [v "o", .lit "DEF-NRS-484A-285::traffic"] [])
        (.or
          (.and (.derived "drv_interaction_in_path_ahead" [vS, v "o"] [])
                (.cmp (.measure "rel_surface_gap" [vS, v "o"]) .le pQueueStandstillGap))
          (.and (.derived "prim_closest_approach_within" [vS, v "o"] [pConflictHorizon])
                (.cmp (.quantity "prim_closest_approach_distance" [vS, v "o"] [pConflictHorizon]) .lt
                      pConflictClearance)))))

/-- g5: some rule of the library requires s to halt here. -/
def complianceWithLaw : Formula := .requiredBy .halt "s"

/-- g6: a police officer's direction `stop` governs a travel region s's footprint overlaps. -/
def officerDirection : Formula :=
  .existsDevice (.lit "human_direction") "d"
    (.and (.atom "dev_human_direction_role" [v "d", .lit "police_officer"] [])
      (.and (.atom "dev_human_direction_indication" [v "d", .lit "stop"] [])
        (.existsRegion (.lit "travel_region") "r"
          (.and (.atom "dev_governs" [v "d", v "r"] []) (.atom "rel_occupies" [vS, v "r"] [])))))

/-- g7: a traffic signal head displaying a red indication. -/
def showsRed (d : String) : Formula :=
  .or (.atom "dev_traffic_signal_shows" [v d, .lit "circular_red"] [])
    (.or (.atom "dev_traffic_signal_shows" [v d, .lit "flashing_red"] [])
      (.or (.atom "dev_traffic_signal_shows" [v d, .lit "red_arrow(left)"] [])
        (.or (.atom "dev_traffic_signal_shows" [v d, .lit "red_arrow(right)"] [])
          (.or (.atom "dev_traffic_signal_shows" [v d, .lit "red_arrow(straight)"] [])
               (.atom "dev_traffic_signal_shows" [v d, .lit "red_arrow(u_turn)"] [])))))

/-- g7: s halted at the stopping place of its approach through c' into x', c' governed by a stop
    sign or a head showing red; or a railway signal or gate active governs a region s overlaps. -/
def deviceDirection : Formula :=
  .or
    (.existsRegion (.lit "travel_region") "c2"
      (.existsRegion (.lit "intersection") "x2"
        (.and (.derived "drv_position_halted_short_of_entrance_mark" [vS, v "c2", v "x2"]
                [pHaltSpeedTolerance, pStopPointTolerance])
          (.or (.existsDevice (.lit "stop_sign") "d2" (.atom "dev_governs" [v "d2", v "c2"] []))
               (.existsDevice (.lit "traffic_signal") "d3"
                 (.and (.atom "dev_governs" [v "d3", v "c2"] []) (showsRed "d3")))))))
    (.existsDevice (.lit "railway_signal_or_gate") "d4"
      (.and
        (.or (.atom "dev_railway_signal_or_gate_lights" [v "d4", .lit "flashing"] [])
          (.or (.atom "dev_railway_signal_or_gate_gate" [v "d4", .lit "lowering"] [])
               (.atom "dev_railway_signal_or_gate_gate" [v "d4", .lit "down"] [])))
        (.existsRegion (.lit "travel_region") "r2"
          (.and (.atom "dev_governs" [v "d4", v "r2"] []) (.atom "rel_occupies" [vS, v "r2"] [])))))

/-- Obligation: g2 (obligation): shall not stop, stand or park; g4 (exception, meets_duty: beside the duty): except when necessary to avoid conflict with other traffic; g5 (exception, meets_duty: beside the duty): or in compliance with law; g6 (exception, meets_duty: beside the duty): or the directions of a police officer; g7 (exception, meets_duty: beside the duty): or official traffic-control device -/
def obligation : Formula :=
  .or (.not halted)
    (.or avoidConflict
      (.or complianceWithLaw
        (.or officerDirection deviceDirection)))

def rule : Rule :=
  { id := "NRS_484B_450_1g"
    laws := ["NRS-484B-450-1g"]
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
    purposes := [.standingOrParking]
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_450_1g
