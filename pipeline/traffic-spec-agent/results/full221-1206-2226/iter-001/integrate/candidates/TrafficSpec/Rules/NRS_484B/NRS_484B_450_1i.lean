/-
  NRS_484B_450_1i — NRS-484B-450-1i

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
    p1 (condition): (i) Within 50 feet of the nearest rail of a railroad;

  Elements (span → atoms, derived):
    s1: atoms ['ru.subject'], derived []
    s2: atoms [], derived ['drv.motion.at_rest', 'drv.motion.standing']
    s3: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s4: atoms ['rel.surface_gap', 'prim.closest_approach_within', 'prim.closest_approach_distance', 'ru.aggregate=DEF-NRS-484A-285::traffic'], derived ['drv.interaction.in_path_ahead']
    s6: atoms ['dev.governs', 'dev.human_direction', 'rel.occupies', 'st.travel_region'], derived []
    s7: atoms ['dev.governs', 'dev.railway_signal_or_gate', 'dev.stop_sign', 'dev.traffic_signal', 'rel.occupies', 'st.intersection', 'st.travel_region'], derived ['drv.position.halted_short_of_entrance_mark']
    p1: atoms ['st.railway_track', 'st.region_geometry'], derived []

  How each is written:
    s1, s3: the binder s, class `ru_subject s` (the road user judged, read through its vehicle's
      conduct) and `ru_aggregate s DEF-NRS-484A-320::vehicle`.
    p1: some region r of kind railway_track whose kind attribute is railroad
      (`st_railway_track_kind r railroad`), with the ground distance from s's body outline to r's
      outline (`st_region_geometry_distance s r`) at most 50 ft (`Units.feet 50`).
    s2: s is not at rest and not standing (`drv_motion_at_rest`, `drv_motion_standing`, both with
      p.halt_speed_tolerance).
    s4 (meets_duty, beside the duty): some road user t, not s, of the traffic aggregate, either in
      s's path ahead (`drv_interaction_in_path_ahead s t`) with the surface gap s→t at most
      p.queue_standstill_gap, or approaching s within p.conflict_horizon
      (`prim_closest_approach_within s t`) to a closest-approach centre distance below
      p.conflict_clearance (`prim_closest_approach_distance s t`).
    s5 (meets_duty): `requiredBy halt s`.
    s6 (meets_duty): some human_direction device of role police_officer and indication stop that
      governs a travel region s occupies.
    s7 (meets_duty): (a) some travel region c s occupies, with some intersection x such that s is
      halted short of the entrance mark of c into x, and c governed by a stop sign or by a traffic
      signal showing circular_red, red_arrow (any direction) or flashing_red; or (b) some railway
      signal or gate with lights flashing or gate lowering or down governing a travel region s
      occupies.
    The four exceptions are joined by `or` beside the duty.

  Literals the text states (each written through its Units constructor):
    p1: 50 ft — 50 feet

  No choice beyond the record was made: no narrowing is declared.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_450_1i

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pQueueStandstillGap : Term := .param "p.queue_standstill_gap"
def pStopPointTolerance : Term := .param "p.stop_point_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-- p1's literal: 50 feet. -/
def railDistance : Term := .lit (Units.feet 50) .metre

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula :=
  .and (.atom "ru_subject" [vS] [])
    (.atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] [])

/-- Applicability: p1 (condition): (i) Within 50 feet of the nearest rail of a railroad; -/
def applicability : Formula :=
  .existsRegion (.lit "railway_track") "r"
    (.and (.atom "st_railway_track_kind" [.var "r", .lit "railroad"] [])
      (.cmp (.measure "st_region_geometry_distance" [vS, .var "r"]) .le railDistance))

/-- s2: shall not stop, stand or park. -/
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
  .existsDevice (.lit "human_direction") "d"
    (.and (.atom "dev_human_direction_role" [.var "d", .lit "police_officer"] [])
      (.and (.atom "dev_human_direction_indication" [.var "d", .lit "stop"] [])
        (.existsRegion (.lit "travel_region") "c"
          (.and (.atom "rel_occupies" [vS, .var "c"] [])
            (.atom "dev_governs" [.var "d", .var "c"] [])))))

/-- s7 (a): a stop sign or a red signal head governing the carrier c s halts on, at its stopping place. -/
def redSignal : Formula :=
  .or (.atom "dev_traffic_signal_shows" [.var "g", .lit "circular_red"] [])
    (.or (.atom "dev_traffic_signal_shows" [.var "g", .lit "red_arrow(left)"] [])
      (.or (.atom "dev_traffic_signal_shows" [.var "g", .lit "red_arrow(right)"] [])
        (.or (.atom "dev_traffic_signal_shows" [.var "g", .lit "red_arrow(straight)"] [])
          (.or (.atom "dev_traffic_signal_shows" [.var "g", .lit "red_arrow(u_turn)"] [])
            (.atom "dev_traffic_signal_shows" [.var "g", .lit "flashing_red"] [])))))

def deviceHaltAtMark : Formula :=
  .existsRegion (.lit "travel_region") "c"
    (.and (.atom "rel_occupies" [vS, .var "c"] [])
      (.and
        (.existsRegion (.lit "intersection") "x"
          (.derived "drv_position_halted_short_of_entrance_mark" [vS, .var "c", .var "x"]
            [pHaltSpeedTolerance, pStopPointTolerance]))
        (.or
          (.existsDevice (.lit "stop_sign") "g" (.atom "dev_governs" [.var "g", .var "c"] []))
          (.existsDevice (.lit "traffic_signal") "g"
            (.and (.atom "dev_governs" [.var "g", .var "c"] []) redSignal)))))

/-- s7 (b): a railway signal or gate active over a travel region s occupies. -/
def railwayActive : Formula :=
  .existsDevice (.lit "railway_signal_or_gate") "g"
    (.and
      (.or (.atom "dev_railway_signal_or_gate_lights" [.var "g", .lit "flashing"] [])
        (.or (.atom "dev_railway_signal_or_gate_gate" [.var "g", .lit "lowering"] [])
          (.atom "dev_railway_signal_or_gate_gate" [.var "g", .lit "down"] [])))
      (.existsRegion (.lit "travel_region") "c"
        (.and (.atom "rel_occupies" [vS, .var "c"] [])
          (.atom "dev_governs" [.var "g", .var "c"] []))))

/-- s7: official traffic-control device. -/
def deviceDirection : Formula := .or deviceHaltAtMark railwayActive

/-- Obligation: s2 (obligation): shall not stop, stand or park; s4 (exception, meets_duty: beside the duty): except when necessary to avoid conflict with other traffic; s5 (exception, meets_duty: beside the duty): or in compliance with law; s6 (exception, meets_duty: beside the duty): or the directions of a police officer; s7 (exception, meets_duty: beside the duty): or official traffic-control device -/
def obligation : Formula :=
  .or duty
    (.or avoidConflict
      (.or complianceWithLaw
        (.or policeDirection deviceDirection)))

def rule : Rule :=
  { id := "NRS_484B_450_1i"
    laws := ["NRS-484B-450-1i"]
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

end TrafficSpec.Rules.NRS_484B_450_1i
