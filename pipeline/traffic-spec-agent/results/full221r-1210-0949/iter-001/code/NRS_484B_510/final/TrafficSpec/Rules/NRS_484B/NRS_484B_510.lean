/-
  NRS_484B_510 — NRS-484B-510

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    b1 (subject): A person
    b2 (obligation): shall not stop, stand or park
    b3 (subject): a vehicle
    b4 (condition): for any purpose or length of time
    b5 (trigger): in any restricted parking zone
    b6 (exception): other than for the purpose to which parking in such zone is restricted,
    b7 (boilerplate): except that
    b8 (exception): a driver of a passenger vehicle
    b9 (exception): may stop temporarily in such zone
    b10 (exception): for the purpose of and while actually engaged in loading or unloading of passengers
    b11 (condition): when such stopping does not interfere with
    b12 (condition): any vehicle
    b13 (condition): which is waiting to enter or about to enter the zone
    b14 (condition): for the purpose of parking in accordance with the purpose to which parking is restricted.

  Elements (span → atoms, derived):
    b1: atoms ['ru.subject'], derived []
    b2: atoms ['rel.occupies', 'st.travel_region', 'dev.governs', 'dev.human_direction', 'dev.stop_sign', 'dev.traffic_signal', 'dev.railway_signal_or_gate', 'rel.surface_gap', 'prim.closest_approach_within', 'prim.closest_approach_distance'], derived ['drv.motion.at_rest', 'drv.interaction.in_path_ahead']
    b3: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    b5: atoms ['rel.occupies', 'st.curb_zone'], derived []
    b6: atoms ['dev.zone_sign', 'dev.governs', 'prim.conditions_hold', 'rel.occupies', 'st.travel_region'], derived []
    b8: atoms ['ru.aggregate=DEF-NRS-484A-160::passenger_vehicle'], derived []
    b9: atoms ['rel.occupies', 'st.curb_zone'], derived ['drv.motion.at_rest']
    b10: atoms ['sig.door_open', 'kin.time'], derived ['drv.motion.at_rest']
    b11: atoms ['rel.surface_gap'], derived ['drv.interaction.in_path_ahead']
    b12: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    b13: atoms ['rel.occupies', 'st.curb_zone'], derived []
    b14: atoms ['dev.zone_sign', 'dev.governs', 'prim.conditions_hold', 'st.travel_region'], derived []

  How each is written:
    b1, b3: the binder s, of ru_aggregate DEF-NRS-484A-320::vehicle; ru_subject s in the applicability.
    b5: some curb zone z of kind restricted_parking that s's footprint overlaps (rel_occupies).
    b2: the duty is `not (drv_motion_at_rest s p.halt_speed_tolerance)`, beside the exceptions the
        defined word "stop" carries (DEF-NRS-484A-260): a road user o other than s in s's path ahead
        with rel_surface_gap s o at most p.queue_standstill_gap; a road user o other than s whose
        centres approach s's within p.conflict_horizon to below p.conflict_clearance; a device governing
        a travel region s overlaps: a police officer's stop direction, a stop sign, a signal head
        showing circular_red, red_arrow(any direction) or flashing_red, a railway signal or gate with
        lights flashing or gate lowering or down.
    b6: some zone sign of kind parking_restricted governs a travel region s overlaps and
        prim_conditions_hold for s.
    b8-b10: s of ru_aggregate DEF-NRS-484A-160::passenger_vehicle; a door of s open at some observation
        of the window p.door_open_passenger_time behind (onceWithin .time); s not at rest at every
        observation of that window (not holdsFor .time).
    b11-b14: no interference: the restricted_parking curb zone s occupies is selected again (rule 3c);
        no road user v other than s, of ru_aggregate DEF-NRS-484A-320::vehicle, not overlapping that
        zone, for which the conditions of a parking_restricted zone sign governing a travel region s
        overlaps hold, has s in its path ahead with rel_surface_gap v s at most
        p.curb_zone_approach_reach.
  Choices: none beyond the record; the red arrow is tested for each of its four directions.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_510

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pCurbZoneApproachReach : Term := .param "p.curb_zone_approach_reach"
def pDoorOpenPassengerTime : Term := .param "p.door_open_passenger_time"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pQueueStandstillGap : Term := .param "p.queue_standstill_gap"

def zeroMetres : Term := .lit Q.zero .metre

def vehicleId : String := "DEF-NRS-484A-320::vehicle"
def passengerVehicleId : String := "DEF-NRS-484A-160::passenger_vehicle"

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit vehicleId] []

/-- b5: s's footprint on a curb zone `z` of kind restricted_parking. -/
def onRestrictedZone (z : String) : Formula :=
  .and (.atom "rel_occupies" [vS, .var z] [])
       (.atom "st_curb_zone_kind" [.var z, .lit "restricted_parking"] [])

/-- Applicability: b1, b3 (subject), b5 (trigger): s on a restricted parking zone. -/
def applicability : Formula :=
  .and (.atom "ru_subject" [vS] [])
       (.existsRegion (.lit "curb_zone") "z" (onRestrictedZone "z"))

/-- b2: s at rest. -/
def atRest : Formula := .derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]

/-- b2, DEF-NRS-484A-260 "to avoid conflict with other traffic": a road user in s's path ahead
    within the queue standstill gap. -/
def queuedBehind : Formula :=
  .existsUser "o"
    (.and (.not (.same (.var "o") vS))
      (.and (.derived "drv_interaction_in_path_ahead" [vS, .var "o"] [])
            (.cmp (.measure "rel_surface_gap" [vS, .var "o"]) .le pQueueStandstillGap)))

/-- b2, DEF-NRS-484A-260 "to avoid conflict with other traffic": another road user approaching s
    within the conflict horizon to below the conflict clearance. -/
def approaching : Formula :=
  .existsUser "o"
    (.and (.not (.same (.var "o") vS))
      (.and (.derived "prim_closest_approach_within" [.var "o", vS] [pConflictHorizon])
            (.cmp (.quantity "prim_closest_approach_distance" [.var "o", vS] [pConflictHorizon])
                  .lt pConflictClearance)))

/-- b2, DEF-NRS-484A-260 "in compliance with the directions of a police officer or official
    traffic-control device": a device directing a halt governs travel region `r`. -/
def directedHalt (r : String) : Formula :=
  .or (.existsDevice (.lit "human_direction") "dh"
        (.and (.atom "dev_governs" [.var "dh", .var r] [])
          (.and (.atom "dev_human_direction_role" [.var "dh", .lit "police_officer"] [])
                (.atom "dev_human_direction_indication" [.var "dh", .lit "stop"] []))))
  (.or (.existsDevice (.lit "stop_sign") "ds" (.atom "dev_governs" [.var "ds", .var r] []))
  (.or (.existsDevice (.lit "traffic_signal") "dt"
        (.and (.atom "dev_governs" [.var "dt", .var r] [])
          (.or (.atom "dev_traffic_signal_shows" [.var "dt", .lit "circular_red"] [])
          (.or (.atom "dev_traffic_signal_shows" [.var "dt", .lit "red_arrow(left)"] [])
          (.or (.atom "dev_traffic_signal_shows" [.var "dt", .lit "red_arrow(right)"] [])
          (.or (.atom "dev_traffic_signal_shows" [.var "dt", .lit "red_arrow(straight)"] [])
          (.or (.atom "dev_traffic_signal_shows" [.var "dt", .lit "red_arrow(u_turn)"] [])
               (.atom "dev_traffic_signal_shows" [.var "dt", .lit "flashing_red"] []))))))))
       (.existsDevice (.lit "railway_signal_or_gate") "dr"
        (.and (.atom "dev_governs" [.var "dr", .var r] [])
          (.or (.atom "dev_railway_signal_or_gate_lights" [.var "dr", .lit "flashing"] [])
          (.or (.atom "dev_railway_signal_or_gate_gate" [.var "dr", .lit "lowering"] [])
               (.atom "dev_railway_signal_or_gate_gate" [.var "dr", .lit "down"] [])))))))

/-- b2: the exceptions the defined word "stop" carries. -/
def stopDefinitionExceptions : Formula :=
  .or queuedBehind
  (.or approaching
       (.existsRegion (.lit "travel_region") "r"
          (.and (.atom "rel_occupies" [vS, .var "r"] []) (directedHalt "r"))))

/-- b6, b14: some parking_restricted zone sign governs a travel region s's footprint overlaps and
    its structured conditions hold for road user `x`. -/
def zoneConditionsHoldFor (x : Arg) : Formula :=
  .existsRegion (.lit "travel_region") "r"
    (.and (.atom "rel_occupies" [vS, .var "r"] [])
      (.existsDevice (.lit "zone_sign") "dz"
        (.and (.atom "dev_governs" [.var "dz", .var "r"] [])
          (.and (.atom "dev_zone_sign_kind" [.var "dz", .lit "parking_restricted"] [])
                (.derived "prim_conditions_hold" [.var "dz", x] [])))))

/-- b11-b14: some vehicle v other than s, off the restricted parking zone s is on, for which the
    zone's conditions hold, has s in its path ahead within the approach reach. -/
def interferes : Formula :=
  .existsRegion (.lit "curb_zone") "z"
    (.and (onRestrictedZone "z")
      (.existsUser "v"
        (.and (.not (.same (.var "v") vS))
          (.and (.atom "ru_aggregate" [.var "v", .lit vehicleId] [])
          (.and (.not (.atom "rel_occupies" [.var "v", .var "z"] []))
          (.and (zoneConditionsHoldFor (.var "v"))
          (.and (.derived "drv_interaction_in_path_ahead" [.var "v", vS] [])
                (.cmp (.measure "rel_surface_gap" [.var "v", vS]) .le pCurbZoneApproachReach))))))))

/-- b8-b10 with b11-b14: passenger loading by a passenger vehicle that interferes with no vehicle
    waiting to enter the zone. -/
def passengerLoading : Formula :=
  .and (.atom "ru_aggregate" [vS, .lit passengerVehicleId] [])
  (.and (.onceWithin .time pDoorOpenPassengerTime "s" (.atom "sig_door_open" [vS] []))
  (.and (.not (.holdsFor .time pDoorOpenPassengerTime "s" atRest))
        (.not interferes)))

/-- Obligation: b2 (obligation): shall not stop, stand or park; b6 (exception, meets_duty: beside the duty): other than for the purpose to which parking in such zone is restricted,; b8 (exception, meets_duty: beside the duty): a driver of a passenger vehicle; b9 (exception, meets_duty: beside the duty): may stop temporarily in such zone; b10 (exception, meets_duty: beside the duty): for the purpose of and while actually engaged in loading or unloading of passengers -/
def obligation : Formula :=
  .or (.not atRest)
  (.or stopDefinitionExceptions
  (.or (zoneConditionsHoldFor vS)
       passengerLoading))

def rule : Rule :=
  { id := "NRS_484B_510"
    laws := ["NRS-484B-510"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    purposes := [.standingOrParking]
    assumptions := []
    intentions := []
    facts := []
    operationalizations := []
    residues := ["\"for any purpose or length of time\" only stresses that every halt is caught; the excepted purposes are stated by the exception spans, so the duty is the same with or without these words"]  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_510
