/-
  NRS_484B_507_1 — NRS-484B-507-1

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    a1 (subject): 1. A person
    a2 (obligation): shall not stop, stand or park
    a3 (subject): a vehicle
    a4 (condition): for any purpose or length of time
    a5 (standard): other than for the expeditious
    a6 (exception): unloading and delivery or pickup and loading
    a7 (exception): of materials
    a8 (condition): in any place marked as a freight curb loading zone
    a9 (condition): during hours when the provisions applicable to such zones are in effect
    b1 (exception): 2. The driver of a vehicle
    b2 (exception): may stop
    b3 (standard): temporarily
    b4 (condition): at a place marked as a freight curb loading zone
    b5 (exception): for the purpose of and while actually engaged in loading or unloading passengers
    b6 (standard): when such stopping does not interfere with
    b7 (condition): any motor vehicle
    b8 (condition): used for the transportation of materials
    b9 (condition): which is waiting to enter or about to enter such zone

  How each span is written:
    a1, a3, b1: the class of s is `ru_subject s ∧ ru_aggregate s DEF-NRS-484A-320::vehicle`.
    a8, b4: `inFreightZone` — some region of kind curb_zone, of curb kind freight_loading, that s's
      footprint overlaps (rel_occupies).
    a9: `hoursInEffect` — every zone_sign of kind parking_restricted, end not set, that governs some
      travel_region s's footprint overlaps, has its conditions hold for s (prim_conditions_hold);
      with no such sign the implication holds for every sign (in effect at all hours).
    a4: residue, nothing written.
    a2: the prohibited halt is `atRest` (drv_motion_at_rest s, p.halt_speed_tolerance); the
      obligation is `¬atRest ∨ (i) ∨ (ii) ∨ (iii)`.
    a6/a7/a5 (i): `fact.carrying_materials_trip s ∧ doorInHalt ∧ sinceRise atRest ≤ p.commercial_loading_dwell_time`.
    "a door open at some observation of the current halt" (`doorInHalt`):
      `since atRest (until atRest (atRest ∧ sig_door_open s))` — at some observation j at or before
      the judged one from which s stayed at rest to the judged one, s stays at rest until an
      observation at rest with a door open (before or after the judged one). One door leaf.
    b2/b3/b5/b6/b7/b8/b9 (ii): `doorInHalt ∧ sinceRise atRest ≤ p.door_open_passenger_time ∧ ¬interferes`,
      `interferes` = some road user m other than s, of ru_aggregate DEF-NRS-484A-130::motor_vehicle,
      declared fact.carrying_materials_trip, with a freight_loading curb zone z that s's footprint
      overlaps and m's does not (the applicability's selection of z written again), and
      in_path_ahead m s with rel_surface_gap(m, s) ≤ p.loading_zone_approach_reach.
    a2 (iii), the exceptions of 'stop' read on the compound:
      (a) some road user o ≠ s with in_path_ahead s o and rel_surface_gap(s, o) ≤ p.queue_standstill_gap,
          or with prim_closest_approach_within(s, o, p.conflict_horizon) and
          prim_closest_approach_distance(s, o, p.conflict_horizon) < p.conflict_clearance;
      (b) a human_direction device, role police_officer, indication stop, governing a travel_region
          s's footprint overlaps;
      (c) some travel_region c and intersection x with drv_position_halted_short_of_entrance_mark
          (s, c, x) and c governed by a stop_sign or by a traffic_signal showing circular_red,
          red_arrow(any direction) or flashing_red; or a railway_signal_or_gate with lights flashing
          or gate lowering/down/raising governing a travel_region s's footprint overlaps.
  Choices left open: none beyond the record; the carrier c ranges over travel regions (the kinds a
  device may govern), the concept itself deciding which of them is an approach into x.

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
def pDoorOpenPassengerTime : Term := .param "p.door_open_passenger_time"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pLoadingZoneApproachReach : Term := .param "p.loading_zone_approach_reach"
def pQueueStandstillGap : Term := .param "p.queue_standstill_gap"
def pStopPointTolerance : Term := .param "p.stop_point_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

def vehicleAgg : String := "DEF-NRS-484A-320::vehicle"
def motorVehicleAgg : String := "DEF-NRS-484A-130::motor_vehicle"
def factMaterials : String := "fact.carrying_materials_trip"

/-- Class of `s`: ru.subject; ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula :=
  .and (.atom "ru_subject" [vS] []) (.atom "ru_aggregate" [vS, .lit vehicleAgg] [])

/-- s's footprint overlaps travel region `r`. -/
def occupiesRegion (who r : String) : Formula := .atom "rel_occupies" [.var who, .var r] []

/-- a8/b4: a curb zone `z` of kind freight_loading that s's footprint overlaps. -/
def freightZone (z : String) : Formula :=
  .and (.atom "st_curb_zone_kind" [.var z, .lit "freight_loading"] []) (occupiesRegion "s" z)

def inFreightZone : Formula := .existsRegion (.lit "curb_zone") "z" (freightZone "z")

/-- a9: every parking_restricted zone sign, end not set, governing a travel region s overlaps,
    has its conditions hold for s. -/
def hoursInEffect : Formula :=
  .forallDevice (.lit "zone_sign") "d"
    (.implies
      (.and (.atom "dev_zone_sign_kind" [.var "d", .lit "parking_restricted"] [])
        (.and (.not (.atom "dev_zone_sign_end" [.var "d"] []))
          (.existsRegion (.lit "travel_region") "r"
            (.and (.atom "dev_governs" [.var "d", .var "r"] []) (occupiesRegion "s" "r")))))
      (.derived "prim_conditions_hold" [.var "d", vS] []))

/-- Applicability: a8/b4 (in a freight curb loading zone) and a9 (during its hours). -/
def applicability : Formula := .and inFreightZone hoursInEffect

/-- a2: s at rest. -/
def atRest : Formula := .derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]

/-- A door of s open at some observation of the current halt, before or after the judged one. -/
def doorInHalt : Formula :=
  .since atRest (.until atRest (.and atRest (.atom "sig_door_open" [vS] [])))

/-- The time since s came to rest. -/
def restTime : Term := .sinceRise atRest

/-- (i) a5/a6/a7: expeditious unloading and delivery or pickup and loading of materials. -/
def materialsException : Formula :=
  .and (.fact factMaterials [vS])
    (.and doorInHalt (.cmp restTime .le pCommercialLoadingDwellTime))

/-- b6–b9: a motor vehicle used for the transportation of materials, outside the zone, with s in its
    path ahead within the reach. -/
def interferes : Formula :=
  .existsUser "m"
    (.and (.not (.same (.var "m") vS))
      (.and (.atom "ru_aggregate" [.var "m", .lit motorVehicleAgg] [])
        (.and (.fact factMaterials [.var "m"])
          (.and (.existsRegion (.lit "curb_zone") "z"
                  (.and (freightZone "z") (.not (occupiesRegion "m" "z"))))
            (.and (.derived "drv_interaction_in_path_ahead" [.var "m", vS] [])
              (.cmp (.measure "rel_surface_gap" [.var "m", vS]) .le pLoadingZoneApproachReach))))))

/-- (ii) b1–b9: the temporary, non-interfering stop for passengers. -/
def passengerException : Formula :=
  .and doorInHalt
    (.and (.cmp restTime .le pDoorOpenPassengerTime) (.not interferes))

/-- (iii)(a): necessary to avoid conflict with other traffic. -/
def conflictAvoidance : Formula :=
  .existsUser "o"
    (.and (.not (.same (.var "o") vS))
      (.or
        (.and (.derived "drv_interaction_in_path_ahead" [vS, .var "o"] [])
          (.cmp (.measure "rel_surface_gap" [vS, .var "o"]) .le pQueueStandstillGap))
        (.and (.derived "prim_closest_approach_within" [vS, .var "o"] [pConflictHorizon])
          (.cmp (.quantity "prim_closest_approach_distance" [vS, .var "o"] [pConflictHorizon])
            .lt pConflictClearance))))

/-- (iii)(b): in compliance with the directions of a police officer. -/
def policeDirection : Formula :=
  .existsDevice (.lit "human_direction") "h"
    (.and (.atom "dev_human_direction_role" [.var "h", .lit "police_officer"] [])
      (.and (.atom "dev_human_direction_indication" [.var "h", .lit "stop"] [])
        (.existsRegion (.lit "travel_region") "r"
          (.and (.atom "dev_governs" [.var "h", .var "r"] []) (occupiesRegion "s" "r")))))

/-- A traffic signal displaying a red indication that requires a halt. -/
def signalRed (g : String) : Formula :=
  .or (.atom "dev_traffic_signal_shows" [.var g, .lit "circular_red"] [])
    (.or (.atom "dev_traffic_signal_shows" [.var g, .lit "flashing_red"] [])
      (.or (.atom "dev_traffic_signal_shows" [.var g, .lit "red_arrow(left)"] [])
        (.or (.atom "dev_traffic_signal_shows" [.var g, .lit "red_arrow(right)"] [])
          (.or (.atom "dev_traffic_signal_shows" [.var g, .lit "red_arrow(straight)"] [])
            (.atom "dev_traffic_signal_shows" [.var g, .lit "red_arrow(u_turn)"] [])))))

/-- (iii)(c): in compliance with an official traffic-control device. -/
def deviceCompliance : Formula :=
  .or
    (.existsRegion (.lit "travel_region") "c"
      (.existsRegion (.lit "intersection") "x"
        (.and
          (.derived "drv_position_halted_short_of_entrance_mark" [vS, .var "c", .var "x"]
            [pHaltSpeedTolerance, pStopPointTolerance])
          (.or
            (.existsDevice (.lit "stop_sign") "g" (.atom "dev_governs" [.var "g", .var "c"] []))
            (.existsDevice (.lit "traffic_signal") "g"
              (.and (.atom "dev_governs" [.var "g", .var "c"] []) (signalRed "g")))))))
    (.existsDevice (.lit "railway_signal_or_gate") "k"
      (.and
        (.or (.atom "dev_railway_signal_or_gate_lights" [.var "k", .lit "flashing"] [])
          (.or (.atom "dev_railway_signal_or_gate_gate" [.var "k", .lit "lowering"] [])
            (.or (.atom "dev_railway_signal_or_gate_gate" [.var "k", .lit "down"] [])
              (.atom "dev_railway_signal_or_gate_gate" [.var "k", .lit "raising"] []))))
        (.existsRegion (.lit "travel_region") "r"
          (.and (.atom "dev_governs" [.var "k", .var "r"] []) (occupiesRegion "s" "r")))))

/-- (iii): the excepted halts of 'stop' (DEF-NRS-484A-260), read for the whole compound. -/
def stopException : Formula :=
  .or conflictAvoidance (.or policeDirection deviceCompliance)

/-- Obligation: a2 — s does not stop, stand or park, unless (i), (ii) or (iii). -/
def obligation : Formula :=
  .or (.not atRest)
    (.or materialsException (.or passengerException stopException))

def rule : Rule :=
  { id := "NRS_484B_507_1"
    laws := ["NRS-484B-507-1"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    purposes := [.standingOrParking]
    assumptions := []
    intentions := []
    facts := ["fact.carrying_materials_trip"]
    operationalizations :=
      [ { standard := "expeditious (unloading and delivery or pickup and loading of materials)"
          concepts := ["drv.motion.at_rest", "sig.door_open"]
          params := ["p.commercial_loading_dwell_time"]
          convention := "An unloading or loading of materials is expeditious where the halt in which a door is open has lasted no longer than the longest observed curbside dwell of a delivery at one address: the time since s came to rest (the latest rise of drv.motion.at_rest) is at most p.commercial_loading_dwell_time."
          surrogate := false }
      , { standard := "temporarily (stop for passengers)"
          concepts := ["drv.motion.at_rest"]
          params := ["p.door_open_passenger_time"]
          convention := "A stop for loading or unloading passengers is temporary where it has lasted no longer than the time a passenger needs to board or alight through a vehicle door with belongings: the time since s came to rest (the latest rise of drv.motion.at_rest) is at most p.door_open_passenger_time."
          surrogate := false }
      , { standard := "does not interfere with (a motor vehicle waiting or about to enter the zone)"
          concepts := ["drv.interaction.in_path_ahead", "rel.surface_gap"]
          params := ["p.loading_zone_approach_reach"]
          convention := "A stop interferes with a vehicle waiting to enter or about to enter the zone where the stopped vehicle lies in that vehicle's path ahead with the gap between their bodies at most about two curbside vehicle spaces (p.loading_zone_approach_reach): within it the waiting vehicle cannot pull into the zone past the stopped one."
          surrogate := false } ]
    residues := ["'for any purpose or length of time' stresses that the prohibition covers every halt whatever its purpose or length; it adds no condition, the excepted purposes being stated by the words that follow and by paragraph 2."]  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_507_1
