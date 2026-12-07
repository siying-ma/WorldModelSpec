/-
  NRS_484B_450_1m — NRS-484B-450-1m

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
    s9 (condition): (m) Upon any bridge or other elevated structure
    s10 (condition): or within a highway tunnel;

  Elements (span → atoms, derived):
    s1: atoms ['ru.subject'], derived []
    s2: atoms [], derived ['drv.motion.at_rest', 'drv.motion.standing']
    s3: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s4: atoms ['prim.closest_approach_distance', 'prim.closest_approach_within', 'rel.surface_gap', 'ru.aggregate=DEF-NRS-484A-285::traffic'], derived ['drv.interaction.in_path_ahead']
    s6: atoms ['dev.governs', 'dev.human_direction', 'rel.occupies', 'st.travel_region'], derived []
    s7: atoms ['dev.governs', 'dev.railway_signal_or_gate', 'dev.stop_sign', 'dev.traffic_signal', 'rel.occupies', 'st.intersection', 'st.travel_region'], derived ['drv.position.halted_short_of_entrance_mark']
    s9: atoms ['rel.occupies', 'st.elevated_structure'], derived []
    s10: atoms ['rel.occupies', 'st.elevated_structure'], derived []

  How each span is written:
    s1, s3 (class of s): s is the judged road user (ru_subject) and a member of the aggregate
      DEF-NRS-484A-320::vehicle (ru_aggregate).
    s9, s10 (applicability): some region of kind elevated_structure (bridge, viaduct or tunnel
      carrying the roadway) that s's footprint overlaps (rel_occupies). One quantifier carries both
      spans, as the record says.
    s2 (duty): s is neither at rest (drv_motion_at_rest) nor standing (drv_motion_standing), both
      with p.halt_speed_tolerance. Standing is a halt the stop covers, so the disjunction is the
      record's "stop, stand or park" and adds nothing beyond at rest.
    s4 (meets_duty): some road user o other than s, of DEF-NRS-484A-285::traffic, either approaches
      s within p.conflict_horizon (prim_closest_approach_within) to a closest-approach centre
      distance below p.conflict_clearance (prim_closest_approach_distance), or lies in s's path
      ahead (drv_interaction_in_path_ahead) with the surface gap (rel_surface_gap, the distance) at
      most p.queue_standstill_gap.
    s5 (meets_duty): requiredBy halt s (the record's rule_sets entry).
    s6 (meets_duty): a human_direction device of role police_officer, indication stop, governing a
      travel region s's footprint overlaps.
    s7 (meets_duty): for some travel region c and intersection x, s is halted at the stopping place
      of its approach through c into x (drv_position_halted_short_of_entrance_mark, with
      p.halt_speed_tolerance and p.stop_point_tolerance) and c is governed by a stop sign or by a
      traffic signal head showing circular_red, a red_arrow (any direction), flashing_red or
      circular_yellow; or a railway signal or gate governing a travel region s overlaps shows its
      lights flashing or its gate lowering or down.
    The four exceptions are joined beside the duty (.or), as exception_kinds records meets_duty.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_450_1m

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pQueueStandstillGap : Term := .param "p.queue_standstill_gap"
def pStopPointTolerance : Term := .param "p.stop_point_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-- Class of `s`: ru.subject (s1) and ru.aggregate=DEF-NRS-484A-320::vehicle (s3). -/
def clsS : Formula :=
  .and (.atom "ru_subject" [vS] [])
    (.atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] [])

/-- Applicability: s9 (condition): (m) Upon any bridge or other elevated structure; s10 (condition): or within a highway tunnel; -/
def applicability : Formula :=
  .existsRegion (.lit "elevated_structure") "e" (.atom "rel_occupies" [vS, .var "e"] [])

/-- s2: s stops, stands or parks (at rest, or standing). -/
def halted : Formula :=
  .or (.derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance])
    (.derived "drv_motion_standing" [vS] [pHaltSpeedTolerance])

/-- s4: necessary to avoid conflict with other traffic. -/
def conflict : Formula :=
  .existsUser "o"
    (.and (.not (.same (.var "o") vS))
      (.and (.atom "ru_aggregate" [.var "o", .lit "DEF-NRS-484A-285::traffic"] [])
        (.or
          (.and (.derived "prim_closest_approach_within" [vS, .var "o"] [pConflictHorizon])
            (.cmp (.quantity "prim_closest_approach_distance" [vS, .var "o"] [pConflictHorizon])
              .lt pConflictClearance))
          (.and (.derived "drv_interaction_in_path_ahead" [vS, .var "o"] [])
            (.cmp (.measure "rel_surface_gap" [vS, .var "o"]) .le pQueueStandstillGap)))))

/-- s5: in compliance with law. -/
def law : Formula := .requiredBy .halt "s"

/-- s6: the directions of a police officer. -/
def police : Formula :=
  .existsDevice (.lit "human_direction") "h"
    (.and (.atom "dev_human_direction_role" [.var "h", .lit "police_officer"] [])
      (.and (.atom "dev_human_direction_indication" [.var "h", .lit "stop"] [])
        (.existsRegion (.lit "travel_region") "r"
          (.and (.atom "dev_governs" [.var "h", .var "r"] [])
            (.atom "rel_occupies" [vS, .var "r"] [])))))

/-- s7: a traffic signal head showing a halting indication. -/
def signalHalts (d : String) : Formula :=
  .or (.atom "dev_traffic_signal_shows" [.var d, .lit "circular_red"] [])
    (.or (.atom "dev_traffic_signal_shows" [.var d, .lit "red_arrow(left)"] [])
      (.or (.atom "dev_traffic_signal_shows" [.var d, .lit "red_arrow(right)"] [])
        (.or (.atom "dev_traffic_signal_shows" [.var d, .lit "red_arrow(straight)"] [])
          (.or (.atom "dev_traffic_signal_shows" [.var d, .lit "red_arrow(u_turn)"] [])
            (.or (.atom "dev_traffic_signal_shows" [.var d, .lit "flashing_red"] [])
              (.atom "dev_traffic_signal_shows" [.var d, .lit "circular_yellow"] []))))))

/-- s7: official traffic-control device. -/
def device : Formula :=
  .or
    (.existsRegion (.lit "travel_region") "c"
      (.existsRegion (.lit "intersection") "x"
        (.and (.derived "drv_position_halted_short_of_entrance_mark" [vS, .var "c", .var "x"]
                [pHaltSpeedTolerance, pStopPointTolerance])
          (.or
            (.existsDevice (.lit "stop_sign") "d" (.atom "dev_governs" [.var "d", .var "c"] []))
            (.existsDevice (.lit "traffic_signal") "g"
              (.and (.atom "dev_governs" [.var "g", .var "c"] []) (signalHalts "g")))))))
    (.existsDevice (.lit "railway_signal_or_gate") "k"
      (.and
        (.or (.atom "dev_railway_signal_or_gate_lights" [.var "k", .lit "flashing"] [])
          (.or (.atom "dev_railway_signal_or_gate_gate" [.var "k", .lit "lowering"] [])
            (.atom "dev_railway_signal_or_gate_gate" [.var "k", .lit "down"] [])))
        (.existsRegion (.lit "travel_region") "q"
          (.and (.atom "dev_governs" [.var "k", .var "q"] [])
            (.atom "rel_occupies" [vS, .var "q"] [])))))

/-- Obligation: s2 (obligation): shall not stop, stand or park; s4 (exception, meets_duty: beside the duty): except when necessary to avoid conflict with other traffic; s5 (exception, meets_duty: beside the duty): or in compliance with law; s6 (exception, meets_duty: beside the duty): or the directions of a police officer; s7 (exception, meets_duty: beside the duty): or official traffic-control device -/
def obligation : Formula :=
  .or (.not halted) (.or conflict (.or law (.or police device)))

def rule : Rule :=
  { id := "NRS_484B_450_1m"
    laws := ["NRS-484B-450-1m"]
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

end TrafficSpec.Rules.NRS_484B_450_1m
