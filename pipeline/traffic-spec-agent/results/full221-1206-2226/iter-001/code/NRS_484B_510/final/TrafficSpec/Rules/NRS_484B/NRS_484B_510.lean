/-
  NRS_484B_510 — NRS-484B-510

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    t1 (subject): A person
    t2 (obligation): shall not stop, stand or park a vehicle for any purpose or length of time
    t3 (condition): in any restricted parking zone
    t4 (exception): other than for the purpose to which parking in such zone is restricted
    t5 (exception): except that a driver of a passenger vehicle
    t6 (exception): may stop
    t7 (standard): temporarily
    t8 (exception): in such zone
    t9 (exception): for the purpose of and while actually engaged in loading or unloading of passengers
    t10 (standard): when such stopping does not interfere with
    t11 (exception): any vehicle
    t12 (exception): which is waiting to enter or about to enter the zone
    t13 (exception): for the purpose of parking in accordance with the purpose to which parking is restricted

  Elements (span → atoms, derived):
    t1: atoms ['ru.subject'], derived []
    t2: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle', 'ru.aggregate=DEF-NRS-484A-285::traffic', 'rel.surface_gap', 'prim.closest_approach_within', 'prim.closest_approach_distance', 'dev.human_direction', 'dev.governs', 'rel.occupies', 'st.travel_region', 'st.intersection', 'dev.stop_sign', 'dev.traffic_signal', 'dev.railway_signal_or_gate'], derived ['drv.motion.at_rest', 'drv.interaction.in_path_ahead', 'drv.position.halted_short_of_entrance_mark']
    t3: atoms ['rel.occupies', 'st.curb_zone'], derived []
    t4: atoms ['dev.zone_sign', 'dev.regulatory_sign', 'dev.governs', 'prim.conditions_hold', 'rel.occupies', 'st.travel_region'], derived []
    t5: atoms ['ru.aggregate=DEF-NRS-484A-160::passenger_vehicle'], derived []
    t6: atoms [], derived ['drv.motion.at_rest']
    t8: atoms ['rel.occupies', 'st.curb_zone'], derived []
    t9: atoms ['sig.door_open'], derived []
    t11: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    t12: atoms ['rel.surface_gap', 'rel.occupies', 'st.curb_zone'], derived ['drv.interaction.in_path_ahead']
    t13: atoms ['prim.conditions_hold', 'dev.zone_sign', 'dev.regulatory_sign', 'dev.governs', 'rel.occupies', 'st.travel_region'], derived []

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_510

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pLoadingZoneApproachReach : Term := .param "p.loading_zone_approach_reach"
def pPassengerLoadingStopTime : Term := .param "p.passenger_loading_stop_time"
def pQueueStandstillGap : Term := .param "p.queue_standstill_gap"
def pStopPointTolerance : Term := .param "p.stop_point_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

def vZ : Arg := .var "z"
def vR : Arg := .var "r"
def vD : Arg := .var "d"
def vU : Arg := .var "u"
def vV : Arg := .var "v"
def vH : Arg := .var "h"
def vG : Arg := .var "g"
def vC : Arg := .var "c"
def vX : Arg := .var "x"

/-- Membership of an admitted aggregate (the id after `=` in the claim). -/
def agg (who : Arg) (id : String) : Formula := .atom "ru_aggregate" [who, .lit id] []

/-- t2/t6: the road user at rest (drv.motion.at_rest). -/
def atRest (who : Arg) : Formula := .derived "drv_motion_at_rest" [who] [pHaltSpeedTolerance]

/-- t3/t8: s's footprint overlaps a curb zone of kind restricted_parking. -/
def onRestrictedZone : Formula :=
  .existsRegion (.lit "curb_zone") "z"
    (.and (.atom "rel_occupies" [vS, vZ] [])
          (.atom "st_curb_zone_kind" [vZ, .lit "restricted_parking"] []))

/-- s's footprint overlaps the travel region `r`, which device `dev` governs. -/
def governsOccupied (dev : Arg) : Formula :=
  .existsRegion (.lit "travel_region") "r"
    (.and (.atom "dev_governs" [dev, vR] []) (.atom "rel_occupies" [vS, vR] []))

/-- t4/t13: the posting of the zone's restriction (a parking_restricted zone sign or a
    parking_permitted regulatory sign governing a travel region s occupies) has conditions that
    hold for road user `who` (prim.conditions_hold). -/
def postedPurposeHolds (who : Arg) : Formula :=
  .or
    (.existsDevice (.lit "zone_sign") "d"
      (.and (.atom "dev_zone_sign_kind" [vD, .lit "parking_restricted"] [])
        (.and (governsOccupied vD) (.derived "prim_conditions_hold" [vD, who] []))))
    (.existsDevice (.lit "regulatory_sign") "d"
      (.and (.atom "dev_regulatory_sign_code" [vD, .lit "parking_permitted"] [])
        (.and (governsOccupied vD) (.derived "prim_conditions_hold" [vD, who] []))))

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := agg vS "DEF-NRS-484A-320::vehicle"

/-- Applicability: t3 (condition): in any restricted parking zone; t4 (exception, lifts_duty: negated): other than for the purpose to which parking in such zone is restricted -/
def applicability : Formula :=
  .and (.atom "ru_subject" [vS] [])
    (.and onRestrictedZone (.not (postedPurposeHolds vS)))

/-- t2, the exception carried with 'stop' (DEF-NRS-484A-260), (a): to avoid conflict with other
    traffic. -/
def avoidConflict : Formula :=
  .existsUser "u"
    (.and (.not (.same vU vS))
      (.and (agg vU "DEF-NRS-484A-285::traffic")
        (.or
          (.and (.derived "drv_interaction_in_path_ahead" [vS, vU] [])
                (.cmp (.measure "rel_surface_gap" [vS, vU]) .le pQueueStandstillGap))
          (.and (.derived "prim_closest_approach_within" [vS, vU] [pConflictHorizon])
                (.cmp (.quantity "prim_closest_approach_distance" [vS, vU] [pConflictHorizon])
                      .lt pConflictClearance)))))

/-- A traffic signal head showing a red indication: circular red, a red arrow of any direction,
    or flashing red. -/
def showsRed (d : Arg) : Formula :=
  let shows (i : String) : Formula := .atom "dev_traffic_signal_shows" [d, .lit i] []
  .or (shows "circular_red")
    (.or (shows "red_arrow(left)")
      (.or (shows "red_arrow(right)")
        (.or (shows "red_arrow(straight)")
          (.or (shows "red_arrow(u_turn)") (shows "flashing_red")))))

/-- t2, the exception carried with 'stop', (b): in compliance with the directions of a police
    officer or of an official traffic-control device. -/
def directed : Formula :=
  .or
    (.existsDevice (.lit "human_direction") "h"
      (.and (.atom "dev_human_direction_role" [vH, .lit "police_officer"] [])
        (.and (.atom "dev_human_direction_indication" [vH, .lit "stop"] [])
              (governsOccupied vH))))
    (.or
      (.existsRegion (.lit "travel_region") "c"
        (.existsRegion (.lit "intersection") "x"
          (.and (.derived "drv_position_halted_short_of_entrance_mark" [vS, vC, vX]
                  [pHaltSpeedTolerance, pStopPointTolerance])
            (.or
              (.existsDevice (.lit "stop_sign") "d" (.atom "dev_governs" [vD, vC] []))
              (.existsDevice (.lit "traffic_signal") "d"
                (.and (.atom "dev_governs" [vD, vC] []) (showsRed vD)))))))
      (.existsDevice (.lit "railway_signal_or_gate") "g"
        (.and (governsOccupied vG)
          (.or (.atom "dev_railway_signal_or_gate_lights" [vG, .lit "flashing"] [])
            (.or (.atom "dev_railway_signal_or_gate_gate" [vG, .lit "lowering"] [])
                 (.atom "dev_railway_signal_or_gate_gate" [vG, .lit "down"] []))))))

/-- t10–t13: some vehicle other than s, waiting to enter or about to enter the zone (s in its
    path ahead within the approach reach), for which the posted conditions hold. -/
def interferes : Formula :=
  .existsUser "v"
    (.and (.not (.same vV vS))
      (.and (agg vV "DEF-NRS-484A-320::vehicle")
        (.and (.derived "drv_interaction_in_path_ahead" [vV, vS] [])
          (.and (.cmp (.measure "rel_surface_gap" [vV, vS]) .le pLoadingZoneApproachReach)
                (postedPurposeHolds vV)))))

/-- t5–t13: the passenger exception. -/
def passengerStop : Formula :=
  .and (agg vS "DEF-NRS-484A-160::passenger_vehicle")
    (.and (atRest vS)
      (.and onRestrictedZone
        (.and (.atom "sig_door_open" [vS] [])
          (.and (.cmp (.sinceRise (atRest vS)) .le pPassengerLoadingStopTime)
                (.not interferes)))))

/-- Obligation: t2 (obligation): shall not stop, stand or park a vehicle for any purpose or length of time; t5 (exception, meets_duty: beside the duty): except that a driver of a passenger vehicle; t6 (exception, meets_duty: beside the duty): may stop; t7 (standard): temporarily; t8 (exception, meets_duty: beside the duty): in such zone; t9 (exception, meets_duty: beside the duty): for the purpose of and while actually engaged in loading or unloading of passengers; t10 (standard): when such stopping does not interfere with; t11 (exception, meets_duty: beside the duty): any vehicle; t12 (exception, meets_duty: beside the duty): which is waiting to enter or about to enter the zone; t13 (exception, meets_duty: beside the duty): for the purpose of parking in accordance with the purpose to which parking is restricted -/
def obligation : Formula :=
  .or (.not (atRest vS))
    (.or avoidConflict (.or directed passengerStop))

def rule : Rule :=
  { id := "NRS_484B_510"
    laws := ["NRS-484B-510"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    cases :=
      [ { name := "passenger_loading_stop"
          kind := .permits
          shown := atRest vS
          when := passengerStop } ]
    purposes := [.standingOrParking]
    assumptions := []
    intentions := []
    facts := []
    operationalizations :=
      [ { standard := "temporarily"
          concepts := ["drv.motion.at_rest", "kin.time"]
          params := ["p.passenger_loading_stop_time"]
          convention := "the halt is temporary while the time since s last came to rest (Term.sinceRise of drv.motion.at_rest, on kin.time) is at most p.passenger_loading_stop_time, the longest curbside halt for loading or unloading a few passengers"
          surrogate := false }
      , { standard := "does not interfere with"
          concepts := ["drv.interaction.in_path_ahead", "rel.surface_gap"]
          params := ["p.loading_zone_approach_reach"]
          convention := "the halt interferes with a vehicle waiting for the zone where s lies in that vehicle's path ahead with the gap between their bodies at most p.loading_zone_approach_reach, about two curbside vehicle spaces"
          surrogate := false } ]
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_510
