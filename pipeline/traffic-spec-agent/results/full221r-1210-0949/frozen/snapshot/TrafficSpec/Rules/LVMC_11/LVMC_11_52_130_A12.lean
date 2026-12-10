/-
  LVMC_11_52_130_A12 — LVMC-11-52-130-A12

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (subject): (A) No person
    s2 (obligation): shall stop, stand or park
    s3 (subject): a vehicle
    s4 (exception): except when necessary to avoid conflict with other traffic
    s5 (exception): in compliance with law
    s6 (exception): or the directions of a police officer
    s7 (exception): or a traffic control device
    s8 (boilerplate): in any of the following places
    s9 (condition): (12) Within twenty feet of any marked crosswalk

  Elements (span → atoms, derived):
    s1: atoms ['ru.subject'], derived []
    s2: atoms [], derived ['drv.motion.at_rest']
    s3: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s4: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic', 'prim.closest_approach_within', 'prim.closest_approach_distance', 'rel.surface_gap'], derived ['drv.interaction.in_path_ahead']
    s6: atoms ['dev.human_direction', 'dev.governs', 'rel.occupies', 'st.travel_region'], derived []
    s7: atoms ['dev.stop_sign', 'dev.traffic_signal', 'dev.railway_signal_or_gate', 'dev.governs', 'rel.occupies', 'st.travel_region', 'st.stop_line', 'st.crosswalk', 'st.entrance_of', 'st.region_geometry'], derived []
    s9: atoms ['st.crosswalk', 'st.region_geometry'], derived []

  Literals the text states (each written through its Units constructor):
    s9: 20 ft — twenty feet

  No magnitude below is this file's own: parameters name the reading, literals are the text's.

  How each span is written:
    s1: `ru_subject s`, conjoined into the applicability.
    s3: the class of s, `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
    s9: some crosswalk `cw` (quantifier kind crosswalk) with `st_crosswalk_marked cw` true and
        `st_region_geometry_distance s cw` at most `Units.feet 20`.
    s2: the duty `not (drv_motion_at_rest s p.halt_speed_tolerance)`; the four exceptions are
        meets_duty, joined beside it by `or`.
    s4: some road user t, `ru_aggregate t "DEF-NRS-484A-285::traffic"`, not s, with either
        `prim_closest_approach_within s t [p.conflict_horizon]` and the closest-approach distance
        below p.conflict_clearance, or `drv_interaction_in_path_ahead s t` and
        `rel_surface_gap s t` (the distance, no component selected) at most p.queue_standstill_gap.
    s5: `requiredBy .halt "s"`.
    s6: some travel region c s occupies, governed by a human_direction device of role
        police_officer and indication stop.
    s7: some travel region c s occupies, governed by a stop sign or by a traffic signal head
        showing circular_red, red_arrow(dir) for any of the four dirs, or flashing_red, with a
        stop line or crosswalk recorded (`st_entrance_of`) as marking c's entrance lying within
        p.stop_point_tolerance of s's body; or some travel region s occupies governed by a railway
        signal or gate with lights flashing or gate lowering or down.
  Choices the record left open: none beyond the spelling-out above; no narrowing is declared.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.LVMC_11_52_130_A12

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pQueueStandstillGap : Term := .param "p.queue_standstill_gap"
def pStopPointTolerance : Term := .param "p.stop_point_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-- s9's literal: twenty feet, through its Units constructor. -/
def twentyFeet : Term := .lit (Units.feet 20) .metre

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle (s3). -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- Applicability: s9 (condition): (12) Within twenty feet of any marked crosswalk — some crosswalk
    whose marked attribute is true lies within the literal twenty feet of s's body
    (st.region_geometry ground distance, zero on overlap). -/
def applicability : Formula :=
  .and (.atom "ru_subject" [vS] []) <|
  .existsRegion (.lit "crosswalk") "cw"
    (.and (.atom "st_crosswalk_marked" [.var "cw"] [])
      (.cmp (.measure "st_region_geometry_distance" [vS, .var "cw"]) .le twentyFeet))

/-- s2: s at rest (drv.motion.at_rest at p.halt_speed_tolerance). -/
def atRest : Formula := .derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]

/-- s4: some road user t of the traffic aggregate other than s approaches s within the conflict
    horizon to a closest-approach centre distance below the conflict clearance, or lies in s's path
    ahead with the gap between the bodies at most the queue standstill gap. -/
def conflictException : Formula :=
  .existsUser "t"
    (.and (.and (.atom "ru_aggregate" [.var "t", .lit "DEF-NRS-484A-285::traffic"] [])
                (.not (.same vS (.var "t"))))
      (.or
        (.and (.derived "prim_closest_approach_within" [vS, .var "t"] [pConflictHorizon])
              (.cmp (.quantity "prim_closest_approach_distance" [vS, .var "t"] [pConflictHorizon])
                .lt pConflictClearance))
        (.and (.derived "drv_interaction_in_path_ahead" [vS, .var "t"] [])
              (.cmp (.measure "rel_surface_gap" [vS, .var "t"]) .le pQueueStandstillGap))))

/-- s5: some rule of the library requires s to halt here. -/
def lawException : Formula := .requiredBy .halt "s"

/-- s6: a police_officer direction with indication stop governs a travel region s's footprint
    overlaps. -/
def officerException : Formula :=
  .existsRegion (.lit "travel_region") "c"
    (.and (.atom "rel_occupies" [vS, .var "c"] [])
      (.existsDevice (.lit "human_direction") "h"
        (.and (.atom "dev_governs" [.var "h", .var "c"] [])
          (.and (.atom "dev_human_direction_role" [.var "h", .lit "police_officer"] [])
                (.atom "dev_human_direction_indication" [.var "h", .lit "stop"] [])))))

/-- s7, the halting display of a traffic signal head: circular_red, a red_arrow or flashing_red. -/
def signalShowsHalt (d : String) : Formula :=
  let shows (i : String) : Formula := .atom "dev_traffic_signal_shows" [.var d, .lit i] []
  .or (shows "circular_red")
    (.or (shows "red_arrow(left)")
      (.or (shows "red_arrow(right)")
        (.or (shows "red_arrow(straight)")
          (.or (shows "red_arrow(u_turn)") (shows "flashing_red")))))

/-- s7, the mark: a stop line or crosswalk the source records as marking c's entrance, s's body
    within the stop-point tolerance of it. -/
def atEntranceMark : Formula :=
  .or
    (.existsRegion (.lit "stop_line") "ml"
      (.and (.atom "st_entrance_of" [.var "ml", .var "c"] [])
            (.cmp (.measure "st_region_geometry_distance" [vS, .var "ml"]) .le pStopPointTolerance)))
    (.existsRegion (.lit "crosswalk") "mc"
      (.and (.atom "st_entrance_of" [.var "mc", .var "c"] [])
            (.cmp (.measure "st_region_geometry_distance" [vS, .var "mc"]) .le pStopPointTolerance)))

/-- s7: a stop sign, or a signal head showing a halting display, governs a travel region c s occupies
    and s is at the stop line or crosswalk marking c's entrance; or a railway signal or gate with
    lights flashing or gate lowering or down governs a travel region s occupies. -/
def deviceException : Formula :=
  .or
    (.existsRegion (.lit "travel_region") "c"
      (.and (.atom "rel_occupies" [vS, .var "c"] [])
        (.and
          (.or
            (.existsDevice (.lit "stop_sign") "ss" (.atom "dev_governs" [.var "ss", .var "c"] []))
            (.existsDevice (.lit "traffic_signal") "ts"
              (.and (.atom "dev_governs" [.var "ts", .var "c"] []) (signalShowsHalt "ts"))))
          atEntranceMark)))
    (.existsRegion (.lit "travel_region") "c"
      (.and (.atom "rel_occupies" [vS, .var "c"] [])
        (.existsDevice (.lit "railway_signal_or_gate") "rg"
          (.and (.atom "dev_governs" [.var "rg", .var "c"] [])
            (.or (.atom "dev_railway_signal_or_gate_lights" [.var "rg", .lit "flashing"] [])
              (.or (.atom "dev_railway_signal_or_gate_gate" [.var "rg", .lit "lowering"] [])
                   (.atom "dev_railway_signal_or_gate_gate" [.var "rg", .lit "down"] [])))))))

/-- Obligation: s2 (obligation): shall stop, stand or park; s4 (exception, meets_duty: beside the duty): except when necessary to avoid conflict with other traffic; s5 (exception, meets_duty: beside the duty): in compliance with law; s6 (exception, meets_duty: beside the duty): or the directions of a police officer; s7 (exception, meets_duty: beside the duty): or a traffic control device -/
def obligation : Formula :=
  .or (.not atRest)
    (.or conflictException
      (.or lawException
        (.or officerException deviceException)))

def rule : Rule :=
  { id := "LVMC_11_52_130_A12"
    laws := ["LVMC-11-52-130-A12"]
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

end TrafficSpec.Rules.LVMC_11_52_130_A12
