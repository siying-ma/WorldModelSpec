/-
  NRS_484B_450_1b — NRS-484B-450-1b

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
    s9 (condition): (b) In front of a public or private driveway

  Elements (span → atoms, derived):
    s1: atoms ['ru.subject'], derived []
    s2: atoms [], derived ['drv.motion.at_rest', 'drv.motion.standing']
    s3: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s4: atoms ['prim.closest_approach_within', 'prim.closest_approach_distance', 'rel.surface_gap', 'ru.aggregate=DEF-NRS-484A-285::traffic'], derived ['drv.interaction.in_path_ahead']
    s6: atoms ['dev.human_direction', 'dev.governs', 'rel.occupies', 'st.travel_region'], derived []
    s7: atoms ['dev.stop_sign', 'dev.traffic_signal', 'dev.railway_signal_or_gate', 'dev.governs', 'rel.occupies', 'st.travel_region', 'st.intersection'], derived ['drv.position.halted_short_of_entrance_mark']
    s9: atoms ['st.driveway_or_alley_entrance', 'prim.region_gap_along', 'rel.occupies', 'st.travel_region', 'st.region_geometry'], derived []

  How each span is written:
    s1: `ru_subject s`, conjoined into the applicability (the judged road user).
    s3: the class of `s` is membership of the aggregate DEF-NRS-484A-320::vehicle.
    s9: some region d of kind driveway_or_alley_entrance whose kind is driveway, private_road or
        property (alley left out, as the record states), with s's footprint overlapping d, or, on a
        travel region c s's footprint overlaps, s abreast of d along c's direction
        (prim_region_gap_along s d c = 0) and the ground distance from s's body to d
        (st_region_geometry_distance) at most p.curbside_frontage_reach.
    s2: the prohibited conduct is s at rest: `drv_motion_at_rest` or `drv_motion_standing` (the
        latter contained in the former, both with p.halt_speed_tolerance); the duty is its negation.
    s4 (meets_duty, beside the duty): some road user t, not s, of DEF-NRS-484A-285::traffic, either in
        s's path ahead (drv_interaction_in_path_ahead s t) with the surface gap (distance) at most
        p.queue_standstill_gap, or approaching s within p.conflict_horizon
        (prim_closest_approach_within) to a closest-approach centre distance below
        p.conflict_clearance.
    s5 (meets_duty): `requiredBy .halt "s"`.
    s6 (meets_duty): a human_direction device with role police_officer and indication stop governing
        a travel region s's footprint overlaps.
    s7 (meets_duty): s halted short of the entrance mark of a travel region c into an intersection x
        (drv_position_halted_short_of_entrance_mark, p.halt_speed_tolerance,
        p.stop_point_tolerance) with c governed by a stop sign or by a traffic signal showing
        circular_red, red_arrow (any direction: the four ArrowDir spellings) or flashing_red; or a
        railway signal or gate with lights flashing or gate lowering or down governing a travel
        region s's footprint overlaps.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_450_1b

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pCurbsideFrontageReach : Term := .param "p.curbside_frontage_reach"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pQueueStandstillGap : Term := .param "p.queue_standstill_gap"
def pStopPointTolerance : Term := .param "p.stop_point_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

def vD : Arg := .var "d"
def vC : Arg := .var "c"
def vX : Arg := .var "x"
def vT : Arg := .var "t"
def vH : Arg := .var "h"
def vG : Arg := .var "g"

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- s9: d is an entrance of kind driveway, private_road or property. -/
def entranceKind : Formula :=
  .or (.atom "st_driveway_or_alley_entrance_kind" [vD, .lit "driveway"] [])
    (.or (.atom "st_driveway_or_alley_entrance_kind" [vD, .lit "private_road"] [])
      (.atom "st_driveway_or_alley_entrance_kind" [vD, .lit "property"] []))

/-- s9: s is in front of d — on d, or abreast of it along a carrier s occupies, within reach. -/
def inFrontOf : Formula :=
  .or (.atom "rel_occupies" [vS, vD] [])
    (.existsRegion (.lit "travel_region") "c"
      (.and (.atom "rel_occupies" [vS, vC] [])
        (.and (.cmp (.quantity "prim_region_gap_along" [vS, vD, vC] []) .eq zeroMetres)
          (.cmp (.measure "st_region_geometry_distance" [vS, vD]) .le pCurbsideFrontageReach))))

/-- Applicability: s1 the subject; s9 (condition): (b) In front of a public or private driveway -/
def applicability : Formula :=
  .and (.atom "ru_subject" [vS] [])
    (.existsRegion (.lit "driveway_or_alley_entrance") "d" (.and entranceKind inFrontOf))

/-- s2: s stops, stands or parks. -/
def halted : Formula :=
  .or (.derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance])
    (.derived "drv_motion_standing" [vS] [pHaltSpeedTolerance])

/-- s4: a conflict with other traffic. -/
def conflict : Formula :=
  .existsUser "t"
    (.and (.not (.same vT vS))
      (.and (.atom "ru_aggregate" [vT, .lit "DEF-NRS-484A-285::traffic"] [])
        (.or
          (.and (.derived "drv_interaction_in_path_ahead" [vS, vT] [])
            (.cmp (.measure "rel_surface_gap" [vS, vT]) .le pQueueStandstillGap))
          (.and (.derived "prim_closest_approach_within" [vS, vT] [pConflictHorizon])
            (.cmp (.quantity "prim_closest_approach_distance" [vS, vT] [pConflictHorizon]) .lt
              pConflictClearance)))))

/-- s5: in compliance with law. -/
def requiredByLaw : Formula := .requiredBy .halt "s"

/-- s6: a police officer's direction to stop governing a travel region s occupies. -/
def policeDirection : Formula :=
  .existsDevice (.lit "human_direction") "h"
    (.and (.atom "dev_human_direction_role" [vH, .lit "police_officer"] [])
      (.and (.atom "dev_human_direction_indication" [vH, .lit "stop"] [])
        (.existsRegion (.lit "travel_region") "c"
          (.and (.atom "dev_governs" [vH, vC] []) (.atom "rel_occupies" [vS, vC] [])))))

/-- s7: a signal head showing a red indication. -/
def signalRed : Formula :=
  .or (.atom "dev_traffic_signal_shows" [vG, .lit "circular_red"] [])
    (.or (.atom "dev_traffic_signal_shows" [vG, .lit "flashing_red"] [])
      (.or (.atom "dev_traffic_signal_shows" [vG, .lit "red_arrow(left)"] [])
        (.or (.atom "dev_traffic_signal_shows" [vG, .lit "red_arrow(right)"] [])
          (.or (.atom "dev_traffic_signal_shows" [vG, .lit "red_arrow(straight)"] [])
            (.atom "dev_traffic_signal_shows" [vG, .lit "red_arrow(u_turn)"] [])))))

/-- s7: halted at the stopping place of an approach governed by a stop sign or a red signal. -/
def deviceHaltAtEntrance : Formula :=
  .existsRegion (.lit "travel_region") "c"
    (.existsRegion (.lit "intersection") "x"
      (.and (.derived "drv_position_halted_short_of_entrance_mark" [vS, vC, vX]
              [pHaltSpeedTolerance, pStopPointTolerance])
        (.or (.existsDevice (.lit "stop_sign") "g" (.atom "dev_governs" [vG, vC] []))
          (.existsDevice (.lit "traffic_signal") "g"
            (.and (.atom "dev_governs" [vG, vC] []) signalRed)))))

/-- s7: an active railway signal or gate governing a travel region s occupies. -/
def railwayActive : Formula :=
  .existsDevice (.lit "railway_signal_or_gate") "g"
    (.and
      (.or (.atom "dev_railway_signal_or_gate_lights" [vG, .lit "flashing"] [])
        (.or (.atom "dev_railway_signal_or_gate_gate" [vG, .lit "lowering"] [])
          (.atom "dev_railway_signal_or_gate_gate" [vG, .lit "down"] [])))
      (.existsRegion (.lit "travel_region") "c"
        (.and (.atom "dev_governs" [vG, vC] []) (.atom "rel_occupies" [vS, vC] []))))

/-- Obligation: s2 (obligation): shall not stop, stand or park; s4 (exception, meets_duty: beside the duty): except when necessary to avoid conflict with other traffic; s5 (exception, meets_duty: beside the duty): or in compliance with law; s6 (exception, meets_duty: beside the duty): or the directions of a police officer; s7 (exception, meets_duty: beside the duty): or official traffic-control device -/
def obligation : Formula :=
  .or (.not halted)
    (.or conflict
      (.or requiredByLaw
        (.or policeDirection
          (.or deviceHaltAtEntrance railwayActive))))

def rule : Rule :=
  { id := "NRS_484B_450_1b"
    laws := ["NRS-484B-450-1b"]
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

end TrafficSpec.Rules.NRS_484B_450_1b
