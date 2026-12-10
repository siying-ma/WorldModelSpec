/-
  NRS_484B_450_1a — NRS-484B-450-1a, NRS-484B-450-3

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
    s8 (boilerplate): in any of the following places
    s9 (exception): (a) Except as otherwise provided in subsection 3
    s10 (condition): on a sidewalk
    s11 (exception): 3. A person may park a bicycle, an electric bicycle or an electric scooter on a sidewalk provided that the bicycle, electric bicycle or electric scooter does not impede the normal and reasonable movement of pedestrians on the sidewalk

  Elements (span → atoms, derived):
    s1: atoms ['ru.subject'], derived []
    s2: atoms [], derived ['drv.motion.at_rest', 'drv.motion.standing']
    s3: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s4: atoms ['prim.closest_approach_within', 'prim.closest_approach_distance', 'rel.surface_gap', 'ru.aggregate=DEF-NRS-484A-285::traffic'], derived ['drv.interaction.in_path_ahead']
    s6: atoms ['dev.human_direction', 'dev.governs', 'rel.occupies', 'st.travel_region'], derived []
    s7: atoms ['dev.stop_sign', 'dev.traffic_signal', 'dev.railway_signal_or_gate', 'dev.governs', 'rel.occupies', 'st.travel_region', 'st.intersection'], derived ['drv.position.halted_short_of_entrance_mark']
    s10: atoms ['rel.occupies', 'st.sidewalk'], derived []

  How each span is written:
    s1  `ru_subject s` in the applicability: the duty judges the ego.
    s3  class of s: `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
    s10 applicability: some region w of kind sidewalk that s's footprint overlaps.
    s9, s11 residues (scope none): nothing written.
    s2  the halt: `drv_motion_at_rest s` or `drv_motion_standing s` (stop, or stand/park), both with
        p.halt_speed_tolerance; the duty is its negation.
    s4  some road user t of DEF-NRS-484A-285::traffic, not s, either in s's path ahead
        (`drv_interaction_in_path_ahead s t`) with `rel_surface_gap s t` (the distance) at most
        p.queue_standstill_gap, or approaching s within p.conflict_horizon
        (`prim_closest_approach_within`) to a closest-approach distance below p.conflict_clearance.
    s5  `.requiredBy .halt "s"` (the record's rule_set).
    s6  some human_direction device of role police_officer and indication stop governing a
        travel region s's footprint overlaps.
    s7  some travel region c and intersection x with s halted short of the entrance mark of c into x,
        c governed by a stop sign, or by a traffic signal head displaying circular_red, a red arrow of
        any direction, or flashing_red; or a railway signal or gate with lights flashing, or gate
        lowering or down, governing a travel region s's footprint overlaps.
  Each exception is meets_duty: disjoined beside the duty in the obligation.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_450_1a

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pQueueStandstillGap : Term := .param "p.queue_standstill_gap"
def pStopPointTolerance : Term := .param "p.stop_point_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- s10: s's footprint overlaps a sidewalk. -/
def onSidewalk : Formula :=
  .existsRegion (.lit "sidewalk") "w" (.atom "rel_occupies" [vS, .var "w"] [])

/-- Applicability: s1 (the ego), s10 (on a sidewalk); s9 and s11 are residues of scope none. -/
def applicability : Formula :=
  .and (.atom "ru_subject" [vS] []) onSidewalk

/-- s2: s stops (at rest) or stands/parks (standing). -/
def halted : Formula :=
  .or (.derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance])
      (.derived "drv_motion_standing" [vS] [pHaltSpeedTolerance])

/-- s4: necessary to avoid conflict with other traffic. -/
def avoidConflict : Formula :=
  .existsUser "t"
    (.and (.atom "ru_aggregate" [.var "t", .lit "DEF-NRS-484A-285::traffic"] [])
      (.and (.not (.same (.var "t") vS))
        (.or
          (.and (.derived "drv_interaction_in_path_ahead" [vS, .var "t"] [])
                (.cmp (.measure "rel_surface_gap" [vS, .var "t"]) .le pQueueStandstillGap))
          (.and (.derived "prim_closest_approach_within" [vS, .var "t"] [pConflictHorizon])
                (.cmp (.quantity "prim_closest_approach_distance" [vS, .var "t"] [pConflictHorizon])
                  .lt pConflictClearance)))))

/-- s5: in compliance with law. -/
def requiredByLaw : Formula := .requiredBy .halt "s"

/-- s6: the directions of a police officer. -/
def policeDirection : Formula :=
  .existsDevice (.lit "human_direction") "h"
    (.and (.atom "dev_human_direction_role" [.var "h", .lit "police_officer"] [])
      (.and (.atom "dev_human_direction_indication" [.var "h", .lit "stop"] [])
        (.existsRegion (.lit "travel_region") "rh"
          (.and (.atom "dev_governs" [.var "h", .var "rh"] [])
                (.atom "rel_occupies" [vS, .var "rh"] [])))))

/-- A traffic signal head `g` displays a red indication requiring a halt. -/
def showsRed (g : String) : Formula :=
  let sh (k : String) : Formula := .atom "dev_traffic_signal_shows" [.var g, .lit k] []
  .or (sh "circular_red")
    (.or (sh "red_arrow(left)")
      (.or (sh "red_arrow(right)")
        (.or (sh "red_arrow(straight)")
          (.or (sh "red_arrow(u_turn)") (sh "flashing_red")))))

/-- s7, first limb: s halted at the stopping place of an approach carrier governed by a stop sign
    or a red-showing signal head. -/
def haltedForStopDevice : Formula :=
  .existsRegion (.lit "travel_region") "c"
    (.existsRegion (.lit "intersection") "x"
      (.and (.derived "drv_position_halted_short_of_entrance_mark" [vS, .var "c", .var "x"]
               [pHaltSpeedTolerance, pStopPointTolerance])
        (.or
          (.existsDevice (.lit "stop_sign") "ds" (.atom "dev_governs" [.var "ds", .var "c"] []))
          (.existsDevice (.lit "traffic_signal") "dg"
            (.and (.atom "dev_governs" [.var "dg", .var "c"] []) (showsRed "dg"))))))

/-- s7, second limb: an active railway signal or gate governs a travel region s overlaps. -/
def railwayActive : Formula :=
  .existsDevice (.lit "railway_signal_or_gate") "dr"
    (.and
      (.or (.atom "dev_railway_signal_or_gate_lights" [.var "dr", .lit "flashing"] [])
        (.or (.atom "dev_railway_signal_or_gate_gate" [.var "dr", .lit "lowering"] [])
             (.atom "dev_railway_signal_or_gate_gate" [.var "dr", .lit "down"] [])))
      (.existsRegion (.lit "travel_region") "rr"
        (.and (.atom "dev_governs" [.var "dr", .var "rr"] [])
              (.atom "rel_occupies" [vS, .var "rr"] []))))

/-- Obligation: s2 (obligation): shall not stop, stand or park; s4 (exception, meets_duty: beside the duty): except when necessary to avoid conflict with other traffic; s5 (exception, meets_duty: beside the duty): or in compliance with law; s6 (exception, meets_duty: beside the duty): or the directions of a police officer; s7 (exception, meets_duty: beside the duty): or official traffic-control device -/
def obligation : Formula :=
  .or (.not halted)
    (.or avoidConflict
      (.or requiredByLaw
        (.or policeDirection
          (.or haltedForStopDevice railwayActive))))

def rule : Rule :=
  { id := "NRS_484B_450_1a"
    laws := ["NRS-484B-450-1a", "NRS-484B-450-3"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    purposes := [.standingOrParking]
    assumptions := []
    intentions := []
    facts := []
    operationalizations := []
    residues := ["The exception subsection 3 provides adds no restriction for this node: subsection 3 permits parking only a bicycle, an electric bicycle or an electric scooter, and DEF-NRS-484A-320 leaves all three out of 'vehicle' ('except: 1. Devices moved by human power ...; 2. Electric bicycles; ... 4. An electric scooter'), so no road user this duty binds is ever within it and the duty is the same whether or not its words hold.", "Subsection 3 permits parking only a bicycle, an electric bicycle or an electric scooter, each excluded from 'vehicle' by DEF-NRS-484A-320 ('Devices moved by human power', 'Electric bicycles', 'An electric scooter'), so it never applies to the subject of this duty and the duty is the same whether or not its words hold."]  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_450_1a
