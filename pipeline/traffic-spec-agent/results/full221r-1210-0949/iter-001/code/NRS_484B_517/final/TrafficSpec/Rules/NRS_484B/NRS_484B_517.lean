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
    d1: ru_subject s, conjoined into the applicability.
    d3: the class of s, ru_aggregate s DEF-NRS-484A-320::vehicle.
    d4–d8: a curb zone z s occupies, of kind bus_stop with s no bus, or taxicab_stand with s no
      taxicab (`selected`); the applicability is some such z.
    d2: on every selected z (the duty read for each zone), s is not at rest (drv.motion.at_rest,
      p.halt_speed_tolerance), or one of the exceptions of the defined word "stop" holds
      (`stopWordExceptions`: a road user in s's path ahead within p.queue_standstill_gap; one
      approaching within p.conflict_horizon below p.conflict_clearance; a police officer's stop
      direction, a stop sign, a red / red-arrow / flashing-red head, or a flashing or lowering/down
      railway signal or gate governing a travel region s overlaps).
    d10–d17 (meets_duty, beside the duty): s of DEF-NRS-484A-160::passenger_vehicle, a door of s
      open at some observation of the p.door_open_passenger_time window behind, s not at rest at
      every observation of it (d13), and no other road user b of the bus or taxicab aggregate, off z,
      with s in its path ahead within p.curb_zone_approach_reach of surface gap.
    Choices: the red arrow is read in all four arrow directions.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_517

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

def vZ : Arg := .var "z"

def agg (x : Arg) (id : String) : Formula := .atom "ru_aggregate" [x, .lit id] []

def atRest (x : Arg) : Formula := .derived "drv_motion_at_rest" [x] [pHaltSpeedTolerance]

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := agg vS "DEF-NRS-484A-320::vehicle"

/-- d5/d7/d8 with d4/d6: s's footprint on curb zone `z` of kind bus_stop where s is no bus, or of
    kind taxicab_stand where s is no taxicab. -/
def selected : Formula :=
  .and (.atom "rel_occupies" [vS, vZ] [])
    (.or (.and (.atom "st_curb_zone_kind" [vZ, .lit "bus_stop"] [])
               (.not (agg vS "DEF-NRS-484A-030::bus")))
         (.and (.atom "st_curb_zone_kind" [vZ, .lit "taxicab_stand"] [])
               (.not (agg vS "DEF-NRS-484A-270::taxicab"))))

/-- Applicability: some selected curb zone. -/
def applicability : Formula :=
  .and (.atom "ru_subject" [vS] []) (.existsRegion (.lit "curb_zone") "z" selected)

/-- A device `d` governing a travel region s overlaps. -/
def governsMine : Formula :=
  .existsRegion (.lit "travel_region") "r"
    (.and (.atom "dev_governs" [.var "d", .var "r"] []) (.atom "rel_occupies" [vS, .var "r"] []))

/-- d2, the exceptions of the defined word "stop" (DEF-NRS-484A-260). -/
def stopWordExceptions : Formula :=
  -- avoiding conflict with other traffic: a road user in s's path ahead within the standstill gap
  .or (.existsUser "o"
        (.and (.not (.same (.var "o") vS))
          (.and (.derived "drv_interaction_in_path_ahead" [vS, .var "o"] [])
                (.cmp (.measure "rel_surface_gap" [vS, .var "o"]) .le pQueueStandstillGap))))
  -- or one approaching s within the conflict horizon below the conflict clearance
  (.or (.existsUser "o"
        (.and (.not (.same (.var "o") vS))
          (.and (.derived "prim_closest_approach_within" [vS, .var "o"] [pConflictHorizon])
                (.cmp (.quantity "prim_closest_approach_distance" [vS, .var "o"] [pConflictHorizon])
                  .lt pConflictClearance))))
  -- compliance with a police officer's stop direction
  (.or (.existsDevice (.lit "human_direction") "d"
        (.and (.atom "dev_human_direction_role" [.var "d", .lit "police_officer"] [])
          (.and (.atom "dev_human_direction_indication" [.var "d", .lit "stop"] []) governsMine)))
  -- a stop sign
  (.or (.existsDevice (.lit "stop_sign") "d" governsMine)
  -- a red, red-arrow or flashing-red signal head
  (.or (.existsDevice (.lit "traffic_signal") "d"
        (.and (.or (.atom "dev_traffic_signal_shows" [.var "d", .lit "circular_red"] [])
               (.or (.atom "dev_traffic_signal_shows" [.var "d", .lit "flashing_red"] [])
               (.or (.atom "dev_traffic_signal_shows" [.var "d", .lit "red_arrow(left)"] [])
               (.or (.atom "dev_traffic_signal_shows" [.var "d", .lit "red_arrow(right)"] [])
               (.or (.atom "dev_traffic_signal_shows" [.var "d", .lit "red_arrow(straight)"] [])
                    (.atom "dev_traffic_signal_shows" [.var "d", .lit "red_arrow(u_turn)"] []))))))
              governsMine))
  -- an active railway signal or gate
       (.existsDevice (.lit "railway_signal_or_gate") "d"
        (.and (.or (.atom "dev_railway_signal_or_gate_lights" [.var "d", .lit "flashing"] [])
               (.or (.atom "dev_railway_signal_or_gate_gate" [.var "d", .lit "lowering"] [])
                    (.atom "dev_railway_signal_or_gate_gate" [.var "d", .lit "down"] [])))
              governsMine))))))

/-- d10–d17: passenger loading by a passenger vehicle, a door open within the passenger time behind,
    s not at rest throughout that window (d13), and no bus or taxicab off zone `z` having s in its
    path ahead within the approach reach. -/
def passengerLoading : Formula :=
  .and (agg vS "DEF-NRS-484A-160::passenger_vehicle")
  (.and (.onceWithin .time pDoorOpenPassengerTime "s" (.atom "sig_door_open" [vS] []))
  (.and (.not (.holdsFor .time pDoorOpenPassengerTime "s" (atRest vS)))
        (.not (.existsUser "b"
          (.and (.not (.same (.var "b") vS))
          (.and (.or (agg (.var "b") "DEF-NRS-484A-030::bus") (agg (.var "b") "DEF-NRS-484A-270::taxicab"))
          (.and (.not (.atom "rel_occupies" [.var "b", vZ] []))
          (.and (.derived "drv_interaction_in_path_ahead" [.var "b", vS] [])
                (.cmp (.measure "rel_surface_gap" [.var "b", vS]) .le pCurbZoneApproachReach)))))))))

/-- Obligation: on every selected curb zone, s is not at rest, unless a stop-word exception or the
    passenger-loading exception (read for that zone) holds. -/
def obligation : Formula :=
  .forallRegion (.lit "curb_zone") "z"
    (.implies selected
      (.or (.not (atRest vS)) (.or stopWordExceptions passengerLoading)))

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
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_517
