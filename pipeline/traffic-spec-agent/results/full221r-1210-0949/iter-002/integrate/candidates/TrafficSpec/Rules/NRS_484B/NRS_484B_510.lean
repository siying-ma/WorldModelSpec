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

  How each span is written:
    b1  `ru_subject s` in the applicability.
    b3  binder class `ru_aggregate s DEF-NRS-484A-320::vehicle`.
    b5  applicability: some curb_zone z with `rel_occupies s z` and kind restricted_parking.
    b2  obligation: `not (drv.motion.at_rest s)` at p.halt_speed_tolerance, or the defined word's own
        exceptions (DEF-NRS-484A-260), each a meets_duty disjunct: a road user o ≠ s in s's path ahead
        (drv.interaction.in_path_ahead s o) with rel.surface_gap ≤ p.queue_standstill_gap; a road user
        o ≠ s whose centre approaches s's within p.conflict_horizon to below p.conflict_clearance
        (prim.closest_approach_within / _distance); or, governing a travel region s's footprint
        overlaps, a police officer's (role police_officer) stop direction, a stop sign, a signal head
        showing circular_red, flashing_red or a red_arrow of any direction, or a railway signal or
        gate with lights flashing or gate lowering or down.
    b6  meets_duty: some parking_restricted zone sign governing a travel region s overlaps, whose
        conditions hold for s (prim.conditions_hold d s).
    b8–b10 meets_duty: `ru_aggregate s DEF-NRS-484A-160::passenger_vehicle`, a door of s open at some
        observation of the window p.door_open_passenger_time behind (`onceWithin .time`), and not at
        rest at every observation of that window (`not holdsFor .time … at_rest`); b9's "in such
        zone" is the applicability's zone.
    b11–b14 the loading exception requires that no vehicle v ≠ s (class DEF-NRS-484A-320::vehicle)
        interferes: v off every restricted_parking curb zone s's footprint overlaps (the
        applicability's selection repeated, rule 3c), the conditions of such a zone sign (one
        governing a travel region s overlaps) holding for v, and s in v's path ahead
        (drv.interaction.in_path_ahead v s) with rel.surface_gap v s ≤ p.curb_zone_approach_reach.
    b4  residue (the node's).
  No choice beyond the record's own readings was needed: no narrowing is declared.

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

def vehicleAgg : Arg := .lit "DEF-NRS-484A-320::vehicle"
def passengerVehicleAgg : Arg := .lit "DEF-NRS-484A-160::passenger_vehicle"

/-- drv.motion.at_rest of a road user, at the halt tolerance. -/
def atRest (x : String) : Formula :=
  .derived "drv_motion_at_rest" [.var x] [pHaltSpeedTolerance]

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle (b3) -/
def clsS : Formula := .atom "ru_aggregate" [vS, vehicleAgg] []

/-- b5: s's footprint overlaps a curb zone of kind restricted_parking (rel.occupies, st.curb_zone). -/
def onRestrictedZone : Formula :=
  .existsRegion (.lit "curb_zone") "z"
    (.and (.atom "rel_occupies" [vS, .var "z"] [])
          (.atom "st_curb_zone_kind" [.var "z", .lit "restricted_parking"] []))

/-- Applicability: b1 (s is the judged road user) and b5 (on a restricted parking zone). -/
def applicability : Formula :=
  .and (.atom "ru_subject" [vS] []) onRestrictedZone

/-- b2, "stop" (DEF-NRS-484A-260), its exception "to avoid conflict with other traffic": a road user
    in s's path ahead within the queue standstill gap. -/
def excQueue : Formula :=
  .existsUser "o"
    (.and (.not (.same (.var "o") vS))
      (.and (.derived "drv_interaction_in_path_ahead" [vS, .var "o"] [])
            (.cmp (.measure "rel_surface_gap" [vS, .var "o"]) .le pQueueStandstillGap)))

/-- b2, "to avoid conflict with other traffic": another road user approaching s within the conflict
    horizon to below the conflict clearance. -/
def excConflict : Formula :=
  .existsUser "o"
    (.and (.not (.same (.var "o") vS))
      (.and (.derived "prim_closest_approach_within" [.var "o", vS] [pConflictHorizon])
            (.cmp (.quantity "prim_closest_approach_distance" [.var "o", vS] [pConflictHorizon])
                  .lt pConflictClearance)))

/-- b2, "in compliance with the directions of a police officer or official traffic-control device":
    a device of these kinds, directing a halt, governing a travel region s's footprint overlaps. -/
def excDirected : Formula :=
  .existsRegion (.lit "travel_region") "r"
    (.and (.atom "rel_occupies" [vS, .var "r"] [])
      (.or
        (.existsDevice (.lit "human_direction") "d"
          (.and (.atom "dev_governs" [.var "d", .var "r"] [])
            (.and (.atom "dev_human_direction_role" [.var "d", .lit "police_officer"] [])
                  (.atom "dev_human_direction_indication" [.var "d", .lit "stop"] []))))
      (.or
        (.existsDevice (.lit "stop_sign") "d"
          (.atom "dev_governs" [.var "d", .var "r"] []))
      (.or
        (.existsDevice (.lit "traffic_signal") "d"
          (.and (.atom "dev_governs" [.var "d", .var "r"] [])
            (.or (.atom "dev_traffic_signal_shows" [.var "d", .lit "circular_red"] [])
            (.or (.atom "dev_traffic_signal_shows" [.var "d", .lit "flashing_red"] [])
            (.or (.atom "dev_traffic_signal_shows" [.var "d", .lit "red_arrow(left)"] [])
            (.or (.atom "dev_traffic_signal_shows" [.var "d", .lit "red_arrow(right)"] [])
            (.or (.atom "dev_traffic_signal_shows" [.var "d", .lit "red_arrow(straight)"] [])
                 (.atom "dev_traffic_signal_shows" [.var "d", .lit "red_arrow(u_turn)"] []))))))))
        (.existsDevice (.lit "railway_signal_or_gate") "d"
          (.and (.atom "dev_governs" [.var "d", .var "r"] [])
            (.or (.atom "dev_railway_signal_or_gate_lights" [.var "d", .lit "flashing"] [])
            (.or (.atom "dev_railway_signal_or_gate_gate" [.var "d", .lit "lowering"] [])
                 (.atom "dev_railway_signal_or_gate_gate" [.var "d", .lit "down"] [])))))))))

/-- The parking_restricted zone signs governing a travel region s's footprint overlaps, whose
    structured conditions hold for road user `x` (b6 with x = s; b14 with x = the waiting vehicle). -/
def zoneConditionsHoldFor (x : String) : Formula :=
  .existsRegion (.lit "travel_region") "r"
    (.and (.atom "rel_occupies" [vS, .var "r"] [])
      (.existsDevice (.lit "zone_sign") "d"
        (.and (.atom "dev_governs" [.var "d", .var "r"] [])
          (.and (.atom "dev_zone_sign_kind" [.var "d", .lit "parking_restricted"] [])
                (.derived "prim_conditions_hold" [.var "d", .var x] [])))))

/-- b6: parking for the purpose to which the zone is restricted. -/
def excPurpose : Formula := zoneConditionsHoldFor "s"

/-- b11–b14: a vehicle v other than s, off the restricted parking zone s is on, for which the zone
    sign's conditions hold, has s in its path ahead within the approach reach. -/
def interferes : Formula :=
  .existsUser "v"
    (.and (.not (.same (.var "v") vS))
    (.and (.atom "ru_aggregate" [.var "v", vehicleAgg] [])
    (.and (.forallRegion (.lit "curb_zone") "z"
            (.implies
              (.and (.atom "rel_occupies" [vS, .var "z"] [])
                    (.atom "st_curb_zone_kind" [.var "z", .lit "restricted_parking"] []))
              (.not (.atom "rel_occupies" [.var "v", .var "z"] []))))
    (.and (zoneConditionsHoldFor "v")
    (.and (.derived "drv_interaction_in_path_ahead" [.var "v", vS] [])
          (.cmp (.measure "rel_surface_gap" [.var "v", vS]) .le pCurbZoneApproachReach))))))

/-- b8–b10 with b11–b14: a passenger vehicle stopping temporarily while loading or unloading
    passengers, not interfering with a vehicle waiting to enter the zone. -/
def excLoading : Formula :=
  .and (.atom "ru_aggregate" [vS, passengerVehicleAgg] [])
  (.and (.onceWithin .time pDoorOpenPassengerTime "s" (.atom "sig_door_open" [vS] []))
  (.and (.not (.holdsFor .time pDoorOpenPassengerTime "s" (atRest "s")))
        (.not interferes)))

/-- Obligation: b2 (s not at rest), or one of the meets_duty exceptions: the defined word's own
    exceptions (b2), the zone's purpose (b6), passenger loading (b8–b10, b11–b14). -/
def obligation : Formula :=
  .or (.not (atRest "s"))
  (.or excQueue
  (.or excConflict
  (.or excDirected
  (.or excPurpose excLoading))))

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
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_510
