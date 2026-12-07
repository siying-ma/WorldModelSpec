/-
  NRS_484B_450_1e — NRS-484B-450-1e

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
    p1 (condition): (e) On a crosswalk;

  Elements (span → atoms, derived):
    s1: atoms ['ru.subject'], derived []
    s2: atoms [], derived ['drv.motion.at_rest', 'drv.motion.standing']
    s3: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s4: atoms ['rel.surface_gap', 'prim.closest_approach_within', 'prim.closest_approach_distance', 'ru.aggregate=DEF-NRS-484A-285::traffic'], derived ['drv.interaction.in_path_ahead']
    s6: atoms ['dev.governs', 'dev.human_direction', 'rel.occupies', 'st.travel_region'], derived []
    s7: atoms ['dev.governs', 'dev.railway_signal_or_gate', 'dev.stop_sign', 'dev.traffic_signal', 'rel.occupies', 'st.intersection', 'st.travel_region'], derived ['drv.position.halted_short_of_entrance_mark']
    p1: atoms ['rel.occupies', 'st.crosswalk'], derived []

  How each span is written:
    s1, s3: the binder s is the judged road user (ru_subject, conjoined into the applicability) and
      its class is the vehicle aggregate (ru_aggregate s "DEF-NRS-484A-320::vehicle").
    p1: some region of kind crosswalk (marked or unmarked: no attribute is read) that s's footprint
      overlaps (rel_occupies).
    s2: the duty is that s is neither at rest nor standing (drv_motion_at_rest, drv_motion_standing,
      each with p.halt_speed_tolerance).
    s4, s5, s6, s7 (meets_duty): joined by `or` beside the duty.
      s4: some road user t other than s (`not (same t s)`) of the traffic aggregate either lies in
        s's path ahead (drv_interaction_in_path_ahead s t) with the surface gap between their
        bodies (rel_surface_gap, the distance read without a component) at most
        p.queue_standstill_gap, or approaches s within p.conflict_horizon
        (prim_closest_approach_within) to a closest-approach centre distance below
        p.conflict_clearance (prim_closest_approach_distance).
      s5: requiredBy halt s.
      s6: some human direction of role police_officer and indication stop governs a travel region
        s's footprint overlaps.
      s7: s is halted short of the entrance mark of a travel region c it overlaps into an
        intersection x (drv_position_halted_short_of_entrance_mark s c x) while a stop sign, or a
        traffic signal head showing circular_red, red_arrow (any of the four directions) or
        flashing_red, governs c; or a railway signal or gate whose lights are flashing or whose
        gate is lowering or down governs a travel region s's footprint overlaps.
    No choice beyond the record's was made: no narrowing is declared.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_450_1e

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pQueueStandstillGap : Term := .param "p.queue_standstill_gap"
def pStopPointTolerance : Term := .param "p.stop_point_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

def occ (r : String) : Formula := .atom "rel_occupies" [vS, .var r] []

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- Applicability: p1 (condition): (e) On a crosswalk; (s1: s is the judged road user) -/
def applicability : Formula :=
  .and (.atom "ru_subject" [vS] [])
    (.existsRegion (.lit "crosswalk") "w" (occ "w"))

/-- s2: s neither at rest nor standing. -/
def duty : Formula :=
  .and (.not (.derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]))
       (.not (.derived "drv_motion_standing" [vS] [pHaltSpeedTolerance]))

/-- s4: to avoid conflict with other traffic. -/
def avoidConflict : Formula :=
  .existsUser "t"
    (.and (.not (.same (.var "t") vS))
      (.and (.atom "ru_aggregate" [.var "t", .lit "DEF-NRS-484A-285::traffic"] [])
        (.or
          (.and (.derived "drv_interaction_in_path_ahead" [vS, .var "t"] [])
                (.cmp (.measure "rel_surface_gap" [vS, .var "t"]) .le pQueueStandstillGap))
          (.and (.derived "prim_closest_approach_within" [vS, .var "t"] [pConflictHorizon])
                (.cmp (.quantity "prim_closest_approach_distance" [vS, .var "t"] [pConflictHorizon])
                  .lt pConflictClearance)))))

/-- s5: in compliance with law. -/
def complianceWithLaw : Formula := .requiredBy .halt "s"

/-- s6: the directions of a police officer. -/
def policeDirection : Formula :=
  .existsDevice (.lit "human_direction") "h"
    (.and (.atom "dev_human_direction_role" [.var "h", .lit "police_officer"] [])
      (.and (.atom "dev_human_direction_indication" [.var "h", .lit "stop"] [])
        (.existsRegion (.lit "travel_region") "r"
          (.and (.atom "dev_governs" [.var "h", .var "r"] []) (occ "r")))))

def shows (d : String) (i : String) : Formula :=
  .atom "dev_traffic_signal_shows" [.var d, .lit i] []

/-- A stop sign, or a signal head showing a red indication, governs the carrier `c`. -/
def haltDeviceGoverns (c : String) : Formula :=
  .or
    (.existsDevice (.lit "stop_sign") "ds" (.atom "dev_governs" [.var "ds", .var c] []))
    (.existsDevice (.lit "traffic_signal") "dt"
      (.and (.atom "dev_governs" [.var "dt", .var c] [])
        (.or (shows "dt" "circular_red")
          (.or (shows "dt" "red_arrow(left)")
            (.or (shows "dt" "red_arrow(right)")
              (.or (shows "dt" "red_arrow(straight)")
                (.or (shows "dt" "red_arrow(u_turn)")
                  (shows "dt" "flashing_red"))))))))

/-- s7: an official traffic-control device. -/
def deviceCompliance : Formula :=
  .or
    (.existsRegion (.lit "travel_region") "c"
      (.and (occ "c")
        (.existsRegion (.lit "intersection") "x"
          (.and (.derived "drv_position_halted_short_of_entrance_mark" [vS, .var "c", .var "x"]
                  [pHaltSpeedTolerance, pStopPointTolerance])
                (haltDeviceGoverns "c")))))
    (.existsDevice (.lit "railway_signal_or_gate") "g"
      (.and
        (.or (.atom "dev_railway_signal_or_gate_lights" [.var "g", .lit "flashing"] [])
          (.or (.atom "dev_railway_signal_or_gate_gate" [.var "g", .lit "lowering"] [])
               (.atom "dev_railway_signal_or_gate_gate" [.var "g", .lit "down"] [])))
        (.existsRegion (.lit "travel_region") "q"
          (.and (.atom "dev_governs" [.var "g", .var "q"] []) (occ "q")))))

/-- Obligation: s2 (obligation): shall not stop, stand or park; s4 (exception, meets_duty: beside the duty): except when necessary to avoid conflict with other traffic; s5 (exception, meets_duty: beside the duty): or in compliance with law; s6 (exception, meets_duty: beside the duty): or the directions of a police officer; s7 (exception, meets_duty: beside the duty): or official traffic-control device -/
def obligation : Formula :=
  .or duty
    (.or avoidConflict
      (.or complianceWithLaw
        (.or policeDirection deviceCompliance)))

def rule : Rule :=
  { id := "NRS_484B_450_1e"
    laws := ["NRS-484B-450-1e"]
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

end TrafficSpec.Rules.NRS_484B_450_1e
