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
    a9: atoms ['rel.occupies', 'st.curb_zone'], derived []
    a12: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    a13: atoms [], derived ['drv.motion.at_rest']
    a14: atoms ['rel.occupies', 'st.curb_zone'], derived []
    a15: atoms ['sig.door_open', 'kin.time'], derived ['drv.motion.at_rest']
    a16: atoms ['rel.surface_gap'], derived ['drv.interaction.in_path_ahead']
    a17: atoms ['ru.aggregate=DEF-NRS-484A-130::motor_vehicle'], derived []
    a19: atoms ['rel.occupies', 'st.curb_zone'], derived []

  How each is written:
    a2/a4/a12: class of s = ru_subject ∧ ru_aggregate(DEF-NRS-484A-320::vehicle).
    a9/a14 + a10: applicability = some curb_zone z of kind freight_loading with rel_occupies s z,
      and the declared assumption asm.freight_loading_zone_hours_in_effect.
    a3: the duty is ¬ drv_motion_at_rest s (p.halt_speed_tolerance), or a meets_duty exception:
      (i) the defined word's exceptions: another road user in s's path ahead at a surface gap
      ≤ p.queue_standstill_gap, or approaching s within p.conflict_horizon to a closest-approach
      centre distance < p.conflict_clearance; a human_direction (indication stop), stop_sign,
      traffic_signal (circular_red, flashing_red, red_arrow of every direction) or
      railway_signal_or_gate (lights flashing, gate lowering or down) governing a travel region
      s occupies;
    a7/a8: fact.transporting_materials of s ∧ a door open (any side) at some observation of the
      p.commercial_loading_dwell_time window behind ∧ ¬ (s at rest throughout that window);
    a13/a15: a door open at some observation of the p.door_open_passenger_time window behind ∧
      ¬ (s at rest throughout it) ∧ a16–a19 no interference: no road user m ≠ s, a motor vehicle
      (DEF-NRS-484A-130), declared fact.transporting_materials, overlapping no freight_loading
      curb zone s overlaps, with s in its path ahead (drv_interaction_in_path_ahead m s) at
      rel_surface_gap m s ≤ p.curb_zone_approach_reach.
  No choice beyond the record's: "a door" is any door (sig_door_open without a side).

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

/-- a2, a4, a12: the judged road user (ru.subject), a vehicle (the admitted aggregate). -/
def clsS : Formula :=
  .and (.atom "ru_subject" [vS] [])
       (.atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] [])

/-- A curb zone of kind freight_loading (a9, a14, a19: st.curb_zone, its kind). -/
def freightZone (z : String) : Formula :=
  .atom "st_curb_zone_kind" [.var z, .lit "freight_loading"] []

/-- Applicability: a9/a14 s's footprint on a freight_loading curb zone (rel.occupies, st.curb_zone);
    a10 the declared assumption that the zone's hours are in effect. -/
def applicability : Formula :=
  .and (.existsRegion (.lit "curb_zone") "z"
          (.and (freightZone "z") (.atom "rel_occupies" [vS, .var "z"] [])))
       (.asm "asm.freight_loading_zone_hours_in_effect")

/-- a3/a13/a15: the halt (drv.motion.at_rest). -/
def atRest : Formula := .derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]

/-- a7/a15: a door of s open (any side). -/
def doorOpen : Formula := .atom "sig_door_open" [vS] []

/-- a3, the exceptions of the defined word "stop" (DEF-NRS-484A-260), conflict with other traffic:
    a road user r other than s in s's path ahead within the queue standstill gap, or approaching s
    within the conflict horizon to a closest-approach centre distance below the conflict clearance. -/
def conflictWithTraffic : Formula :=
  .existsUser "r" (.and (.not (.same (.var "r") vS))
    (.or (.and (.derived "drv_interaction_in_path_ahead" [vS, .var "r"] [])
               (.cmp (.measure "rel_surface_gap" [vS, .var "r"]) .le pQueueStandstillGap))
         (.and (.derived "prim_closest_approach_within" [vS, .var "r"] [pConflictHorizon])
               (.cmp (.quantity "prim_closest_approach_distance" [vS, .var "r"] [pConflictHorizon])
                  .lt pConflictClearance))))

/-- a3, the exception of the defined word "stop": compliance with the directions of a police officer
    or an official traffic-control device directing a halt, read from a device governing a travel
    region s's footprint overlaps. -/
def directedHalt : Formula :=
  .existsRegion (.lit "travel_region") "g" (.and (.atom "rel_occupies" [vS, .var "g"] [])
    (.or (.existsDevice (.lit "human_direction") "dh"
            (.and (.atom "dev_governs" [.var "dh", .var "g"] [])
                  (.atom "dev_human_direction_indication" [.var "dh", .lit "stop"] [])))
    (.or (.existsDevice (.lit "stop_sign") "ds"
            (.atom "dev_governs" [.var "ds", .var "g"] []))
    (.or (.existsDevice (.lit "traffic_signal") "dt"
            (.and (.atom "dev_governs" [.var "dt", .var "g"] [])
              (.or (.atom "dev_traffic_signal_shows" [.var "dt", .lit "circular_red"] [])
              (.or (.atom "dev_traffic_signal_shows" [.var "dt", .lit "flashing_red"] [])
              (.or (.atom "dev_traffic_signal_shows" [.var "dt", .lit "red_arrow(left)"] [])
              (.or (.atom "dev_traffic_signal_shows" [.var "dt", .lit "red_arrow(right)"] [])
              (.or (.atom "dev_traffic_signal_shows" [.var "dt", .lit "red_arrow(straight)"] [])
                   (.atom "dev_traffic_signal_shows" [.var "dt", .lit "red_arrow(u_turn)"] []))))))))
         (.existsDevice (.lit "railway_signal_or_gate") "dr"
            (.and (.atom "dev_governs" [.var "dr", .var "g"] [])
              (.or (.atom "dev_railway_signal_or_gate_lights" [.var "dr", .lit "flashing"] [])
                (.or (.atom "dev_railway_signal_or_gate_gate" [.var "dr", .lit "lowering"] [])
                     (.atom "dev_railway_signal_or_gate_gate" [.var "dr", .lit "down"] [])))))))))

/-- a7/a8 (subsection 1): expeditious unloading or loading of materials: s declared transporting
    materials, a door open within the dwell window behind, and s not at rest throughout it. -/
def materialsLoading : Formula :=
  .and (.fact "fact.transporting_materials" [vS])
    (.and (.onceWithin .time pCommercialLoadingDwellTime "s" doorOpen)
          (.not (.holdsFor .time pCommercialLoadingDwellTime "s" atRest)))

/-- a16–a19: a motor vehicle m other than s, declared transporting materials, off every
    freight_loading curb zone s is on, with s in its path ahead within the approach reach. -/
def interferesWithWaiting : Formula :=
  .existsUser "m" (.and (.not (.same (.var "m") vS))
    (.and (.atom "ru_aggregate" [.var "m", .lit "DEF-NRS-484A-130::motor_vehicle"] [])
    (.and (.fact "fact.transporting_materials" [.var "m"])
    (.and (.not (.existsRegion (.lit "curb_zone") "y"
              (.and (freightZone "y")
                (.and (.atom "rel_occupies" [vS, .var "y"] [])
                      (.atom "rel_occupies" [.var "m", .var "y"] [])))))
    (.and (.derived "drv_interaction_in_path_ahead" [.var "m", vS] [])
          (.cmp (.measure "rel_surface_gap" [.var "m", vS]) .le pCurbZoneApproachReach))))))

/-- a13/a15 (subsection 2): a temporary passenger stop: a door open within the passenger window
    behind, s not at rest throughout it, interfering with no materials vehicle waiting to enter. -/
def passengerStop : Formula :=
  .and (.onceWithin .time pDoorOpenPassengerTime "s" doorOpen)
    (.and (.not (.holdsFor .time pDoorOpenPassengerTime "s" atRest))
          (.not interferesWithWaiting))

/-- Obligation: a3 s is not at rest, or one of the meets_duty exceptions holds: the defined word's
    exceptions, a8 (with a7) expeditious materials loading, a13/a15 a passenger stop. -/
def obligation : Formula :=
  .or (.not atRest)
    (.or conflictWithTraffic
      (.or directedHalt
        (.or materialsLoading passengerStop)))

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
          convention := "urban curbside delivery dwell times: a halt of a vehicle declared on a delivery or pickup of materials, with a door open, counts as expeditious unloading or loading until s has been at rest throughout a window of length p.commercial_loading_dwell_time, the upper end of observed delivery dwells; a halt that long, or one with no door open within that window, is no longer expeditious"
          surrogate := false } ]
    residues := ["\"for any purpose or length of time\" only stresses that every halt is caught; the duty is the same with or without these words, the excepted purposes being stated by the exception spans"]  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_507_1
