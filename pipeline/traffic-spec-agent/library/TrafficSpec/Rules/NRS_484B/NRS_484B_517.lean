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
    v1: ru_subject s, conjoined in the applicability; s's class is DEF-NRS-484A-320::vehicle.
    v3–v7: some curb_zone z that s occupies, of kind bus_stop with s not of DEF-NRS-484A-030::bus,
      or of kind taxicab_stand with s not of DEF-NRS-484A-270::taxicab (`zoneSelected`); the
      designation and signing are the zone's presence as a recorded curb zone.
    v2: the duty is `not (drv.motion.at_rest s)`, beside the exception the definition of 'stop'
      carries (`stopException`): (a) a traffic road user u ≠ s in s's path ahead with body gap
      ≤ p.queue_standstill_gap, or closing on s within p.conflict_horizon to a centre distance
      < p.conflict_clearance; (b) a police officer's stop direction governing a travel region s
      occupies; s halted short of the entrance mark of a carrier c into an intersection x where a
      stop sign or a red / red-arrow (every direction) / flashing-red signal head governs c; a
      railway signal or gate governing a travel region s occupies with lights flashing or gate
      lowering or down.
    The obligation re-selects the zone with the applicability's whole selection (rule 3c): for
      every curb zone w s occupies of kind bus_stop with s no bus, or taxicab_stand with s no
      taxicab, the duty and its exceptions hold; the duty and the passenger exception's 'stop
      there' are thereby read at that same zone w.
    v8–v17 (meets_duty, beside the duty): s of DEF-NRS-484A-160::passenger_vehicle, at rest (on
      the selected zone w, the 'there' of v10), a door open, the time
      since at_rest rose ≤ p.passenger_loading_stop_time (v9), the time since the door opened
      ≤ p.door_open_passenger_time (v13), and no bus or taxicab v ≠ s with s in its path ahead at a
      body gap ≤ p.loading_zone_approach_reach (v15–v17). Both sinceRise terms are read only
      conjoined with the condition they time, so their start exists wherever they decide.
  No choice beyond the record's mapping was made: no narrowing is declared.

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

/-- The admitted aggregates the node claims. -/
def aVehicle : String := "DEF-NRS-484A-320::vehicle"
def aTraffic : String := "DEF-NRS-484A-285::traffic"
def aBus : String := "DEF-NRS-484A-030::bus"
def aTaxicab : String := "DEF-NRS-484A-270::taxicab"
def aPassengerVehicle : String := "DEF-NRS-484A-160::passenger_vehicle"

/-- Membership of road user `x` in the admitted aggregate `id`. -/
def member (x : Arg) (id : String) : Formula := .atom "ru_aggregate" [x, .lit id] []

/-- drv.motion.at_rest of road user `x`, at the halt tolerance. -/
def atRest (x : Arg) : Formula := .derived "drv_motion_at_rest" [x] [pHaltSpeedTolerance]

/-- A door of `s` open (any side). -/
def doorOpen : Formula := .atom "sig_door_open" [vS] []

/-- v4/v6/v7 with v3/v5: the curb zone `z` (a recorded bus_stop or taxicab_stand curb zone) is
    occupied by `s`, and `s` is not of the class the zone serves. -/
def zoneSelected (z : Arg) : Formula :=
  .and (.atom "rel_occupies" [vS, z] [])
    (.or (.and (.atom "st_curb_zone_kind" [z, .lit "bus_stop"] []) (.not (member vS aBus)))
         (.and (.atom "st_curb_zone_kind" [z, .lit "taxicab_stand"] []) (.not (member vS aTaxicab))))

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := member vS aVehicle

/-- Applicability: v1 (subject); v3 (exception, lifts_duty: negated): other than a bus; v4 (condition): in a bus stop; v5 (exception, lifts_duty: negated): or a taxicab; v6 (condition): in a taxicab stand; v7 (condition): when such stop or stand has been officially designated and appropriately signed -/
def applicability : Formula :=
  .and (.atom "ru_subject" [vS] [])
    (.existsRegion (.lit "curb_zone") "z" (zoneSelected (.var "z")))

/-- v2, the exception of 'stop' (DEF-NRS-484A-260), (a) conflict with other traffic: some road user
    u of traffic other than s lies in s's path ahead at most the standstill gap away, or approaches
    s to a closest-approach centre distance below the conflict clearance within the horizon. -/
def conflictWithTraffic : Formula :=
  .existsUser "u"
    (.and (.not (.same (.var "u") vS))
      (.and (member (.var "u") aTraffic)
        (.or
          (.and (.derived "drv_interaction_in_path_ahead" [vS, .var "u"] [])
                (.cmp (.measure "rel_surface_gap" [vS, .var "u"]) .le pQueueStandstillGap))
          (.and (.derived "prim_closest_approach_within" [vS, .var "u"] [pConflictHorizon])
                (.cmp (.quantity "prim_closest_approach_distance" [vS, .var "u"] [pConflictHorizon])
                      .lt pConflictClearance)))))

/-- v2, (b) a police officer's stop direction governing a travel region s's footprint overlaps. -/
def policeDirection : Formula :=
  .existsDevice (.lit "human_direction") "d"
    (.and (.atom "dev_human_direction_role" [.var "d", .lit "police_officer"] [])
      (.and (.atom "dev_human_direction_indication" [.var "d", .lit "stop"] [])
        (.existsRegion (.lit "travel_region") "r"
          (.and (.atom "dev_governs" [.var "d", .var "r"] [])
                (.atom "rel_occupies" [vS, .var "r"] [])))))

/-- The red indications of a signal head that require a stop. -/
def redIndications : List String :=
  ["circular_red", "red_arrow(left)", "red_arrow(right)", "red_arrow(straight)", "red_arrow(u_turn)",
   "flashing_red"]

def showsRed (d : Arg) : Formula :=
  redIndications.foldr (fun i acc => .or (.atom "dev_traffic_signal_shows" [d, .lit i] []) acc) .ff

/-- v2, (b) s at rest at the stopping place of its approach carrier c into an intersection x, where
    a stop sign or a red / flashing-red signal head governs c. -/
def deviceStop : Formula :=
  .existsRegion (.lit "travel_region") "c"
    (.existsRegion (.lit "intersection") "x"
      (.and (.derived "drv_position_halted_short_of_entrance_mark" [vS, .var "c", .var "x"]
                [pHaltSpeedTolerance, pStopPointTolerance])
        (.or
          (.existsDevice (.lit "stop_sign") "g" (.atom "dev_governs" [.var "g", .var "c"] []))
          (.existsDevice (.lit "traffic_signal") "h"
            (.and (.atom "dev_governs" [.var "h", .var "c"] []) (showsRed (.var "h")))))))

/-- v2, (b) a railway signal or gate governing a travel region s's footprint overlaps shows lights
    flashing or a gate lowering or down. -/
def railwayStop : Formula :=
  .existsDevice (.lit "railway_signal_or_gate") "k"
    (.and
      (.existsRegion (.lit "travel_region") "q"
        (.and (.atom "dev_governs" [.var "k", .var "q"] []) (.atom "rel_occupies" [vS, .var "q"] [])))
      (.or (.atom "dev_railway_signal_or_gate_lights" [.var "k", .lit "flashing"] [])
        (.or (.atom "dev_railway_signal_or_gate_gate" [.var "k", .lit "lowering"] [])
             (.atom "dev_railway_signal_or_gate_gate" [.var "k", .lit "down"] []))))

/-- The exception the definition of 'stop' carries. -/
def stopException : Formula :=
  .or conflictWithTraffic (.or policeDirection (.or deviceStop railwayStop))

/-- v16/v17 with v15: some bus or taxicab other than s has s in its path ahead within the approach
    reach (it is waiting to enter or about to enter the zone). -/
def interferes : Formula :=
  .existsUser "v"
    (.and (.not (.same (.var "v") vS))
      (.and (.or (member (.var "v") aBus) (member (.var "v") aTaxicab))
        (.and (.derived "drv_interaction_in_path_ahead" [.var "v", vS] [])
              (.cmp (.measure "rel_surface_gap" [.var "v", vS]) .le pLoadingZoneApproachReach))))

/-- v8–v17: the passenger exception (meets the duty), read inside the duty owed at the selected
    zone `w` (see `obligation`): s stops *there*, on that zone. -/
def passengerException : Formula :=
  .and (member vS aPassengerVehicle)
    (.and (atRest vS)
      (.and doorOpen
        (.and (.cmp (.sinceRise (atRest vS)) .le pPassengerLoadingStopTime)
          (.and (.cmp (.sinceRise doorOpen) .le pDoorOpenPassengerTime)
                (.not interferes)))))

/-- Obligation: v2 (obligation): shall not stop, stand or park a vehicle; v8 (exception, meets_duty: beside the duty): except that the driver of a passenger vehicle may; v9 (standard): temporarily; v10 (exception, meets_duty: beside the duty): stop there; v12 (exception, meets_duty: beside the duty): for the purpose of and while actually engaged in; v13 (standard): expeditiously; v14 (exception, meets_duty: beside the duty): loading or unloading of passengers; v15 (standard): when such stopping does not interfere with; v16 (exception, meets_duty: beside the duty): any bus or taxicab; v17 (exception, meets_duty: beside the duty): waiting to enter or about to enter such zone -/
def obligation : Formula :=
  .forallRegion (.lit "curb_zone") "w"
    (.implies (zoneSelected (.var "w"))
      (.or (.not (atRest vS)) (.or stopException passengerException)))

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
