/-
  NRS_484B_440_1_o3 — NRS-484B-440-1, NRS-484B-440-2

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (condition): 1. Upon any highway
    s2 (condition): outside of a business or residence district
    s3 (subject): no person
    s4 (sibling): shall stop, park or leave standing
    s5 (subject): any vehicle
    s6 (condition): whether attended or unattended
    s7 (condition): upon the paved or main-traveled part of the highway
    s8 (sibling): when it is practicable to stop, park or so leave such vehicle off such part of the highway
    s9 (boilerplate): but in every event
    s10 (sibling): an unobstructed width of the highway opposite a standing vehicle shall be left
    s11 (sibling): for the free passage of other vehicles
    s12 (obligation): and a clear view of such stopped vehicles shall be available from a distance of 200 feet in each direction upon such highway
    s13 (exception): 2. This section shall not apply to the driver of any vehicle which is disabled
    s14 (exception): while on the paved or main-traveled portion of a highway
    s15 (exception): in such manner and to such extent that it is impossible to avoid stopping
    s16 (standard): and temporarily leaving such disabled vehicle in such position

  Elements (span → atoms, derived):
    s1: atoms ['rel.occupies', 'st.highway'], derived []
    s3: atoms ['ru.subject'], derived []
    s5: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s7: atoms ['rel.occupies', 'st.roadway', 'st.on_way'], derived []
    s12: atoms ['drv.motion.at_rest', 'st.sight_distance', 'prim.closest_approach_within', 'prim.closest_approach_distance', 'drv.interaction.in_path_ahead', 'rel.surface_gap', 'dev.human_direction', 'dev.governs', 'rel.occupies', 'st.travel_region', 'dev.stop_sign', 'dev.traffic_signal', 'dev.railway_signal_or_gate', 'st.intersection'], derived ['drv.motion.at_rest', 'drv.interaction.in_path_ahead', 'drv.position.halted_short_of_entrance_mark']
    s13: atoms ['ru.disabled', 'ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s14: atoms ['rel.occupies', 'st.roadway', 'st.highway', 'st.on_way'], derived []
    s15: atoms ['ru.disabled'], derived []

  Literals the text states (each written through its Units constructor):
    s12: 200 ft — 200 feet

  How each span is written:
    class (s3, s5): s is the judged road user (ru_subject) and a member of the aggregate
      DEF-NRS-484A-320::vehicle.
    s1 + s7 (`onPavedPart`): some highway h that s's footprint overlaps, and some roadway r lying on h
      (st_on_way r h) that s's footprint overlaps.
    s2: the assumption asm.in_business_or_residence_district, negated.
    s6: residue (no restriction).
    s13–s16 (`disabledException`, lifts_duty, negated in the applicability): s recorded disabled,
      on the paved part of a highway (the same selection as s1 + s7), and its leaving temporary —
      the operationalization: not at rest at every observation of the time window of length
      p.disabled_vehicle_removal_time behind (holdsFor of drv.motion.at_rest).
    s12 (obligation): where s is at rest and its halt is not one the stop definition excepts
      (`excusedHalt`), every roadway s occupies that lies on a highway s occupies (the applicability's
      selection, written again: rule 3c, every selected roadway) has st.sight_distance at least
      200 ft. The excepted halts, as the record lists them:
        - some other road user o in s's path ahead with surface gap at most p.queue_standstill_gap,
          or approaching s (closest approach within p.conflict_horizon) to a centre distance below
          p.conflict_clearance;
        - a police officer's stop direction (dev.human_direction role police_officer, indication
          stop) governing a travel region s occupies;
        - s halted at the stopping place of a carrier c into an intersection x
          (drv.position.halted_short_of_entrance_mark, p.halt_speed_tolerance,
          p.stop_point_tolerance), c governed by a stop sign or by a traffic signal showing
          circular_red, a red_arrow (any direction) or flashing_red;
        - an active railway signal or gate (lights flashing, or gate lowering or down) governing a
          travel region s occupies.
    Choices the record left open: "active" railway device read as lights flashing or gate lowering
    or down (the bell is not read); a red arrow of any direction counts; the governance of the
    carrier c is read (the contract's primary reading), not the device's governance of x itself.
    These are the obligation's (s12) writing of the record's excepted halts, not narrowings of the
    duty's words.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_440_1_o3

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pDisabledVehicleRemovalTime : Term := .param "p.disabled_vehicle_removal_time"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pQueueStandstillGap : Term := .param "p.queue_standstill_gap"
def pStopPointTolerance : Term := .param "p.stop_point_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-- The text's literal: a clear view from 200 feet (s12). -/
def sightLiteral : Term := .lit (Units.feet 200) .metre

def occ (x r : String) : Formula := .atom "rel_occupies" [.var x, .var r] []

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle, the judged road user. -/
def clsS : Formula :=
  .and (.atom "ru_subject" [vS] [])
       (.atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] [])

/-- s at rest (drv.motion.at_rest). -/
def atRest : Formula := .derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]

/-- s1 + s7 (and s14): s's footprint overlaps a highway h and a roadway lying on h. -/
def onPavedPart : Formula :=
  .existsRegion (.lit "highway") "h"
    (.and (occ "s" "h")
      (.existsRegion (.lit "roadway") "r"
        (.and (occ "s" "r") (.atom "st_on_way" [.var "r", .var "h"] []))))

/-- s13–s16: s disabled on the paved part of a highway, left there temporarily (not at rest
    throughout the window p.disabled_vehicle_removal_time behind). -/
def disabledException : Formula :=
  .and (.atom "ru_disabled" [vS] [])
    (.and onPavedPart
      (.not (.holdsFor .time pDisabledVehicleRemovalTime "s" atRest)))

/-- Applicability: s1, s2 (negated assumption), s7; s13–s15 lifts_duty, negated. -/
def applicability : Formula :=
  .and (.not (.asm "asm.in_business_or_residence_district"))
    (.and onPavedPart (.not disabledException))

/-- Held by other traffic: a road user in s's path ahead within the standstill gap, or one
    approaching s within the conflict horizon below the conflict clearance. -/
def heldByTraffic : Formula :=
  .existsUser "o"
    (.and (.not (.same (.var "o") vS))
      (.or
        (.and (.derived "drv_interaction_in_path_ahead" [vS, .var "o"] [])
              (.cmp (.measure "rel_surface_gap" [vS, .var "o"]) .le pQueueStandstillGap))
        (.and (.derived "prim_closest_approach_within" [vS, .var "o"] [pConflictHorizon])
              (.cmp (.quantity "prim_closest_approach_distance" [vS, .var "o"] [pConflictHorizon])
                    .lt pConflictClearance))))

/-- A police officer's stop direction governing a travel region s occupies. -/
def officerStop : Formula :=
  .existsDevice (.lit "human_direction") "d"
    (.and (.atom "dev_human_direction_role" [.var "d", .lit "police_officer"] [])
      (.and (.atom "dev_human_direction_indication" [.var "d", .lit "stop"] [])
        (.existsRegion (.lit "travel_region") "g"
          (.and (.atom "dev_governs" [.var "d", .var "g"] []) (occ "s" "g")))))

/-- A red head: circular_red, a red arrow of any direction, or flashing_red. -/
def showsRed (d : String) : Formula :=
  let sh := fun (i : String) => Formula.atom "dev_traffic_signal_shows" [.var d, .lit i] []
  .or (sh "circular_red")
    (.or (sh "red_arrow(left)")
      (.or (sh "red_arrow(right)")
        (.or (sh "red_arrow(straight)")
          (.or (sh "red_arrow(u_turn)") (sh "flashing_red")))))

/-- A halt at the stopping place of a carrier into an intersection, the carrier governed by a stop
    sign or by a red or flashing-red signal head. -/
def controlledStop : Formula :=
  .existsRegion (.lit "intersection") "x"
    (.existsRegion (.lit "travel_region") "c"
      (.and (.derived "drv_position_halted_short_of_entrance_mark" [vS, .var "c", .var "x"]
              [pHaltSpeedTolerance, pStopPointTolerance])
        (.or
          (.existsDevice (.lit "stop_sign") "d1"
            (.atom "dev_governs" [.var "d1", .var "c"] []))
          (.existsDevice (.lit "traffic_signal") "d2"
            (.and (.atom "dev_governs" [.var "d2", .var "c"] []) (showsRed "d2"))))))

/-- An active railway signal or gate governing a travel region s occupies. -/
def railwayStop : Formula :=
  .existsDevice (.lit "railway_signal_or_gate") "d3"
    (.and
      (.or (.atom "dev_railway_signal_or_gate_lights" [.var "d3", .lit "flashing"] [])
        (.or (.atom "dev_railway_signal_or_gate_gate" [.var "d3", .lit "lowering"] [])
             (.atom "dev_railway_signal_or_gate_gate" [.var "d3", .lit "down"] [])))
      (.existsRegion (.lit "travel_region") "g3"
        (.and (.atom "dev_governs" [.var "d3", .var "g3"] []) (occ "s" "g3"))))

/-- The halts the stop definition (DEF-NRS-484A-260) excepts. -/
def excusedHalt : Formula :=
  .or heldByTraffic (.or officerStop (.or controlledStop railwayStop))

/-- s12: a clear view from 200 ft at every roadway s occupies lying on a highway s occupies. -/
def sightAvailable : Formula :=
  .forallRegion (.lit "highway") "h"
    (.forallRegion (.lit "roadway") "r"
      (.implies
        (.and (occ "s" "h") (.and (occ "s" "r") (.atom "st_on_way" [.var "r", .var "h"] [])))
        (.cmp (.measure "st_sight_distance" [.var "r"]) .ge sightLiteral)))

/-- Obligation: s12 (obligation): such stopped vehicles visible from 200 ft; s16 is the
    applicability's operationalization of the exception. -/
def obligation : Formula :=
  .implies (.and atRest (.not excusedHalt)) sightAvailable

def rule : Rule :=
  { id := "NRS_484B_440_1_o3"
    laws := ["NRS-484B-440-1", "NRS-484B-440-2"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    purposes := [.standingOrParking]
    assumptions := ["asm.in_business_or_residence_district"]
    intentions := []
    facts := []
    operationalizations :=
      [ { standard := "temporarily leaving such disabled vehicle in such position"
          concepts := ["drv.motion.at_rest"]
          params := ["p.disabled_vehicle_removal_time", "p.halt_speed_tolerance"]
          convention := "incident clearance time: leaving the disabled vehicle is temporary unless s has been at rest at every observation of the window of length p.disabled_vehicle_removal_time behind the observation."
          surrogate := false } ]
    residues := ["'whether attended or unattended' adds no restriction: the duty is the same whether or not anyone is in or with the vehicle."]  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_440_1_o3
