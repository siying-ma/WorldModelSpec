/-
  NRS_484B_517 — NRS-484B-517

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    d1 (subject): A person
    d2 (obligation): shall not stop, stand or park
    d3 (subject): a vehicle
    d4 (condition): other than a bus
    d5 (trigger): in a bus stop,
    d6 (condition): or a taxicab
    d7 (trigger): in a taxicab stand,
    d8 (condition): when such stop or stand has been officially designated and appropriately signed,
    d9 (boilerplate): except that
    d10 (exception): the driver of a passenger vehicle
    d11 (exception): may temporarily stop there
    d12 (exception): and for the purpose of and while actually engaged in
    d13 (standard): expeditiously
    d14 (exception): loading or unloading of passengers
    d15 (condition): when such stopping does not interfere with
    d16 (condition): any bus or taxicab
    d17 (condition): waiting to enter or about to enter such zone.

  Elements (span → atoms, derived):
    d1: atoms ['ru.subject'], derived []
    d2: atoms ['rel.occupies', 'st.travel_region', 'dev.governs', 'dev.human_direction', 'dev.stop_sign', 'dev.traffic_signal', 'dev.railway_signal_or_gate', 'rel.surface_gap', 'prim.closest_approach_within', 'prim.closest_approach_distance'], derived ['drv.motion.at_rest', 'drv.interaction.in_path_ahead']
    d3: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    d4: atoms ['ru.aggregate=DEF-NRS-484A-030::bus'], derived []
    d5: atoms ['rel.occupies', 'st.curb_zone'], derived []
    d6: atoms ['ru.aggregate=DEF-NRS-484A-270::taxicab'], derived []
    d7: atoms ['rel.occupies', 'st.curb_zone'], derived []
    d8: atoms ['rel.occupies', 'st.curb_zone'], derived []
    d10: atoms ['ru.aggregate=DEF-NRS-484A-160::passenger_vehicle'], derived []
    d11: atoms ['rel.occupies', 'st.curb_zone'], derived ['drv.motion.at_rest']
    d12: atoms ['sig.door_open'], derived ['drv.motion.at_rest']
    d14: atoms ['sig.door_open'], derived []
    d15: atoms ['rel.surface_gap'], derived ['drv.interaction.in_path_ahead']
    d16: atoms ['ru.aggregate=DEF-NRS-484A-030::bus', 'ru.aggregate=DEF-NRS-484A-270::taxicab'], derived []
    d17: atoms ['rel.occupies', 'st.curb_zone'], derived []

  How each is written:
    d1, d3: the binder s, class `ru_aggregate s DEF-NRS-484A-320::vehicle`; ru.subject is the
      grounding of s (the ego), written as `ru_subject s` in the class.
    d4–d8 (applicability): some curb zone z (`existsRegion curb_zone`) that s occupies
      (`rel_occupies s z`) is of kind bus_stop with s not of the bus aggregate, or of kind
      taxicab_stand with s not of the taxicab aggregate (`selection z`).
    d2 (obligation): for every curb zone z so selected (the record's "read for each"), s is not at
      rest (`drv_motion_at_rest s p.halt_speed_tolerance`), or one of the exceptions holds:
      (i) the defined word stop's exceptions (DEF-NRS-484A-260): a road user b ≠ s in s's path
      ahead (`drv_interaction_in_path_ahead s b`) with `rel_surface_gap s b ≤ p.queue_standstill_gap`;
      a road user b ≠ s whose centre approaches s's within p.conflict_horizon
      (`prim_closest_approach_within`) at a closest-approach centre distance below
      p.conflict_clearance (`prim_closest_approach_distance`); a police officer's stop direction, a
      stop sign, a traffic signal head showing circular_red, flashing_red or a red_arrow, or a
      railway signal or gate with lights flashing or gate lowering or down, each governing
      (`dev_governs`) a travel region (`existsRegion travel_region`) s occupies;
      (ii) d10–d17 (meets_duty, beside the duty): s of the passenger-vehicle aggregate, a door of s
      open at some observation of the window of p.door_open_passenger_time behind (`onceWithin`),
      s not at rest throughout that window (`not holdsFor`, the d13 standard), and no road user
      b ≠ s of the bus or taxicab aggregate, off z (`not rel_occupies b z`), with s in its path ahead
      (`drv_interaction_in_path_ahead b s`) and `rel_surface_gap b s ≤ p.curb_zone_approach_reach`.
    Choices: the red_arrow indication is written for each arrow direction (left, right, straight,
    u_turn), the record naming red_arrow without a direction; the gap is the surface gap's distance
    (no component), as the record names no component.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_517

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"
def vZ : Arg := .var "z"
def vB : Arg := .var "b"
def vD : Arg := .var "d"
def vR : Arg := .var "r"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pCurbZoneApproachReach : Term := .param "p.curb_zone_approach_reach"
def pDoorOpenPassengerTime : Term := .param "p.door_open_passenger_time"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pQueueStandstillGap : Term := .param "p.queue_standstill_gap"

def zeroMetres : Term := .lit Q.zero .metre

def agg (x : Arg) (id : String) : Formula := .atom "ru_aggregate" [x, .lit id] []

def aggVehicle : String := "DEF-NRS-484A-320::vehicle"
def aggBus : String := "DEF-NRS-484A-030::bus"
def aggTaxicab : String := "DEF-NRS-484A-270::taxicab"
def aggPassengerVehicle : String := "DEF-NRS-484A-160::passenger_vehicle"

def atRest (x : Arg) : Formula := .derived "drv_motion_at_rest" [x] [pHaltSpeedTolerance]
def inPathAhead (a b : Arg) : Formula := .derived "drv_interaction_in_path_ahead" [a, b] []
def gap (a b : Arg) : Term := .measure "rel_surface_gap" [a, b]

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle; s is the ego (ru.subject). -/
def clsS : Formula := .and (.atom "ru_subject" [vS] []) (agg vS aggVehicle)

/-- d4–d8: the curb zone z s occupies is a bus stop and s is no bus, or a taxicab stand and s is
    no taxicab. -/
def selection : Formula :=
  .and (.atom "rel_occupies" [vS, vZ] [])
    (.or (.and (.atom "st_curb_zone_kind" [vZ, .lit "bus_stop"] []) (.not (agg vS aggBus)))
         (.and (.atom "st_curb_zone_kind" [vZ, .lit "taxicab_stand"] []) (.not (agg vS aggTaxicab))))

/-- Applicability: d4 (condition): other than a bus; d5 (trigger): in a bus stop,; d6 (condition): or a taxicab; d7 (trigger): in a taxicab stand,; d8 (condition): when such stop or stand has been officially designated and appropriately signed,; d15 (condition): when such stopping does not interfere with; d16 (condition): any bus or taxicab; d17 (condition): waiting to enter or about to enter such zone. -/
def applicability : Formula := .existsRegion (.lit "curb_zone") "z" selection

/-- A device `d` governs a travel region s occupies. -/
def governsOccupied : Formula :=
  .existsRegion (.lit "travel_region") "r"
    (.and (.atom "dev_governs" [vD, vR] []) (.atom "rel_occupies" [vS, vR] []))

/-- (i) The exceptions of the defined word stop (DEF-NRS-484A-260). -/
def avoidConflict : Formula :=
  .or
    (.existsUser "b"
      (.and (.not (.same vB vS))
        (.and (inPathAhead vS vB) (.cmp (gap vS vB) .le pQueueStandstillGap))))
    (.existsUser "b"
      (.and (.not (.same vB vS))
        (.and (.derived "prim_closest_approach_within" [vS, vB] [pConflictHorizon])
              (.cmp (.quantity "prim_closest_approach_distance" [vS, vB] [pConflictHorizon]) .lt
                pConflictClearance))))

def signalRed : Formula :=
  .or (.atom "dev_traffic_signal_shows" [vD, .lit "circular_red"] [])
  (.or (.atom "dev_traffic_signal_shows" [vD, .lit "flashing_red"] [])
  (.or (.atom "dev_traffic_signal_shows" [vD, .lit "red_arrow(left)"] [])
  (.or (.atom "dev_traffic_signal_shows" [vD, .lit "red_arrow(right)"] [])
  (.or (.atom "dev_traffic_signal_shows" [vD, .lit "red_arrow(straight)"] [])
       (.atom "dev_traffic_signal_shows" [vD, .lit "red_arrow(u_turn)"] [])))))

def railActive : Formula :=
  .or (.atom "dev_railway_signal_or_gate_lights" [vD, .lit "flashing"] [])
  (.or (.atom "dev_railway_signal_or_gate_gate" [vD, .lit "lowering"] [])
       (.atom "dev_railway_signal_or_gate_gate" [vD, .lit "down"] []))

def deviceDirected : Formula :=
  .or (.existsDevice (.lit "human_direction") "d"
        (.and (.and (.atom "dev_human_direction_role" [vD, .lit "police_officer"] [])
                    (.atom "dev_human_direction_indication" [vD, .lit "stop"] []))
              governsOccupied))
  (.or (.existsDevice (.lit "stop_sign") "d" governsOccupied)
  (.or (.existsDevice (.lit "traffic_signal") "d" (.and signalRed governsOccupied))
       (.existsDevice (.lit "railway_signal_or_gate") "d" (.and railActive governsOccupied))))

/-- (ii) d10–d17: an expeditious passenger loading halt of a passenger vehicle that interferes
    with no bus or taxicab waiting or about to enter the zone z. -/
def passengerLoading : Formula :=
  .and (agg vS aggPassengerVehicle)
  (.and (.onceWithin .time pDoorOpenPassengerTime "s" (.atom "sig_door_open" [vS] []))
  (.and (.not (.holdsFor .time pDoorOpenPassengerTime "s" (atRest vS)))
        (.not (.existsUser "b"
          (.and (.not (.same vB vS))
          (.and (.or (agg vB aggBus) (agg vB aggTaxicab))
          (.and (.not (.atom "rel_occupies" [vB, vZ] []))
          (.and (inPathAhead vB vS)
                (.cmp (gap vB vS) .le pCurbZoneApproachReach)))))))))

/-- Obligation: d2 (obligation): shall not stop, stand or park; d10 (exception, meets_duty: beside the duty): the driver of a passenger vehicle; d11 (exception, meets_duty: beside the duty): may temporarily stop there; d12 (exception, meets_duty: beside the duty): and for the purpose of and while actually engaged in; d13 (standard): expeditiously; d14 (exception, meets_duty: beside the duty): loading or unloading of passengers -/
def obligation : Formula :=
  .forallRegion (.lit "curb_zone") "z"
    (.implies selection
      (.or (.not (atRest vS))
        (.or avoidConflict
          (.or deviceDirected passengerLoading))))

def rule : Rule :=
  { id := "NRS_484B_517"
    laws := ["NRS-484B-517"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    purposes := [.standingOrParking]
    assumptions := []
    intentions := []
    facts := []
    operationalizations :=
      [ { standard := "expeditiously"
          concepts := ["drv.motion.at_rest", "kin.time", "sig.door_open"]
          params := ["p.door_open_passenger_time"]
          convention := "passenger boarding and alighting time with belongings: a halt with a door open counts as expeditious loading or unloading of passengers until s has been at rest throughout a window of length p.door_open_passenger_time"
          surrogate := false } ]
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_517
