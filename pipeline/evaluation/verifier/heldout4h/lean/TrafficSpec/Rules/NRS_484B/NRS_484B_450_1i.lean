/-
  NRS_484B_450_1i — NRS-484B-450-1i

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s0 (boilerplate): 1.
    s1 (subject): A person
    s2 (obligation): shall not stop, stand or park
    s3 (subject): a vehicle
    s4 (exception): except when necessary to avoid conflict with other traffic
    s5 (exception): or in compliance with law
    s6 (exception): or the directions of a police officer
    s7 (exception): or official traffic-control device
    s8 (boilerplate): in any of the following places:
    s9 (condition): (i) Within 50 feet of the nearest rail of a railroad

  Elements (span → atoms, derived):
    s1: atoms ['ru.subject'], derived []
    s2: atoms [], derived ['drv.motion.at_rest']
    s3: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s4: atoms ['prim.closest_approach_distance', 'prim.closest_approach_within', 'rel.surface_gap', 'ru.aggregate=DEF-NRS-484A-285::traffic'], derived ['drv.interaction.in_path_ahead']
    s6: atoms ['dev.governs', 'dev.human_direction', 'rel.occupies', 'st.travel_region'], derived []
    s7: atoms ['dev.governs', 'dev.railway_signal_or_gate', 'dev.stop_sign', 'dev.traffic_signal', 'rel.occupies', 'st.crosswalk', 'st.entrance_of', 'st.intersection', 'st.lane_enters', 'st.region_geometry', 'st.stop_line', 'st.travel_region'], derived []
    s9: atoms ['st.railway_track', 'st.region_geometry'], derived []

  Literals the text states (each written through its Units constructor):
    s9: 50 ft — 50 feet

  How each span is written:
    s1, s3 — the class of `s`: it is the judged road user (ru_subject) and a member of the vehicle
      aggregate DEF-NRS-484A-320::vehicle (ru_aggregate).
    s9 — the applicability: some region of kind railway_track whose kind attribute is railroad
      (st_railway_track_kind; a streetcar track does not engage) lies within the literal 50 ft
      (Units.feet 50) of s's body, measured by st_region_geometry_distance.
    s2 — the duty: s is not at rest (drv_motion_at_rest with p.halt_speed_tolerance).
    s4, s5, s6, s7 — meets_duty exceptions, each joined by `or` beside the duty:
      s4: some road user u, not s, of the traffic aggregate, in s's path ahead
          (drv_interaction_in_path_ahead s u) with the surface gap (rel_surface_gap, the distance) at
          most p.queue_standstill_gap; or s and u approach each other within p.conflict_horizon
          (prim_closest_approach_within) to a closest-approach centre distance
          (prim_closest_approach_distance) below p.conflict_clearance.
      s5: `.requiredBy .halt "s"` (the record's rule_set).
      s6: a human_direction device of role police_officer and indication stop governing a travel
          region s occupies.
      s7: a railway signal or gate with lights flashing or gate lowering or down governing a travel
          region s occupies; or s occupies a travel region c that enters an intersection x
          (st_lane_enters), s not occupying x, a stop sign governing c or a traffic signal governing
          c showing circular_red, red_arrow of any direction or flashing_red, and s's body within
          p.stop_point_tolerance of a stop line or crosswalk recorded as marking c's entrance
          (st_entrance_of), or of x. The carrier c carries the lane-first guard the contract of
          st.lane_enters states for a carrier ranged over travel_region (and the gate requires):
          c is a lane (st_lane), or no lane s occupies enters x.
  No choice beyond the record's mapping was made: no narrowing is declared.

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

/-- s9: the literal 50 feet. -/
def fiftyFeet : Term := .lit (Units.feet 50) .metre

/-- Ground distance from s's body to region `r` (st.region_geometry). -/
def distTo (r : String) : Term := .measure "st_region_geometry_distance" [vS, .var r]

/-- Class of `s`: ru.subject (s1), ru.aggregate=DEF-NRS-484A-320::vehicle (s3) -/
def clsS : Formula :=
  .and (.atom "ru_subject" [vS] [])
       (.atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] [])

/-- Applicability: s9 (condition): (i) Within 50 feet of the nearest rail of a railroad -/
def applicability : Formula :=
  .existsRegion (.lit "railway_track") "r"
    (.and (.atom "st_railway_track_kind" [.var "r", .lit "railroad"] [])
          (.cmp (distTo "r") .le fiftyFeet))

/-- s2: s at rest at the observation. -/
def atRest : Formula := .derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]

/-- s4: halt necessary to avoid conflict with other traffic. -/
def avoidConflict : Formula :=
  .existsUser "u"
    (.and (.not (.same vS (.var "u")))
      (.and (.atom "ru_aggregate" [.var "u", .lit "DEF-NRS-484A-285::traffic"] [])
        (.or
          (.and (.derived "drv_interaction_in_path_ahead" [vS, .var "u"] [])
                (.cmp (.measure "rel_surface_gap" [vS, .var "u"]) .le pQueueStandstillGap))
          (.and (.derived "prim_closest_approach_within" [vS, .var "u"] [pConflictHorizon])
                (.cmp (.quantity "prim_closest_approach_distance" [vS, .var "u"] [pConflictHorizon])
                      .lt pConflictClearance)))))

/-- s5: some rule of the library requires s to halt here. -/
def complianceWithLaw : Formula := .requiredBy .halt "s"

/-- s6: a police officer directs stop on a travel region s occupies. -/
def policeDirection : Formula :=
  .existsDevice (.lit "human_direction") "h"
    (.and (.atom "dev_human_direction_role" [.var "h", .lit "police_officer"] [])
      (.and (.atom "dev_human_direction_indication" [.var "h", .lit "stop"] [])
        (.existsRegion (.lit "travel_region") "rh"
          (.and (.atom "dev_governs" [.var "h", .var "rh"] [])
                (.atom "rel_occupies" [vS, .var "rh"] [])))))

/-- s7 (a): an active railway signal or gate governs a travel region s occupies. -/
def railwayDevice : Formula :=
  .existsDevice (.lit "railway_signal_or_gate") "g"
    (.and
      (.or (.atom "dev_railway_signal_or_gate_lights" [.var "g", .lit "flashing"] [])
        (.or (.atom "dev_railway_signal_or_gate_gate" [.var "g", .lit "lowering"] [])
             (.atom "dev_railway_signal_or_gate_gate" [.var "g", .lit "down"] [])))
      (.existsRegion (.lit "travel_region") "rg"
        (.and (.atom "dev_governs" [.var "g", .var "rg"] [])
              (.atom "rel_occupies" [vS, .var "rg"] []))))

/-- s7: a traffic signal head `d` shows a red indication. -/
def redShown : Formula :=
  let shows (i : String) : Formula := .atom "dev_traffic_signal_shows" [.var "d", .lit i] []
  .or (shows "circular_red")
    (.or (shows "red_arrow(left)")
      (.or (shows "red_arrow(right)")
        (.or (shows "red_arrow(straight)")
          (.or (shows "red_arrow(u_turn)")
               (shows "flashing_red")))))

/-- The lane-first guard of st.lane_enters on carrier `c` toward intersection `x`: `c` is a lane,
    or no lane s occupies enters `x`. -/
def laneFirst : Formula :=
  .or (.atom "st_lane" [.var "c"] [])
      (.not (.existsRegion (.lit "lane") "ln"
        (.and (.atom "rel_occupies" [vS, .var "ln"] [])
              (.atom "st_lane_enters" [.var "ln", .var "x"] []))))

/-- s7 (b): a stop sign or a red signal governs carrier `c` that enters intersection `x`, and s
    halted at the marked place of c's entrance, or at x, not inside x. -/
def stopDevice : Formula :=
  .existsRegion (.lit "travel_region") "c"
    (.and (.atom "rel_occupies" [vS, .var "c"] [])
      (.existsRegion (.lit "intersection") "x"
        (.and (.atom "st_lane_enters" [.var "c", .var "x"] [])
          (.and laneFirst
          (.and (.not (.atom "rel_occupies" [vS, .var "x"] []))
            (.and
              (.or (.existsDevice (.lit "stop_sign") "d"
                      (.atom "dev_governs" [.var "d", .var "c"] []))
                   (.existsDevice (.lit "traffic_signal") "d"
                      (.and (.atom "dev_governs" [.var "d", .var "c"] []) redShown)))
              (.or (.existsRegion (.lit "stop_line") "l"
                      (.and (.atom "st_entrance_of" [.var "l", .var "c"] [])
                            (.cmp (distTo "l") .le pStopPointTolerance)))
                (.or (.existsRegion (.lit "crosswalk") "w"
                        (.and (.atom "st_entrance_of" [.var "w", .var "c"] [])
                              (.cmp (distTo "w") .le pStopPointTolerance)))
                     (.cmp (distTo "x") .le pStopPointTolerance)))))))))

/-- Obligation: s2 (obligation): shall not stop, stand or park; s4 (exception, meets_duty: beside the duty): except when necessary to avoid conflict with other traffic; s5 (exception, meets_duty: beside the duty): or in compliance with law; s6 (exception, meets_duty: beside the duty): or the directions of a police officer; s7 (exception, meets_duty: beside the duty): or official traffic-control device -/
def obligation : Formula :=
  .or (.not atRest)
    (.or avoidConflict
      (.or complianceWithLaw
        (.or policeDirection
          (.or railwayDevice stopDevice))))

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
    residues := []
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_450_1i
