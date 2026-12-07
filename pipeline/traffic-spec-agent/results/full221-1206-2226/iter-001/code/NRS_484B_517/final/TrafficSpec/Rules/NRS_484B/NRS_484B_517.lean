/-
  NRS_484B_517 — NRS-484B-517

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    v1 (subject): A person
    v2 (obligation): shall not stop, stand or park a vehicle
    v3 (exception): other than a bus
    v4 (condition): in a bus stop
    v5 (exception): or a taxicab
    v6 (condition): in a taxicab stand
    v7 (condition): when such stop or stand has been officially designated and appropriately signed
    v8 (exception): except that the driver of a passenger vehicle may
    v9 (standard): temporarily
    v10 (exception): stop there
    v11 (boilerplate): and
    v12 (exception): for the purpose of and while actually engaged in
    v13 (standard): expeditiously
    v14 (exception): loading or unloading of passengers
    v15 (standard): when such stopping does not interfere with
    v16 (exception): any bus or taxicab
    v17 (exception): waiting to enter or about to enter such zone

  Elements (span → atoms, derived):
    v1: atoms ['ru.subject'], derived []
    v2: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle', 'ru.aggregate=DEF-NRS-484A-285::traffic', 'rel.surface_gap', 'prim.closest_approach_within', 'prim.closest_approach_distance', 'dev.human_direction', 'dev.governs', 'rel.occupies', 'st.travel_region', 'st.intersection', 'dev.stop_sign', 'dev.traffic_signal', 'dev.railway_signal_or_gate'], derived ['drv.motion.at_rest', 'drv.interaction.in_path_ahead', 'drv.position.halted_short_of_entrance_mark']
    v3: atoms ['ru.aggregate=DEF-NRS-484A-030::bus'], derived []
    v4: atoms ['rel.occupies', 'st.curb_zone'], derived []
    v5: atoms ['ru.aggregate=DEF-NRS-484A-270::taxicab'], derived []
    v6: atoms ['rel.occupies', 'st.curb_zone'], derived []
    v7: atoms ['st.curb_zone', 'rel.occupies'], derived []
    v8: atoms ['ru.aggregate=DEF-NRS-484A-160::passenger_vehicle'], derived []
    v10: atoms ['rel.occupies', 'st.curb_zone'], derived ['drv.motion.at_rest']
    v12: atoms ['sig.door_open'], derived []
    v14: atoms ['sig.door_open'], derived []
    v16: atoms ['ru.aggregate=DEF-NRS-484A-030::bus', 'ru.aggregate=DEF-NRS-484A-270::taxicab'], derived []
    v17: atoms ['rel.surface_gap', 'rel.occupies', 'st.curb_zone'], derived ['drv.interaction.in_path_ahead']

  How each span is written:
    v1: `ru_subject s` in the applicability.
    v3–v7: the applicability's curb zone z (`selectedZone`): a recorded curb zone (designation and
      signing read through its presence) that s's footprint overlaps, of kind bus_stop with s not
      of the bus aggregate, or of kind taxicab_stand with s not of the taxicab aggregate. The
      lifts_duty exceptions v3/v5 speak of the zone the person stops in (a bus is excepted in a
      bus stop only), so they are part of the selection and are carried, as written, wherever the
      zone is bound again.
    v2: the duty is `¬ drv.motion.at_rest s`, or the exception the definition of 'stop' carries:
      a road user of traffic in s's path ahead at most p.queue_standstill_gap away, or closing on
      s within p.conflict_horizon to a centre distance below p.conflict_clearance; a police
      officer's stop direction governing a travel region s occupies; s halted at the stopping
      place of a carrier c into an intersection x (concept), where a stop sign, or a signal head
      showing circular_red, red_arrow of any direction or flashing_red, governs c (`rel_occupies
      s c` is stated beside the concept call, which itself requires it); a railway signal or gate
      governing a travel region s occupies with lights flashing or the gate lowering or down.
    v8–v17 (meets_duty, beside the duty): s of the passenger_vehicle aggregate, at rest, on the
      selected zone bound again, a door open (`sig_door_open s`, any side), sinceRise of at rest
      at most p.passenger_loading_stop_time (v9), sinceRise of the door open at most
      p.door_open_passenger_time (v13), and no bus or taxicab other than s with s in its path
      ahead at a body gap at most p.loading_zone_approach_reach (v15–v17).
    Case `passenger_loading_stop` (permits): `when` is the passenger exception, `shown` is s at rest.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_517

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pDoorOpenPassengerTime : Term := .param "p.door_open_passenger_time"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pLoadingZoneApproachReach : Term := .param "p.loading_zone_approach_reach"
def pPassengerLoadingStopTime : Term := .param "p.passenger_loading_stop_time"
def pQueueStandstillGap : Term := .param "p.queue_standstill_gap"
def pStopPointTolerance : Term := .param "p.stop_point_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-- Membership of road user `x` in an admitted aggregate. -/
def agg (x : String) (id : String) : Formula := .atom "ru_aggregate" [.var x, .lit id] []

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := agg "s" "DEF-NRS-484A-320::vehicle"

/-- v4/v6/v7 with v3/v5: the curb zone `z` (a recorded, hence designated and signed, curb zone)
    that `s`'s footprint overlaps, of kind bus_stop where `s` is not a bus, or of kind
    taxicab_stand where `s` is not a taxicab. Written again wherever the zone is bound. -/
def selectedZone (z : String) : Formula :=
  .and (.atom "st_curb_zone" [.var z] [])
    (.and (.atom "rel_occupies" [vS, .var z] [])
      (.or
        (.and (.atom "st_curb_zone_kind" [.var z, .lit "bus_stop"] [])
              (.not (agg "s" "DEF-NRS-484A-030::bus")))
        (.and (.atom "st_curb_zone_kind" [.var z, .lit "taxicab_stand"] [])
              (.not (agg "s" "DEF-NRS-484A-270::taxicab")))))

/-- Applicability: v1 (subject); v3 (exception, lifts_duty: negated): other than a bus; v4 (condition): in a bus stop; v5 (exception, lifts_duty: negated): or a taxicab; v6 (condition): in a taxicab stand; v7 (condition): when such stop or stand has been officially designated and appropriately signed -/
def applicability : Formula :=
  .and (.atom "ru_subject" [vS] [])
    (.existsRegion (.lit "curb_zone") "z" (selectedZone "z"))

/-- v2: s at rest (DEF-NRS-484A-260 'any halting'). -/
def atRest : Formula := .derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]

/-- v2, exception of 'stop' — conflict with other traffic: a road user of traffic in s's path ahead
    at the standstill gap, or approaching s to a closest approach below the conflict clearance. -/
def conflictWithTraffic : Formula :=
  .existsUser "u"
    (.and (.not (.same (.var "u") vS))
      (.and (agg "u" "DEF-NRS-484A-285::traffic")
        (.or
          (.and (.derived "drv_interaction_in_path_ahead" [vS, .var "u"] [])
                (.cmp (.measure "rel_surface_gap" [vS, .var "u"]) .le pQueueStandstillGap))
          (.and (.derived "prim_closest_approach_within" [vS, .var "u"] [pConflictHorizon])
                (.cmp (.quantity "prim_closest_approach_distance" [vS, .var "u"] [pConflictHorizon])
                      .lt pConflictClearance)))))

/-- v2, exception of 'stop' — a police officer's stop direction governing a travel region s occupies. -/
def policeDirection : Formula :=
  .existsRegion (.lit "travel_region") "r"
    (.and (.atom "rel_occupies" [vS, .var "r"] [])
      (.existsDevice (.lit "human_direction") "d"
        (.and (.atom "dev_governs" [.var "d", .var "r"] [])
          (.and (.atom "dev_human_direction_role" [.var "d", .lit "police_officer"] [])
                (.atom "dev_human_direction_indication" [.var "d", .lit "stop"] [])))))

/-- A traffic signal head displaying a stop indication: circular red, a red arrow of any direction,
    or flashing red. -/
def signalShowsStop (g : String) : Formula :=
  let shows (i : String) : Formula := .atom "dev_traffic_signal_shows" [.var g, .lit i] []
  .or (shows "circular_red")
    (.or (shows "red_arrow(left)")
      (.or (shows "red_arrow(right)")
        (.or (shows "red_arrow(straight)")
          (.or (shows "red_arrow(u_turn)") (shows "flashing_red")))))

/-- v2, exception of 'stop' — s at rest at the stopping place of its approach carrier `c` into an
    intersection `x`, where a stop sign or a signal head showing a stop indication governs `c`. -/
def deviceStop : Formula :=
  .existsRegion (.lit "travel_region") "c"
    (.and (.atom "rel_occupies" [vS, .var "c"] [])
      (.existsRegion (.lit "intersection") "x"
        (.and (.derived "drv_position_halted_short_of_entrance_mark" [vS, .var "c", .var "x"]
                [pHaltSpeedTolerance, pStopPointTolerance])
          (.or
            (.existsDevice (.lit "stop_sign") "g" (.atom "dev_governs" [.var "g", .var "c"] []))
            (.existsDevice (.lit "traffic_signal") "g"
              (.and (.atom "dev_governs" [.var "g", .var "c"] []) (signalShowsStop "g")))))))

/-- v2, exception of 'stop' — a railway signal or gate governing a travel region s occupies shows a
    stop: lights flashing, or a gate lowering or down. -/
def railwayStop : Formula :=
  .existsRegion (.lit "travel_region") "r"
    (.and (.atom "rel_occupies" [vS, .var "r"] [])
      (.existsDevice (.lit "railway_signal_or_gate") "g"
        (.and (.atom "dev_governs" [.var "g", .var "r"] [])
          (.or (.atom "dev_railway_signal_or_gate_lights" [.var "g", .lit "flashing"] [])
            (.or (.atom "dev_railway_signal_or_gate_gate" [.var "g", .lit "lowering"] [])
                 (.atom "dev_railway_signal_or_gate_gate" [.var "g", .lit "down"] []))))))

/-- v2: the exceptions the definition of 'stop' carries. -/
def stopException : Formula :=
  .or conflictWithTraffic (.or policeDirection (.or deviceStop railwayStop))

/-- v12/v14: a door of s open. -/
def doorOpen : Formula := .atom "sig_door_open" [vS] []

/-- v15–v17: a bus or taxicab, other than s, with s in its path ahead within the approach reach. -/
def busOrTaxiWaiting : Formula :=
  .existsUser "v"
    (.and (.not (.same (.var "v") vS))
      (.and (.or (agg "v" "DEF-NRS-484A-030::bus") (agg "v" "DEF-NRS-484A-270::taxicab"))
        (.and (.derived "drv_interaction_in_path_ahead" [.var "v", vS] [])
              (.cmp (.measure "rel_surface_gap" [.var "v", vS]) .le pLoadingZoneApproachReach))))

/-- v8–v17: the passenger exception (meets the duty). -/
def passengerException : Formula :=
  .and (agg "s" "DEF-NRS-484A-160::passenger_vehicle")
    (.and atRest
      (.and (.existsRegion (.lit "curb_zone") "z" (selectedZone "z"))
        (.and doorOpen
          (.and (.cmp (.sinceRise atRest) .le pPassengerLoadingStopTime)
            (.and (.cmp (.sinceRise doorOpen) .le pDoorOpenPassengerTime)
                  (.not busOrTaxiWaiting))))))

/-- Obligation: v2 (obligation): shall not stop, stand or park a vehicle; v8 (exception, meets_duty: beside the duty): except that the driver of a passenger vehicle may; v9 (standard): temporarily; v10 (exception, meets_duty: beside the duty): stop there; v12 (exception, meets_duty: beside the duty): for the purpose of and while actually engaged in; v13 (standard): expeditiously; v14 (exception, meets_duty: beside the duty): loading or unloading of passengers; v15 (standard): when such stopping does not interfere with; v16 (exception, meets_duty: beside the duty): any bus or taxicab; v17 (exception, meets_duty: beside the duty): waiting to enter or about to enter such zone -/
def obligation : Formula :=
  .or (.not atRest) (.or stopException passengerException)

def rule : Rule :=
  { id := "NRS_484B_517"
    laws := ["NRS-484B-517"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    cases :=
      [ { name := "passenger_loading_stop"
          kind := .permits
          shown := atRest
          when := passengerException } ]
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
      , { standard := "expeditiously"
          concepts := ["kin.time", "sig.door_open"]
          params := ["p.door_open_passenger_time"]
          convention := "the loading or unloading is expeditious while the time since a door of s last opened (Term.sinceRise of sig.door_open, on kin.time) is at most p.door_open_passenger_time, the time a passenger needs to board or alight with belongings"
          surrogate := false }
      , { standard := "does not interfere with"
          concepts := ["drv.interaction.in_path_ahead", "rel.surface_gap"]
          params := ["p.loading_zone_approach_reach"]
          convention := "the halt interferes with a bus or taxicab waiting for the zone where s lies in that road user's path ahead with the gap between their bodies at most p.loading_zone_approach_reach, about two curbside vehicle spaces"
          surrogate := false } ]
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_517
