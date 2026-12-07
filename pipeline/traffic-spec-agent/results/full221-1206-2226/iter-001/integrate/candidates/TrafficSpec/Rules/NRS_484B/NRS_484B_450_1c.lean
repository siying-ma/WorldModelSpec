/-
  NRS_484B_450_1c — NRS-484B-450-1c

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
    s9 (condition): (c) Within an intersection

  Elements (span → atoms, derived):
    s1: atoms ['ru.subject'], derived []
    s2: atoms [], derived ['drv.motion.at_rest', 'drv.motion.standing']
    s3: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s4: atoms ['prim.closest_approach_within', 'prim.closest_approach_distance', 'rel.surface_gap', 'ru.aggregate=DEF-NRS-484A-285::traffic'], derived ['drv.interaction.in_path_ahead']
    s6: atoms ['dev.human_direction', 'dev.governs', 'rel.occupies', 'st.travel_region'], derived []
    s7: atoms ['dev.stop_sign', 'dev.traffic_signal', 'dev.railway_signal_or_gate', 'dev.governs', 'rel.occupies', 'st.travel_region', 'st.intersection'], derived ['drv.position.halted_short_of_entrance_mark']
    s9: atoms ['rel.occupies', 'st.intersection'], derived []

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_450_1c

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pQueueStandstillGap : Term := .param "p.queue_standstill_gap"
def pStopPointTolerance : Term := .param "p.stop_point_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-
  How each span is written.
    s1: `ru_subject s` in the applicability (the road user judged is the ego).
    s3: the class of `s` is `ru_aggregate s DEF-NRS-484A-320::vehicle`.
    s9: some region of kind intersection that `s`'s footprint overlaps (`rel_occupies`).
    s2: the prohibited conduct is `s` at rest (drv.motion.at_rest) or standing (drv.motion.standing,
        which contains the at-rest halt), both with p.halt_speed_tolerance; the duty is its negation.
    s4 (meets_duty, beside the duty): some road user `t` of DEF-NRS-484A-285::traffic, not `s`,
        either in `s`'s path ahead (drv.interaction.in_path_ahead) with rel.surface_gap (the distance
        read, no component) at most p.queue_standstill_gap, or approaching `s` within
        p.conflict_horizon (prim.closest_approach_within) to a closest-approach centre distance
        below p.conflict_clearance.
    s5 (meets_duty): `requiredBy .halt "s"`.
    s6 (meets_duty): a human-direction device, role police_officer, indication stop, governing a
        travel region `s`'s footprint overlaps.
    s7 (meets_duty): `s` halted short of the entrance mark of an approach carrier `c` (travel
        region) into an intersection `x` (drv.position.halted_short_of_entrance_mark) with `c`
        governed by a stop sign or by a traffic signal head showing circular_red, red_arrow (any
        direction) or flashing_red; or a railway signal or gate with lights flashing or gate
        lowering or down governing a travel region `s`'s footprint overlaps.
  No choice beyond the record's mapping was needed: no narrowing is declared.
-/

def vT : Arg := .var "t"

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- s9: `s`'s footprint overlaps a region of kind intersection. -/
def withinIntersection : Formula :=
  .existsRegion (.lit "intersection") "x" (.atom "rel_occupies" [vS, .var "x"] [])

/-- Applicability: s1 (the subject) and s9 (condition): (c) Within an intersection -/
def applicability : Formula :=
  .and (.atom "ru_subject" [vS] []) withinIntersection

/-- s2: stop, stand or park — `s` at rest, or standing. -/
def halts : Formula :=
  .or (.derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance])
      (.derived "drv_motion_standing" [vS] [pHaltSpeedTolerance])

/-- s4: necessary to avoid conflict with other traffic. -/
def avoidConflict : Formula :=
  .existsUser "t"
    (.and (.atom "ru_aggregate" [vT, .lit "DEF-NRS-484A-285::traffic"] [])
      (.and (.not (.same vS vT))
        (.or
          (.and (.derived "drv_interaction_in_path_ahead" [vS, vT] [])
                (.cmp (.measure "rel_surface_gap" [vS, vT]) .le pQueueStandstillGap))
          (.and (.derived "prim_closest_approach_within" [vS, vT] [pConflictHorizon])
                (.cmp (.quantity "prim_closest_approach_distance" [vS, vT] [pConflictHorizon])
                      .lt pConflictClearance)))))

/-- s5: in compliance with law. -/
def requiredByLaw : Formula := .requiredBy .halt "s"

/-- s6: the directions of a police officer. -/
def policeDirection : Formula :=
  .existsDevice (.lit "human_direction") "h"
    (.and (.atom "dev_human_direction_role" [.var "h", .lit "police_officer"] [])
      (.and (.atom "dev_human_direction_indication" [.var "h", .lit "stop"] [])
        (.existsRegion (.lit "travel_region") "r"
          (.and (.atom "dev_governs" [.var "h", .var "r"] [])
                (.atom "rel_occupies" [vS, .var "r"] [])))))

/-- s7: a traffic signal head displaying circular_red, red_arrow or flashing_red. -/
def showsRed (d : String) : Formula :=
  let shows (i : String) : Formula := .atom "dev_traffic_signal_shows" [.var d, .lit i] []
  .or (shows "circular_red")
    (.or (shows "red_arrow(left)")
      (.or (shows "red_arrow(right)")
        (.or (shows "red_arrow(straight)")
          (.or (shows "red_arrow(u_turn)") (shows "flashing_red")))))

/-- s7: official traffic-control device. -/
def deviceDirection : Formula :=
  .or
    (.existsRegion (.lit "travel_region") "c"
      (.existsRegion (.lit "intersection") "x"
        (.and (.derived "drv_position_halted_short_of_entrance_mark" [vS, .var "c", .var "x"]
                [pHaltSpeedTolerance, pStopPointTolerance])
          (.or
            (.existsDevice (.lit "stop_sign") "g"
              (.atom "dev_governs" [.var "g", .var "c"] []))
            (.existsDevice (.lit "traffic_signal") "g"
              (.and (.atom "dev_governs" [.var "g", .var "c"] []) (showsRed "g")))))))
    (.existsDevice (.lit "railway_signal_or_gate") "k"
      (.and
        (.or (.atom "dev_railway_signal_or_gate_lights" [.var "k", .lit "flashing"] [])
          (.or (.atom "dev_railway_signal_or_gate_gate" [.var "k", .lit "lowering"] [])
               (.atom "dev_railway_signal_or_gate_gate" [.var "k", .lit "down"] [])))
        (.existsRegion (.lit "travel_region") "r"
          (.and (.atom "dev_governs" [.var "k", .var "r"] [])
                (.atom "rel_occupies" [vS, .var "r"] [])))))

/-- Obligation: s2 (obligation): shall not stop, stand or park; s4 (exception, meets_duty: beside the duty): except when necessary to avoid conflict with other traffic; s5 (exception, meets_duty: beside the duty): or in compliance with law; s6 (exception, meets_duty: beside the duty): or the directions of a police officer; s7 (exception, meets_duty: beside the duty): or official traffic-control device -/
def obligation : Formula :=
  .or (.not halts)
    (.or avoidConflict (.or requiredByLaw (.or policeDirection deviceDirection)))

def rule : Rule :=
  { id := "NRS_484B_450_1c"
    laws := ["NRS-484B-450-1c"]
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
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_450_1c
