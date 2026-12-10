/-
  NRS_484B_507_1 — NRS-484B-507-1

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    a1 (boilerplate): 1.
    a2 (subject): A person
    a3 (obligation): shall not stop, stand or park
    a4 (subject): a vehicle
    a5 (condition): for any purpose or length of time
    a6 (boilerplate): other than for the
    a7 (standard): expeditious
    a8 (exception): unloading and delivery or pickup and loading of materials
    a9 (trigger): in any place marked as a freight curb loading zone
    a10 (condition): during hours when the provisions applicable to such zones are in effect.
    a11 (boilerplate): 2.
    a12 (subject): The driver of a vehicle
    a13 (exception): may stop temporarily
    a14 (condition): at a place marked as a freight curb loading zone
    a15 (exception): for the purpose of and while actually engaged in loading or unloading passengers,
    a16 (condition): when such stopping does not interfere with
    a17 (condition): any motor vehicle
    a18 (condition): used for the transportation of materials
    a19 (condition): which is waiting to enter or about to enter such zone.

  Elements (span → atoms, derived):
    a2: atoms ['ru.subject'], derived []
    a3: atoms ['rel.occupies', 'st.travel_region', 'dev.governs', 'dev.human_direction', 'dev.stop_sign', 'dev.traffic_signal', 'dev.railway_signal_or_gate', 'rel.surface_gap', 'prim.closest_approach_within', 'prim.closest_approach_distance'], derived ['drv.motion.at_rest', 'drv.interaction.in_path_ahead']
    a4: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    a8: atoms ['sig.door_open'], derived ['drv.motion.at_rest']
    a9: atoms ['rel.occupies', 'st.curb_zone'], derived []
    a12: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    a13: atoms [], derived ['drv.motion.at_rest']
    a14: atoms ['rel.occupies', 'st.curb_zone'], derived []
    a15: atoms ['sig.door_open', 'kin.time'], derived ['drv.motion.at_rest']
    a16: atoms ['rel.surface_gap'], derived ['drv.interaction.in_path_ahead']
    a17: atoms ['ru.aggregate=DEF-NRS-484A-130::motor_vehicle'], derived []
    a19: atoms ['rel.occupies', 'st.curb_zone'], derived []

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_507_1

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pCommercialLoadingDwellTime : Term := .param "p.commercial_loading_dwell_time"
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pCurbZoneApproachReach : Term := .param "p.curb_zone_approach_reach"
def pDoorOpenPassengerTime : Term := .param "p.door_open_passenger_time"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pQueueStandstillGap : Term := .param "p.queue_standstill_gap"

def zeroMetres : Term := .lit Q.zero .metre

/-- Class of `s` (a4, a12): ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- s at rest (a3, a8, a13, a15): drv.motion.at_rest with the halt tolerance. -/
def atRestS : Formula := .derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]

/-- The selection of the zone (a9, a14): a curb zone of kind freight_loading s's footprint overlaps. -/
def onFreightZone (z : String) : Formula :=
  .and (.atom "rel_occupies" [vS, .var z] [])
       (.atom "st_curb_zone_kind" [.var z, .lit "freight_loading"] [])

/-- Applicability (a2, a9/a14, a10): s is the judged road user, its footprint is on a freight
    curb loading zone, and the trace declares the zone's hours in effect. -/
def applicability : Formula :=
  .and (.atom "ru_subject" [vS] [])
    (.and (.existsRegion (.lit "curb_zone") "z" (onFreightZone "z"))
      (.asm "asm.freight_loading_zone_hours_in_effect"))

/-- a3, the defined word "stop" (DEF-NRS-484A-260), "except when necessary to avoid conflict with
    other traffic": a road user in s's path ahead within the queue standstill gap, or one
    approaching s within the conflict horizon to below the conflict clearance. -/
def avoidConflict : Formula :=
  .or
    (.existsUser "r"
      (.and (.not (.same (.var "r") vS))
        (.and (.derived "drv_interaction_in_path_ahead" [vS, .var "r"] [])
          (.cmp (.measure "rel_surface_gap" [vS, .var "r"]) .le pQueueStandstillGap))))
    (.existsUser "r"
      (.and (.not (.same (.var "r") vS))
        (.and (.derived "prim_closest_approach_within" [vS, .var "r"] [pConflictHorizon])
          (.cmp (.quantity "prim_closest_approach_distance" [vS, .var "r"] [pConflictHorizon])
            .lt pConflictClearance))))

/-- The device directing a halt (any of the four kinds of a3). -/
def directsHalt (d : String) : Formula :=
  .atom "dev_human_direction_indication" [.var d, .lit "stop"] []

/-- a3, "in compliance with the directions of a police officer or official traffic-control
    device": a device directing a halt governs a travel region s's footprint overlaps. -/
def deviceDirects : Formula :=
  .existsRegion (.lit "travel_region") "g"
    (.and (.atom "rel_occupies" [vS, .var "g"] [])
      (.or
        (.existsDevice (.lit "human_direction") "d"
          (.and (.atom "dev_governs" [.var "d", .var "g"] []) (directsHalt "d")))
      (.or
        (.existsDevice (.lit "stop_sign") "d"
          (.atom "dev_governs" [.var "d", .var "g"] []))
      (.or
        (.existsDevice (.lit "traffic_signal") "d"
          (.and (.atom "dev_governs" [.var "d", .var "g"] [])
            (.or (.atom "dev_traffic_signal_shows" [.var "d", .lit "circular_red"] [])
            (.or (.atom "dev_traffic_signal_shows" [.var "d", .lit "flashing_red"] [])
            (.or (.atom "dev_traffic_signal_shows" [.var "d", .lit "red_arrow(left)"] [])
            (.or (.atom "dev_traffic_signal_shows" [.var "d", .lit "red_arrow(right)"] [])
            (.or (.atom "dev_traffic_signal_shows" [.var "d", .lit "red_arrow(straight)"] [])
                 (.atom "dev_traffic_signal_shows" [.var "d", .lit "red_arrow(u_turn)"] []))))))))
        (.existsDevice (.lit "railway_signal_or_gate") "d"
          (.and (.atom "dev_governs" [.var "d", .var "g"] [])
            (.or (.atom "dev_railway_signal_or_gate_lights" [.var "d", .lit "flashing"] [])
              (.or (.atom "dev_railway_signal_or_gate_gate" [.var "d", .lit "lowering"] [])
                   (.atom "dev_railway_signal_or_gate_gate" [.var "d", .lit "down"] [])))))))))

/-- a7/a8 (operationalization "expeditious"): a door of s open at some observation of the
    dwell window behind, and s not at rest throughout that window. -/
def loadingMaterials : Formula :=
  .and (.onceWithin .time pCommercialLoadingDwellTime "s" (.atom "sig_door_open" [vS] []))
    (.not (.holdsFor .time pCommercialLoadingDwellTime "s" atRestS))

/-- a16–a19: a motor vehicle m other than s, declared transporting materials, off the freight
    zone s is on, with s in its path ahead within the approach reach. The zone is selected again
    as the applicability selects it (every freight zone s occupies). -/
def interferes : Formula :=
  .existsUser "m"
    (.and (.not (.same (.var "m") vS))
      (.and (.atom "ru_aggregate" [.var "m", .lit "DEF-NRS-484A-130::motor_vehicle"] [])
        (.and (.fact "fact.transporting_materials" [.var "m"])
          (.and (.derived "drv_interaction_in_path_ahead" [.var "m", vS] [])
            (.and (.cmp (.measure "rel_surface_gap" [.var "m", vS]) .le pCurbZoneApproachReach)
              (.forallRegion (.lit "curb_zone") "z"
                (.implies (onFreightZone "z")
                  (.not (.atom "rel_occupies" [.var "m", .var "z"] [])))))))))

/-- a13/a15/a16: passenger loading — a door of s open at some observation of the passenger
    window behind, s not at rest throughout it, and no interference with a waiting vehicle. -/
def loadingPassengers : Formula :=
  .and (.onceWithin .time pDoorOpenPassengerTime "s" (.atom "sig_door_open" [vS] []))
    (.and (.not (.holdsFor .time pDoorOpenPassengerTime "s" atRestS))
      (.not interferes))

/-- Obligation (a3, with the exceptions a8, a13, a15 beside it, meets_duty): s is not at rest,
    or one of the exceptions holds. -/
def obligation : Formula :=
  .or (.not atRestS)
    (.or avoidConflict
      (.or deviceDirects
        (.or loadingMaterials loadingPassengers)))

def rule : Rule :=
  { id := "NRS_484B_507_1"
    laws := ["NRS-484B-507-1"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    purposes := [.standingOrParking]
    assumptions := ["asm.freight_loading_zone_hours_in_effect"]
    intentions := []
    facts := ["fact.transporting_materials"]
    operationalizations :=
      [ { standard := "expeditious"
          concepts := ["drv.motion.at_rest", "kin.time", "sig.door_open"]
          params := ["p.commercial_loading_dwell_time"]
          convention := "urban curbside delivery dwell times: a halt with a door open counts as expeditious loading or unloading of materials until s has been at rest throughout a window of length p.commercial_loading_dwell_time, the upper end of observed delivery dwells; a halt that long is no longer expeditious"
          surrogate := false } ]
    residues := ["\"for any purpose or length of time\" only stresses that every halt is caught; the duty is the same with or without these words, the excepted purposes being stated by the exception spans"]  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_507_1
